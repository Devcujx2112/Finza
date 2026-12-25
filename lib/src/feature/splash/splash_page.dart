import 'dart:async';

import 'package:app/domain/usecases/onboarding_setup_usecase.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/color/app_colors.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/push/push_service.dart';
import 'package:app/src/data/repositories/onboarding_setup_repository_impl.dart';
import 'package:app/src/feature/auth/trial_notice/trial_guard.dart';
import 'package:app/src/feature/splash/splash_page_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The screen a launch goes to. A signed-in account skips the welcome screen.
Future<String> startRoute({
  required TokenStorage storage,
  required Future<bool> Function() seenOnboarding,
  required Future<bool> Function() completedSetup,
}) async {
  final token = await storage.getAccessToken();
  if (token == null || token.isEmpty) {
    return await seenOnboarding()
        ? RouterName.mainLogin
        : RouterName.onboarding;
  }
  // Older installs have no saved flag; fall back to the saved setup.
  final setUp = await storage.getSetupDone() ?? await completedSetup();
  if (setUp) return RouterName.home;
  return await storage.getAccountTier() == 'TRIAL'
      ? RouterName.trialNotice
      : RouterName.onboardingSetup;
}

class Splashpage extends StatefulWidget {
  const Splashpage({super.key});

  @override
  State<Splashpage> createState() => _SplashpageState();
}

class _SplashpageState extends State<Splashpage> {
  final SplashPageController _controller = SplashPageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decideRoute());
  }

  Future<void> _decideRoute() async {
    var route = RouterName.mainLogin;
    try {
      await SecureTokenStorage.instance.deleteLegacyPassword();
      route = await startRoute(
        storage: SecureTokenStorage.instance,
        seenOnboarding: _controller.checkOnboarding,
        completedSetup: OnboardingSetupUsecase(
          const OnboardingSetupRepositoryImpl(),
        ).hasCompletedSetup,
      );
    } catch (e) {
      debugPrint('Splash: stored session unreadable ($e)');
    }
    if (!mounted) return;
    Get.offAllNamed(route);
    // After the screen is in place, so a sheet or a push lands on top of it.
    await WidgetsBinding.instance.endOfFrame;
    await TrialGuard.instance.check();
    unawaited(PushService.instance.registerDevice());
    await PushService.instance.handleLaunchMessage();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // The same colour the native launch screen paints, so handing over from
    // the launch window to the first Flutter frame has nothing to flash.
    return Scaffold(
      backgroundColor: isDark
          ? AppColors.homeDarkBackground
          : AppColors.homeLightBackground,
    );
  }
}
