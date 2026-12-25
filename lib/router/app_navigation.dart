import 'package:app/router/router_name.dart';
import 'package:get/get.dart';

/// Opens the sign-in screen with nothing behind it but the welcome screen, so
/// Back leaves to the welcome screen as usual.
void openLogin({Map<String, dynamic>? arguments}) {
  // The futures of these calls complete when the route is popped, so they are
  // not awaited.
  Get.offAllNamed(RouterName.mainLogin);
  Get.toNamed(RouterName.login, arguments: arguments);
}
