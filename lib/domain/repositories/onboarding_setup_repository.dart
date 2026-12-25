import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/models/request/complete_setup_request.dart';

abstract class OnboardingSetupRepository {
  Future<void> save(OnboardingSetupConfig config);

  Future<OnboardingSetupConfig?> read();

  Future<bool> hasCompleted();

  Future<void> clear();

  /// Sends the configuration and the budget lines in one request.
  Future<bool> submit(CompleteSetupRequest request);

  /// The answers of a questionnaire that was left half way.
  Future<void> saveDraft(Map<String, dynamic> draft);
  Future<Map<String, dynamic>?> readDraft();
  Future<void> clearDraft();

  /// Remembers for the next launch that this account has finished setup.
  Future<void> markSetupDone();
}
