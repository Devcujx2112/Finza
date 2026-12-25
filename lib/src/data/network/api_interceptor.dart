import 'dart:async';

import 'package:app/models/request/refresh_token_request.dart';
import 'package:app/src/core/constant/constant.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/network/app_logger.dart';
import 'package:app/src/data/network/dio_factory.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/data/network/session_manager.dart';
import 'package:dio/dio.dart';

/// The server turned the refresh token down, as opposed to not answering.
class _RefreshRejected implements Exception {
  const _RefreshRejected([this.body]);

  final Object? body;
}

class ApiInterceptor extends Interceptor {
  static bool _isRefreshing = false;
  static final List<Completer<String>> _pendingQueue = [];

  final TokenStorage _tokenStorage;
  final SessionManager? _session;
  final void Function()? _onTrialExpired;

  /// Has no interceptors, so refreshing and retrying never re-enter this one.
  final Dio _refreshDio;

  ApiInterceptor({
    required TokenStorage tokenStorage,
    SessionManager? session,
    void Function()? onTrialExpired,
    Dio? refreshDio,
  }) : _tokenStorage = tokenStorage,
       _session = session,
       _onTrialExpired = onTrialExpired,
       _refreshDio = refreshDio ?? createDio();

  SessionManager get _sessionManager => _session ?? SessionManager.instance;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.getAccessToken();

    if (token != null && !_isPublicPath(options.path)) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    AppLogger.request(
      options.method,
      options.uri,
      options.headers,
      options.data,
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.response(
      response.statusCode,
      response.requestOptions.path,
      response.data,
    );
    _handleSessionCode(response.data);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;

    AppLogger.error(err.type.toString(), err.message, err.response?.data);
    // The envelope is read first: a replaced session is not an expired token,
    // so it is never refreshed. The sheet it opens already says what
    // happened, so the caller's own error notice stays quiet (as in the
    // _RefreshRejected branch below).
    if (_handleSessionCode(err.response?.data)) {
      final body = err.response?.data;
      if (body is Map) body['message'] = '';
      return handler.next(err);
    }

    // A 401 from a public API (wrong password, ...) is not an expired session.
    if (statusCode != 401 || _isPublicRequest(err.requestOptions)) {
      return handler.next(err);
    }

    final String newAccessToken;
    try {
      newAccessToken = _isRefreshing
          ? await _waitForNewToken()
          : await _startRefresh();
    } on _RefreshRejected {
      // The app has already left for the sign-in screen, so the request that
      // noticed stays quiet.
      return handler.next(
        err.copyWith(
          response: Response<Object?>(
            requestOptions: err.requestOptions,
            statusCode: statusCode,
            data: <String, Object?>{
              'statusCode': ApiCode.sessionReplaced,
              'message': '',
            },
          ),
        ),
      );
    } catch (_) {
      return handler.next(err);
    }

    // A failed retry is an ordinary request error, not a reason to log out.
    try {
      final retried = await _retryRequest(err.requestOptions, newAccessToken);
      _handleSessionCode(retried.data);
      handler.resolve(retried);
    } on DioException catch (e) {
      _handleSessionCode(e.response?.data);
      handler.next(e);
    }
  }

  /// Acts on the codes that concern the whole app. True when there was one.
  bool _handleSessionCode(Object? body) {
    if (body is! Map) return false;
    switch (body['statusCode']) {
      case ApiCode.sessionReplaced:
        unawaited(_sessionManager.endReplaced(body['data']));
        return true;
      case ApiCode.trialExpired:
        _onTrialExpired?.call();
        return true;
    }
    return false;
  }

  bool _isPublicPath(String path) =>
      Constants.apiPublicPaths.any(path.contains);

  /// A public path that was sent with a bearer (upgrading a trial through a
  /// social account) is treated as any other signed-in request.
  bool _isPublicRequest(RequestOptions options) =>
      _isPublicPath(options.path) &&
      options.headers['Authorization'] == null;

  Future<String> _startRefresh() async {
    _isRefreshing = true;
    try {
      final newAccessToken = await _refreshToken();
      _resolveQueue(newAccessToken);
      return newAccessToken;
    } on _RefreshRejected catch (e) {
      _rejectQueue();
      final body = e.body;
      if (body is Map && body['statusCode'] == ApiCode.sessionReplaced) {
        await _sessionManager.endReplaced(body['data']);
      } else {
        await _sessionManager.end(SessionEndReason.rejected);
      }
      rethrow;
    } catch (_) {
      // No answer: the session may well be fine, so it is kept.
      _rejectQueue();
      rethrow;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<String> _waitForNewToken() {
    final completer = Completer<String>();
    _pendingQueue.add(completer);
    return completer.future;
  }

  void _resolveQueue(String newToken) {
    for (final completer in _pendingQueue) {
      completer.complete(newToken);
    }
    _pendingQueue.clear();
  }

  void _rejectQueue() {
    for (final completer in _pendingQueue) {
      completer.completeError('Session expired');
    }
    _pendingQueue.clear();
  }

  Future<String> _refreshToken() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null) throw const _RefreshRejected();

    // The backend reports a rejected refresh token with HTTP 200 and an error
    // statusCode in the body, so both have to be checked.
    final service = AuthService(_refreshDio);
    final Object? body;
    try {
      final result = await service.refreshToken(
        RefreshTokenRequest(refreshToken: refreshToken),
      );
      final envelope = result.data;
      final accessToken = envelope.data?.accessToken;
      if (envelope.isSuccess && accessToken != null) {
        await _tokenStorage.saveAccessToken(accessToken);
        final rotated = envelope.data?.refreshToken;
        if (rotated != null && rotated.isNotEmpty) {
          await _tokenStorage.saveRefreshToken(rotated);
        }
        return accessToken;
      }
      body = result.response.data;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == null || status >= 500) rethrow;
      throw _RefreshRejected(e.response?.data);
    }
    throw _RefreshRejected(body);
  }

  Future<Response> _retryRequest(RequestOptions options, String newToken) {
    options.headers['Authorization'] = 'Bearer $newToken';
    return _refreshDio.fetch(options);
  }
}
