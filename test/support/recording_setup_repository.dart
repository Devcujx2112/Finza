import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/repositories/onboarding_setup_repository.dart';
import 'package:app/models/request/complete_setup_request.dart';

class RecordingSetupRepository implements OnboardingSetupRepository {
  RecordingSetupRepository({this.accepted = true});

  final bool accepted;
  final List<CompleteSetupRequest> requests = <CompleteSetupRequest>[];
  OnboardingSetupConfig? saved;
  Map<String, dynamic>? draft;
  bool setupDone = false;

  @override
  Future<bool> submit(CompleteSetupRequest request) async {
    requests.add(request);
    return accepted;
  }

  @override
  Future<void> save(OnboardingSetupConfig config) async => saved = config;

  @override
  Future<OnboardingSetupConfig?> read() async => saved;

  @override
  Future<bool> hasCompleted() async => saved != null;

  @override
  Future<void> clear() async => saved = null;

  @override
  Future<void> saveDraft(Map<String, dynamic> value) async => draft = value;

  @override
  Future<Map<String, dynamic>?> readDraft() async => draft;

  @override
  Future<void> clearDraft() async => draft = null;

  @override
  Future<void> markSetupDone() async => setupDone = true;
}
