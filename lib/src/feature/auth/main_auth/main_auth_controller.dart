import 'package:app/domain/usecases/login_usecase.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/push/push_service.dart';
import 'package:app/src/feature/auth/trial_notice/trial_guard.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:get/get.dart';

class MainAuthController extends GetxController {
  MainAuthController(this.loginUsecase, {TokenStorage? storage})
    : _storage = storage ?? SecureTokenStorage.instance;

  final LoginUsecase loginUsecase;
  final TokenStorage _storage;

  final RxBool _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  Future<void> trialAccount(AppLocalizations l10n) async {
    if (isLoading) return;
    _isLoading.value = true;
    try {
      // A trial already running on this device is resumed, not requested
      // again: the server only grants one.
      if (await TrialGuard.instance.currentState() != TrialState.none) {
        final setUp = await _storage.getSetupDone() ?? false;
        Get.toNamed(setUp ? RouterName.home : RouterName.trialNotice);
        await TrialGuard.instance.check();
        return;
      }
      final user = await loginUsecase.trialAccount();
      if (user == null) {
        AppNotice.error(l10n.trialAccountCreationFailed);
        return;
      }
      await Get.find<MainController>().refreshLoginState();
      // Trial accounts see the notice first; Back returns here. The call
      // completes when that screen is popped, so it is not awaited.
      Get.toNamed(RouterName.trialNotice);
      PushService.instance.registerDevice();
    } on AppException catch (e) {
      if (e.statusCode == ApiCode.trialUsed) {
        AppNotice.exception(
          e,
          actionLabel: l10n.signUp,
          onAction: () => Get.toNamed(RouterName.signUp),
        );
      } else {
        AppNotice.exception(e);
      }
    } finally {
      _isLoading.value = false;
    }
  }
}
