import 'package:app/domain/entities/user/user.dart';
import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/domain/usecases/login_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/models/request/social_login_request.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/feature/auth/auth_flow.dart';
import 'package:app/src/feature/auth/social/social_sign_in.dart';
import 'package:get/get.dart';

/// The three provider buttons, on sign-in and when upgrading a trial.
class SocialAuthController {
  SocialAuthController(
    this._usecase, {
    SocialSignIn signIn = const SocialSignIn(),
    Future<void> Function(User user)? onSignedIn,
  }) : _signIn = signIn,
       _onSignedIn = onSignedIn ?? AuthFlow.completeSignIn;

  final LoginUsecase _usecase;
  final SocialSignIn _signIn;
  final Future<void> Function(User user) _onSignedIn;

  /// The provider being asked, or null.
  final Rxn<SocialProvider> busy = Rxn<SocialProvider>();

  /// With [keepTrialData] the trial account is converted. If the provider's
  /// email already has an account, [confirmDiscard] decides whether the trial
  /// is given up for it.
  Future<void> signIn(
    SocialProvider provider,
    AppLocalizations l10n, {
    bool keepTrialData = false,
    Future<bool> Function()? confirmDiscard,
  }) async {
    if (busy.value != null) return;
    busy.value = provider;
    try {
      final credential = await _signIn.obtain(provider, l10n);
      if (credential == null) return;
      User? user;
      try {
        user = await _usecase.loginWithSocial(
          credential,
          trialAction: keepTrialData ? TrialAction.keep : null,
        );
      } on AppException catch (e) {
        if (e.statusCode != ApiCode.trialEmailExists ||
            confirmDiscard == null) {
          rethrow;
        }
        if (!await confirmDiscard()) return;
        user = await _usecase.loginWithSocial(
          credential,
          trialAction: TrialAction.discardConfirmed,
        );
      }
      if (user != null) await _onSignedIn(user);
    } on AppException catch (e) {
      AppNotice.exception(e);
    } finally {
      busy.value = null;
    }
  }
}
