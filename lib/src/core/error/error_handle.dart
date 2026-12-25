// error_handler.dart
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/error/api_messages.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class ErrorHandler {
  static AppLocalizations? get _l10n {
    final context = Get.context;
    return context != null ? AppLocalizations.of(context) : null;
  }

  /// An envelope that carries an error `statusCode`.
  static AppException business(int code, String? message, [Object? data]) {
    final l10n = _l10n;
    return AppException(
      statusCode: code,
      data: data,
      message: l10n == null ? message ?? '' : apiMessage(l10n, code, message),
    );
  }

  static AppException handle(dynamic error) {
    final appLocal = _l10n;

    if (error is DioException) {
      return _handleDioError(error, appLocal);
    }
    return AppException(message: appLocal?.errorOccurredPleaseTryAgain ?? '');
  }

  static AppException _handleDioError(
    DioException error,
    AppLocalizations? appLocal,
  ) {
    // The envelope is read first, whatever the HTTP status.
    final body = error.response?.data;
    if (body is Map && body['statusCode'] is int) {
      return business(
        body['statusCode'] as int,
        body['message'] as String?,
        body['data'],
      );
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(
          isNetwork: true,
          message: appLocal?.connectionTimeoutPleaseTryAgain ?? '',
        );
      case DioExceptionType.connectionError:
        return AppException(
          isNetwork: true,
          message: appLocal?.noNetworkConnection ?? '',
        );
      case DioExceptionType.cancel:
        return AppException(message: appLocal?.requestCancelled ?? '');
      case DioExceptionType.badResponse:
        return _handleStatusCode(error.response?.statusCode, appLocal);
      default:
        return AppException(
          message: appLocal?.errorOccurredPleaseTryAgain ?? '',
        );
    }
  }

  static AppException _handleStatusCode(
    int? statusCode,
    AppLocalizations? appLocal,
  ) {
    final message = switch (statusCode) {
      400 => appLocal?.invalidData,
      401 => appLocal?.sessionExpired,
      403 => appLocal?.unauthorizedAction,
      404 => appLocal?.dataNotFound,
      409 => appLocal?.emailAlreadyExists,
      422 => appLocal?.invalidDataFormat,
      500 => appLocal?.serverErrorPleaseTryAgainLater,
      _ => appLocal?.anErrorOccurred,
    };
    return AppException(statusCode: statusCode, message: message ?? '');
  }
}
