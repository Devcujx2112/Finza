import 'package:app/src/feature/profile/profile_controller.dart';
import 'package:get/get.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    // No isRegistered check, see NavigationBinding.
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
