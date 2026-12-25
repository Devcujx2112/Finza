import 'package:shared_preferences/shared_preferences.dart';

/// What the app keeps on the device about one account's money.
class LocalData {
  const LocalData._();

  static const List<String> _keys = <String>[
    'onboarding_setup_config',
    'onboarding_setup_draft',
    'spending_pattern_versions',
  ];

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in _keys) {
      await prefs.remove(key);
    }
  }
}
