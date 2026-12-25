import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:app/src/feature/profile/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _Storage implements TokenStorage {
  String? token = 'token';
  String? language = 'vi';
  bool? darkMode = false;
  bool? chatWithAI;

  @override
  Future<String?> getAccessToken() async => token;
  @override
  Future<String?> getLanguage() async => language;
  @override
  Future<void> saveLanguage(String value) async => language = value;
  @override
  Future<bool?> getDarkMode() async => darkMode;
  @override
  Future<void> saveDarkMode(bool value) async => darkMode = value;
  @override
  Future<bool?> getChatWithAIEnabled() async => chatWithAI;
  @override
  Future<void> saveChatWithAIEnabled(bool value) async => chatWithAI = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(Get.reset);

  testWidgets('language, theme and AI chat survive a restart', (tester) async {
    final storage = _Storage();
    final main = Get.put(MainController(storage));
    await main.loadSettings();
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final profile = ProfileController();
    expect(profile.languageCode, 'vi');
    expect(profile.isDarkMode, isFalse);

    await tester.runAsync(() => profile.changeLanguage('en'));
    profile
      ..changeModeTheme(true)
      ..setChatWithAIEnabled(true);
    await tester.pumpAndSettle();
    expect(profile.languageCode, 'en');
    expect(Get.locale, const Locale('en'));

    final restarted = MainController(storage);
    await restarted.loadSettings();
    expect(restarted.languageCode, 'en');
    expect(restarted.isDarkMode, isTrue);
    expect(restarted.isChatWithAIEnabled, isTrue);
  });
}
