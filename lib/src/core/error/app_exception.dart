class AppException implements Exception {
  final int? statusCode;
  final String message;

  /// The request never got an answer.
  final bool isNetwork;

  /// `data` of the response envelope, when the server sent one.
  final Object? data;

  AppException({
    this.statusCode,
    required this.message,
    this.isNetwork = false,
    this.data,
  });

  bool get isRetryable => isNetwork || statusCode == ApiCode.otpTooMany;

  /// Seconds to wait before asking for a new code, when the server says so.
  int? get retryAfterSeconds {
    final body = data;
    final wait = body is Map ? body['retryAfterSeconds'] : null;
    return wait is int && wait > 0 ? wait : null;
  }

  @override
  String toString() => 'AppException($statusCode): $message';
}

/// Values of `statusCode` in the response envelope.
class ApiCode {
  const ApiCode._();

  static const int ok = 200;
  static const int created = 201;
  static const int validation = 400;
  static const int unauthorized = 401;
  static const int emailExists = 409;
  static const int phoneExists = 410;
  static const int emailNotExists = 1000;
  static const int socialAccountNoPassword = 1001;
  static const int wrongPassword = 1002;
  static const int socialAccount = 1005;
  static const int otpExpired = 1006;
  static const int otpInvalid = 1007;
  static const int passwordSameAsOld = 1009;
  static const int sessionReplaced = 1010;
  static const int trialExpired = 1011;
  static const int resetTokenInvalid = 1012;
  static const int otpTooMany = 1013;
  static const int trialUsed = 1014;
  static const int trialEmailExists = 1016;
}
