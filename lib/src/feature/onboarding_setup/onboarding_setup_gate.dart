import 'package:app/domain/usecases/onboarding_setup_usecase.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/data/repositories/onboarding_setup_repository_impl.dart';
import 'package:get/get.dart';

class OnboardingSetupGate {
  const OnboardingSetupGate._();

  static final OnboardingSetupUsecase _usecase = OnboardingSetupUsecase(
    const OnboardingSetupRepositoryImpl(),
  );

  /// Where a signed-in account belongs. A trial account that has not set up
  /// yet goes through its notice screen first.
  static Future<String> routeAfterAuth({
    bool? hasSetupSpendingConfig,
    bool isTrial = false,
  }) async {
    final setup = isTrial ? RouterName.trialNotice : RouterName.onboardingSetup;
    if (hasSetupSpendingConfig != null) {
      if (!hasSetupSpendingConfig) {
        // Clear any old local setup cache from another user on this device
        await _usecase.resetSetup();
        return setup;
      }
      return RouterName.home;
    }
    final hasCompleted = await _usecase.hasCompletedSetup();
    return hasCompleted ? RouterName.home : setup;
  }

  static Future<void> enterApp({
    bool? hasSetupSpendingConfig,
    bool isTrial = false,
  }) async {
    // Not awaited: it completes only when that screen is popped.
    Get.offAllNamed(
      await routeAfterAuth(
        hasSetupSpendingConfig: hasSetupSpendingConfig,
        isTrial: isTrial,
      ),
    );
  }
}
