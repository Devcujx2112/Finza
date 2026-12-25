import 'package:app/domain/usecases/signup_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/constant/validators.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/repositories/signup_repository_impl.dart';
import 'package:app/src/feature/auth/widgets/form_field_state.dart';
import 'package:get/get.dart';

class ForgotPasswordController {
  ForgotPasswordController({String? email, SignupUsecase? usecase})
    : _usecase = usecase ?? SignupUsecase(SignupRepositoryImpl()) {
    this.email.controller.addListener(_revalidate);
    if (email != null) this.email.controller.text = email;
  }

  final SignupUsecase _usecase;
  final AuthField email = AuthField(Validators.email);
  final RxBool isLoading = false.obs;
  final RxBool isValid = false.obs;

  void _revalidate() => isValid.value = Validators.email(email.text) == null;

  Future<void> submit(AppLocalizations l10n) async {
    if (isLoading.value || !email.check()) return;
    isLoading.value = true;
    AppNotice.dismiss();
    final address = Validators.normalizeEmail(email.text);
    try {
      await _usecase.forgotPassword(address);
      Get.toNamed(
        RouterName.verifyCode,
        arguments: <String, dynamic>{'purpose': 'reset', 'email': address},
      );
    } on AppException catch (e) {
      final data = e.data;
      final wait = data is Map ? data['retryAfterSeconds'] : null;
      if (wait is int && wait > 0) {
        AppNotice.warning(l10n.otpTooManyWait(wait));
      } else {
        AppNotice.exception(e);
      }
    } finally {
      isLoading.value = false;
    }
  }

  void dispose() {
    email.controller.removeListener(_revalidate);
    email.dispose();
  }
}
