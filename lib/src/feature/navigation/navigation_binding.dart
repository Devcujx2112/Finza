import 'package:app/src/feature/bottom_bar/bottom_bar_controller.dart';
import 'package:app/src/feature/profile/profile_controller.dart';
import 'package:get/get.dart';

class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    // No isRegistered check: while a route replaces this one, the old controller
    // is still registered but about to be deleted, and lazyPut swaps it. A live
    // one is left alone.
    // shortcut: after a swap GetX 4.7.3 calls onClose on the new controller, not
    // the old one; fix that before giving either of these an onClose.
    Get.lazyPut<BottomBarController>(() => BottomBarController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
