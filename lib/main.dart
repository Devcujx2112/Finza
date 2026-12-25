import 'dart:async';

import 'package:app/l10n/app_localizations.dart';
import 'package:app/router/pages.dart';
import 'package:app/router/router_name.dart';
import 'package:app/src/core/color/app_theme.dart';
import 'package:app/src/core/widget/app_notice.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/push/push_service.dart';
import 'package:app/src/feature/auth/trial_notice/trial_guard.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:app/src/feature/widget/draggable_ai_chat_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app/src/data/network/api_interceptor.dart';
import 'package:app/src/data/network/dio_factory.dart';
import 'package:app/src/data/network/services/auth_service.dart';
import 'package:app/src/data/network/services/device_service.dart';
import 'package:app/src/data/network/services/onboarding_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  // Push is optional: without Firebase the app runs as before.
  try {
    await Firebase.initializeApp();
    debugPrint("Firebase initialized successfully");
  } catch (e) {
    debugPrint("Firebase unavailable: $e");
  }

  final dio = createDio()
    ..interceptors.add(
      ApiInterceptor(
        tokenStorage: SecureTokenStorage.instance,
        onTrialExpired: () => unawaited(TrialGuard.instance.showLocked()),
      ),
    );
  Get.put(AuthService(dio));
  Get.put(OnboardingService(dio));
  Get.put(DeviceService(dio));
  final mainController = Get.put(
    MainController(SecureTokenStorage.instance),
    permanent: true,
  );
  await mainController.loadSettings();
  await PushService.instance.init();
  runApp(const FinzaApp());
}

class FinzaApp extends StatefulWidget {
  const FinzaApp({super.key});

  @override
  State<FinzaApp> createState() => _FinzaAppState();
}

class _FinzaAppState extends State<FinzaApp> {
  final MainController _mainController = Get.find<MainController>();
  late final AppLifecycleListener _lifecycle;
  bool _wasAway = false;

  @override
  void initState() {
    super.initState();
    // A trial may have run out while the app was in the background.
    _lifecycle = AppLifecycleListener(
      onPause: () => _wasAway = true,
      onResume: () {
        if (!_wasAway) return;
        _wasAway = false;
        unawaited(TrialGuard.instance.check());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          initialRoute: RouterName.splash,
          getPages: Pages.page,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: _mainController.locale,
          fallbackLocale: const Locale('en'),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _mainController.themeMode,
          routingCallback: (routing) {
            _mainController.updateCurrentRoute(routing?.current);
          },
          builder: (context, child) {
            final app = AppNoticeHost(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child ?? const SizedBox.shrink(),
                  const DraggableAiChatButton(),
                ],
              ),
            );
            // Screens without their own style keep a readable status bar.
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: Theme.of(context).brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: app,
            );
          },
        );
      },
    );
  }
}
