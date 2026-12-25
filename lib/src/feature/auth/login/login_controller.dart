import 'package:app/domain/repositories/login_repository.dart';
import 'package:app/domain/usecases/login_usecase.dart';
import 'package:app/domain/entities/user/user.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/constant/validators.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/repositories/login_repository_impl.dart';
import 'package:app/src/feature/auth/auth_flow.dart';
import 'package:app/src/feature/auth/social/social_auth_controller.dart';
import 'package:app/src/feature/auth/widgets/form_field_state.dart';
import 'package:get/get.dart';

class LoginController {
  LoginController({
    LoginUsecase? usecase,
    TokenStorage? storage,
    Future<void> Function(User user)? onSignedIn,
  }) : _usecase = usecase ?? LoginUsecase(LoginRepositoryImpl()),
       _storage = storage ?? SecureTokenStorage.instance,
       _onSignedIn = onSignedIn ?? AuthFlow.completeSignIn {
    social = SocialAuthController(_usecase, onSignedIn: _onSignedIn);
  }

  final LoginUsecase _usecase;
  final TokenStorage _storage;
  final Future<void> Function(User user) _onSignedIn;
  late final SocialAuthController social;

  // Checked when the button is pressed, not while moving between fields.
  final AuthField identifier = AuthField(
    Validators.identifier,
    validateOnBlur: false,
  );
  final AuthField password = AuthField(
    Validators.loginPassword,
    validateOnBlur: false,
  );

  final RxBool hidePassword = true.obs;
  final RxBool remember = false.obs;
  final RxBool isLoading = false.obs;

  bool get isBusy => isLoading.value || social.busy.value != null;

  Future<void> load({String? prefill}) async {
    final remembered = await _storage.getRememberPassword() ?? false;
    final saved = remembered ? await _storage.getEmail() : null;
    remember.value = remembered;
    final value = prefill ?? saved;
    if (value != null && identifier.text.isEmpty) {
      identifier.controller.text = value;
    }
  }

  Future<void> submit(AppLocalizations l10n) async {
    if (isBusy) return;
    final identifierOk = identifier.check();
    final passwordOk = password.check();
    if (!identifierOk || !passwordOk) return;

    isLoading.value = true;
    AppNotice.dismiss();
    try {
      final user = await _usecase.login(
        Validators.normalizeIdentifier(identifier.text),
        password.text,
      );
      if (user == null) {
        AppNotice.error(l10n.errorOccurredPleaseTryAgain);
        return;
      }
      await _remember();
      await _onSignedIn(user);
    } on AppException catch (e) {
      // Which of the two was wrong is not said.
      final wrong = const <int>{
        ApiCode.unauthorized,
        ApiCode.emailNotExists,
        ApiCode.wrongPassword,
      }.contains(e.statusCode);
      if (wrong) {
        AppNotice.error(l10n.wrongCredentials);
      } else {
        AppNotice.exception(e);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> socialSignIn(SocialProvider provider, AppLocalizations l10n) =>
      social.signIn(provider, l10n);

  /// Only the identifier is ever kept, never the password.
  Future<void> _remember() async {
    await _storage.saveRememberPassword(remember.value);
    await _storage.saveEmail(remember.value ? identifier.text.trim() : '');
  }

  void dispose() {
    identifier.dispose();
    password.dispose();
  }
}
