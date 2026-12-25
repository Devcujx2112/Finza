import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/feature/bottom_bar/bottom_bar_controller.dart';
import 'package:app/src/feature/main_controller/main_controller.dart';
import 'package:app/src/feature/navigation/navigation_binding.dart';
import 'package:app/src/feature/profile/profile_binding.dart';
import 'package:app/src/feature/profile/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Finds its controller while being built, like NavigationView does.
class _Home extends StatelessWidget {
  _Home();

  final BottomBarController controller = Get.find<BottomBarController>();

  @override
  Widget build(BuildContext context) => const Scaffold();
}

class _Profile extends StatelessWidget {
  _Profile();

  final ProfileController controller = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) => const Scaffold();
}

Future<void> _pumpApp(WidgetTester tester) async {
  Get.put(MainController(SecureTokenStorage.instance), permanent: true);
  await tester.pumpWidget(
    GetMaterialApp(
      initialRoute: '/home',
      getPages: [
        GetPage(
          name: '/home',
          page: () => _Home(),
          binding: NavigationBinding(),
        ),
        GetPage(
          name: '/navigationMenu',
          page: () => _Home(),
          binding: NavigationBinding(),
        ),
        GetPage(
          name: '/profile',
          page: () => _Profile(),
          binding: ProfileBinding(),
        ),
        GetPage(name: '/other', page: () => const Scaffold()),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  for (final target in ['/home', '/navigationMenu']) {
    testWidgets('returning to $target replaces the controllers', (
      tester,
    ) async {
      await _pumpApp(tester);
      final oldBar = Get.find<BottomBarController>()..changeTap(3);
      final oldProfile = Get.find<ProfileController>();

      // Twice: every return has to work, not only the first one.
      for (var i = 0; i < 2; i++) {
        Get.toNamed('/other');
        await tester.pumpAndSettle();
        Get.offAllNamed(target);
        await tester.pumpAndSettle();

        final bar = Get.find<BottomBarController>();
        expect(bar, isNot(same(oldBar)));
        expect(bar.currentIndex.value, 0);
        // The screen and later lookups share one instance.
        expect(tester.widget<_Home>(find.byType(_Home)).controller, same(bar));
        expect(Get.find<ProfileController>(), isNot(same(oldProfile)));
      }
    });
  }

  testWidgets('a screen on top of home keeps the same controllers', (
    tester,
  ) async {
    await _pumpApp(tester);
    final bar = Get.find<BottomBarController>()..changeTap(2);
    final profile = Get.find<ProfileController>();

    Get.toNamed('/profile');
    await tester.pumpAndSettle();
    expect(Get.find<ProfileController>(), same(profile));
    Get.back();
    await tester.pumpAndSettle();

    expect(Get.find<BottomBarController>(), same(bar));
    expect(bar.currentIndex.value, 2);
    expect(Get.find<ProfileController>(), same(profile));
  });

  testWidgets('leaving home releases the controllers', (tester) async {
    await _pumpApp(tester);
    Get.find<ProfileController>();

    Get.offAllNamed('/other');
    await tester.pumpAndSettle();

    expect(Get.isRegistered<BottomBarController>(), isFalse);
    expect(Get.isRegistered<ProfileController>(), isFalse);
  });

  testWidgets('the profile route survives being replaced by itself', (
    tester,
  ) async {
    await _pumpApp(tester);
    Get.offAllNamed('/profile');
    await tester.pumpAndSettle();
    Get.toNamed('/other');
    await tester.pumpAndSettle();
    Get.offAllNamed('/profile');
    await tester.pumpAndSettle();

    expect(
      tester.widget<_Profile>(find.byType(_Profile)).controller,
      same(Get.find<ProfileController>()),
    );
  });
}
