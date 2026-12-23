import 'package:app/models/request/refresh_token_request.dart';
import 'dart:async';

import 'package:app/src/core/constant/constant.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/network/app_logger.dart';
import 'package:app/src/data/network/dio_factory.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

class ApiInterceptor extends Interceptor {
  static bool _isRefreshing = false;
  static final List<Completer<String>> _pendingQueue = [];

  final TokenStorage _tokenStorage;

  /// Has no interceptors, so refreshing and retrying never re-enter this one.
  final Dio _refreshDio;

  ApiInterceptor({required TokenStorage tokenStorage})
    : _tokenStorage = tokenStorage,
      _refreshDio = createDio();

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
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;

    AppLogger.error(err.type.toString(), err.message, err.response?.data);
    // A 401 from a public API (wrong password, ...) is not an expired session.
    if (statusCode != 401 || _isPublicPath(err.requestOptions.path)) {
      return handler.next(err);
    }

    final String newAccessToken;
    try {
      newAccessToken = _isRefreshing
          ? await _waitForNewToken()
          : await _startRefresh();
    } catch (_) {
      return handler.next(err);
    }

    // A failed retry is an ordinary request error, not a reason to log out.
    try {
      handler.resolve(await _retryRequest(err.requestOptions, newAccessToken));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  bool _isPublicPath(String path) =>
      Constants.apiPublicPaths.any(path.contains);

  Future<String> _startRefresh() async {
    _isRefreshing = true;
    try {
      final newAccessToken = await _refreshToken();
      _resolveQueue(newAccessToken);
      return newAccessToken;
    } catch (_) {
      _rejectQueue();
      await _onRefreshFailed();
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
    if (refreshToken == null) throw Exception('No refresh token');

    // The backend reports a rejected refresh token with HTTP 200 and an error
    // statusCode in the body, so both have to be checked.
    final response = await AuthService(
      _refreshDio,
    ).refreshToken(RefreshTokenRequest(refreshToken: refreshToken));
    final accessToken = response.data?.accessToken;
    if (!response.isSuccess || accessToken == null) {
      throw Exception(response.message);
    }

    await _tokenStorage.saveAccessToken(accessToken);
    return accessToken;
  }

  Future<Response> _retryRequest(RequestOptions options, String newToken) {
    options.headers['Authorization'] = 'Bearer $newToken';
    return _refreshDio.fetch(options);
  }

  Future<void> _onRefreshFailed() async {
    await _tokenStorage.clearTokens();
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().markLoggedOut();
    }
    Get.offAllNamed('/login');
  }
}
