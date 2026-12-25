import 'dart:convert';

import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/repositories/onboarding_setup_repository.dart';
import 'package:app/models/request/complete_setup_request.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/data/repositories/api_call.dart';
import 'package:app/src/data/network/services/onboarding_service.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingSetupRepositoryImpl implements OnboardingSetupRepository {
  const OnboardingSetupRepositoryImpl();

  static const String _configKey = 'onboarding_setup_config';

  @override
  Future<void> save(OnboardingSetupConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_configKey, jsonEncode(config.toJson()));
  }

  @override
  Future<OnboardingSetupConfig?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_configKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return OnboardingSetupConfig.fromJson(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
      );
    } on FormatException {
      await prefs.remove(_configKey);
      return null;
    }
  }

  @override
  Future<bool> hasCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_configKey) ?? '').isNotEmpty;
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_configKey);
  }

  @override
  Future<bool> submit(CompleteSetupRequest request) async {
    await apiCall(() => Get.find<OnboardingService>().complete(request));
    return true;
  }

  static const String draftKey = 'onboarding_setup_draft';

  @override
  Future<void> saveDraft(Map<String, dynamic> draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(draftKey, jsonEncode(draft));
  }

  @override
  Future<Map<String, dynamic>?> readDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(draftKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return (jsonDecode(raw) as Map).cast<String, dynamic>();
    } on FormatException {
      await prefs.remove(draftKey);
      return null;
    }
  }

  @override
  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(draftKey);
  }

  @override
  Future<void> markSetupDone() =>
      SecureTokenStorage.instance.saveSetupDone(true);
}
