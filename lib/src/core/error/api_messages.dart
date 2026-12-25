import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/error/app_exception.dart';

/// The sentence shown for a business error. The server's own message is used
/// only where it names something the app cannot know (the invalid field).
String apiMessage(AppLocalizations l10n, int code, String? serverMessage) {
  final server = serverMessage ?? '';
  final fallback = server.isNotEmpty
      ? server
      : l10n.errorOccurredPleaseTryAgain;
  return switch (code) {
    // Their sheet explains these.
    ApiCode.sessionReplaced || ApiCode.trialExpired => '',
    ApiCode.unauthorized => l10n.sessionExpired,
    ApiCode.emailExists => l10n.emailAlreadyExists,
    ApiCode.phoneExists => l10n.phoneAlreadyExists,
    ApiCode.socialAccountNoPassword ||
    ApiCode.socialAccount => l10n.socialAccountNoPassword,
    ApiCode.otpExpired => l10n.otpExpired,
    ApiCode.otpInvalid => l10n.invalidOtp,
    ApiCode.passwordSameAsOld => l10n.passwordSameAsOld,
    ApiCode.resetTokenInvalid => l10n.resetSessionExpired,
    ApiCode.otpTooMany => l10n.otpTooMany,
    ApiCode.trialUsed => l10n.trialUsed,
    _ => fallback,
  };
}
