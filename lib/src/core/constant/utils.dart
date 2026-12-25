import 'dart:io';

class Utils {
  static bool get deviceType {
    if (Platform.isAndroid) return false;
    if (Platform.isIOS) return true;
    return false;
  }

  static bool startsWithNumber(String text) {
    if (text.isEmpty) return false;
    return RegExp(r'^\d').hasMatch(text);
  }
}
