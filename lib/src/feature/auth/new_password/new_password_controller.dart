import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/app_navigation.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/constant/validators.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/repositories/signup_repository_impl.dart';
import 'package:app/src/feature/auth/widgets/form_field_state.dart';
import 'package:get/get.dart';

class NewPasswordController {
  NewPasswordController({
    required this.email,
    required this.resetToken,
    SignupUsecase? usecase,
  }) : _usecase = usecase ?? SignupUsecase(SignupRepositoryImpl()) {
    password.controller.addListener(_revalidate);
    confirmation.controller.addListener(_revalidate);
  }

  final String email;

  /// Proof that the code was entered; the server asks for it.
  final String resetToken;
  final SignupUsecase _usecase;

  final AuthField password = AuthField(Validators.password);
  late final AuthField confirmation = AuthField(
    (value) => Validators.confirmation(password.text, value),
  );

  final RxBool hidePassword = true.obs;
  final RxBool hideConfirmation = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isValid = false.obs;

  void _revalidate() {
    isValid.value =
        Validators.password(password.text) == null &&
        Validators.confirmation(password.text, confirmation.text) == null;
    // Say the two differ once the second is long enough to be finished.
    if (confirmation.text.isNotEmpty &&
        confirmation.text.length >= password.text.length) {
      confirmation.check();
    }
  }

  Future<void> submit(AppLocalizations l10n) async {
    if (isLoading.value) return;
    final passwordOk = password.check();
    if (!confirmation.check() || !passwordOk) return;

    isLoading.value = true;
    AppNotice.dismiss();
    try {
      await _usecase.changePassword(resetToken, password.text);
      openLogin(arguments: <String, dynamic>{'email': email});
      AppNotice.success(l10n.changePasswordSuccess);
    } on AppException catch (e) {
      if (e.statusCode == ApiCode.resetTokenInvalid) {
        _backToEmail();
      }
      AppNotice.exception(e);
    } finally {
      isLoading.value = false;
    }
  }

  void _backToEmail() {
    Get.until(
      (route) =>
          route.settings.name == RouterName.forgotPassword || route.isFirst,
    );
    if (Get.currentRoute != RouterName.forgotPassword) {
      Get.toNamed(
        RouterName.forgotPassword,
        arguments: <String, dynamic>{'email': email},
      );
    }
  }

  void dispose() {
    password.controller.removeListener(_revalidate);
    confirmation.controller.removeListener(_revalidate);
    password.dispose();
    confirmation.dispose();
  }
}
