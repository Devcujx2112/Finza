import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/router/router_name.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  MainController(this._tokenStorage);

  final TokenStorage _tokenStorage;

  final RxBool _isDarkMode = false.obs;
  bool get isDarkMode => _isDarkMode.value;
  ThemeMode get themeMode =>
      _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  static const String _defaultLanguageCode = 'en';
  static const String _vietnameseLanguageCode = 'vi';

  final Rx<Locale> _locale = const Locale(_defaultLanguageCode).obs;
  Locale get locale => _locale.value;
  String get languageCode => _locale.value.languageCode;
  String get selectedLanguageLabel =>
      languageCode == _vietnameseLanguageCode ? 'Tiếng Việt' : 'English';

  final RxBool _isChatWithAIEnabled = false.obs;
  bool get isChatWithAIEnabled => _isChatWithAIEnabled.value;

  final RxBool _isLoggedIn = false.obs;
  bool get isLoggedIn => _isLoggedIn.value;
  bool get shouldShowAiChatButton =>
      _isLoggedIn.value &&
      _isChatWithAIEnabled.value &&
      !_excludedAiChatRoutes.contains(_currentRoute.value);

  final RxString _currentRoute = RouterName.splash.obs;
  String get currentRoute => _currentRoute.value;

  final Rxn<Offset> _aiChatButtonOffset = Rxn<Offset>();
  Offset? get aiChatButtonOffset => _aiChatButtonOffset.value;

  static const Set<String> _excludedAiChatRoutes = {
    RouterName.splash,
    RouterName.onboarding,
    RouterName.onboardingSetup,
    RouterName.trialNotice,
    RouterName.mainLogin,
    RouterName.login,
    RouterName.signUp,
    RouterName.forgotPassword,
    RouterName.verifyCode,
    RouterName.newPassword,
  };

  Future<void> loadSettings() async {
    final savedDarkMode = await _tokenStorage.getDarkMode();
    final accessToken = await _tokenStorage.getAccessToken();
    final savedLanguage = await _tokenStorage.getLanguage();
    final chatWithAIEnabled = await _tokenStorage.getChatWithAIEnabled();
    final isFirstLaunch = savedLanguage == null;
    final deviceLanguage = savedLanguage == null ? _deviceLanguageCode : null;
    final languageCode = _normalizeLanguageCode(
      savedLanguage ?? deviceLanguage ?? _defaultLanguageCode,
    );
    _isDarkMode.value =
        savedDarkMode ??
        ui.PlatformDispatcher.instance.platformBrightness == Brightness.dark;
    _locale.value = Locale(languageCode);
    // The device language decides the language once, on the first launch.
    // Saving it here means a later change to the phone's language does not
    // move the app off what the user has been reading. Nothing is saved while
    // the phone has not reported a language yet.
    if (isFirstLaunch && deviceLanguage != null) {
      await _tokenStorage.saveLanguage(languageCode);
    }
    _isChatWithAIEnabled.value = chatWithAIEnabled ?? false;
    _isLoggedIn.value = accessToken != null && accessToken.isNotEmpty;
  }

  Future<void> changeModeTheme(bool value) async {
    _isDarkMode.value = value;
    Get.changeThemeMode(themeMode);
    await _tokenStorage.saveDarkMode(value);
  }

  Future<void> enableAI(bool value) async {
    _isChatWithAIEnabled.value = value;
    await _tokenStorage.saveChatWithAIEnabled(value);
  }

  Future<void> changeLanguage(String languageCode) async {
    final normalizedLanguageCode = _normalizeLanguageCode(languageCode);
    final nextLocale = Locale(normalizedLanguageCode);
    _locale.value = nextLocale;
    Get.updateLocale(nextLocale);
    await _tokenStorage.saveLanguage(normalizedLanguageCode);
  }

  Future<void> refreshLoginState() async {
    final accessToken = await _tokenStorage.getAccessToken();
    _isLoggedIn.value = accessToken != null && accessToken.isNotEmpty;
  }

  void updateCurrentRoute(String? route) {
    if (route == null || route.isEmpty) return;
    _currentRoute.value = route;
  }

  void markLoggedOut() {
    _isLoggedIn.value = false;
    _aiChatButtonOffset.value = null;
  }

  void setAiChatButtonOffset(Offset offset) {
    _aiChatButtonOffset.value = offset;
  }

  /// The language the phone is set to, or null when it is not known. Read only
  /// until a language has been saved.
  String? get _deviceLanguageCode {
    final dispatcher = ui.PlatformDispatcher.instance;
    for (final locale in <Locale>[dispatcher.locale, ...dispatcher.locales]) {
      final code = locale.languageCode;
      if (code.isNotEmpty && code != 'und') return code;
    }
    // `locale` can still be undefined this early; the process locale is not.
    final name = Platform.localeName.split(RegExp('[_.-]')).first;
    return name.isEmpty || name == 'und' || name == 'C' ? null : name;
  }

  /// Vietnamese phones start in Vietnamese. Every other language, including
  /// ones the app has no translation for, starts in English.
  String _normalizeLanguageCode(String languageCode) {
    return languageCode == _vietnameseLanguageCode
        ? _vietnameseLanguageCode
        : _defaultLanguageCode;
  }
}
