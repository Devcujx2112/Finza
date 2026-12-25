import 'dart:async';

import 'package:app/domain/entities/user/user.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/push/push_service.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:app/src/feature/onboarding_setup/onboarding_setup_gate.dart';
import 'package:get/get.dart';

/// What every way of signing in does next.
class AuthFlow {
  const AuthFlow._();

  static Future<void> completeSignIn(User user, {bool announce = true}) async {
    await Get.find<MainController>().refreshLoginState();
    final context = Get.context;
    final message = context == null || !context.mounted
        ? null
        : AppLocalizations.of(context)?.loginSuccess;
    await OnboardingSetupGate.enterApp(
      hasSetupSpendingConfig: user.hasSetupSpendingConfig,
      isTrial: user.isTrial,
    );
    if (announce && message != null) AppNotice.success(message);
    unawaited(PushService.instance.registerDevice());
  }
}
