import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/repositories/onboarding_setup_repository.dart';
import 'package:app/models/onboarding/setup_user_budget_request_model.dart';
import 'package:app/models/request/complete_setup_request.dart';
import 'package:app/src/core/constant/constant.dart';

class OnboardingSetupUsecase {
  OnboardingSetupUsecase(this._repository);

  final OnboardingSetupRepository _repository;

  /// One request; nothing is kept as finished on this device unless the
  /// server accepted all of it.
  Future<bool> completeSetup(
    OnboardingSetupConfig config, {
    List<SetupUserBudgetRequestModel> budgets = const [],
    String? countryCode,
    int? openingBalance,
  }) async {
    final accepted = await _repository.submit(
      requestOf(
        config,
        budgets: budgets,
        countryCode: countryCode,
        openingBalance: openingBalance,
      ),
    );
    if (!accepted) return false;
    await _repository.save(config);
    await _repository.markSetupDone();
    await _repository.clearDraft();
    return true;
  }

  static CompleteSetupRequest requestOf(
    OnboardingSetupConfig config, {
    List<SetupUserBudgetRequestModel> budgets = const [],
    String? countryCode,
    int? openingBalance,
  }) {
    final isBudget = config.mode == ExpenseManagementMode.budget;
    final cycle = config.cycleStartDay;
    return CompleteSetupRequest(
      spendingMethod: isBudget
          ? Constants.budgetManagement
          : Constants.expenditureAnalysis,
      dayStarted: cycle.isLastDayOfMonth ? null : cycle.day,
      isLastDayOfMonth: cycle.isLastDayOfMonth,
      totalInCome: isBudget ? config.monthlyIncome.round() : null,
      monthlySaving: isBudget ? config.monthlySavingGoal.round() : null,
      countryCode: isBudget ? countryCode : null,
      openingBalance: isBudget ? openingBalance : null,
      budgets: isBudget ? budgets : const [],
    );
  }

  Future<OnboardingSetupConfig?> readSetup() => _repository.read();

  Future<bool> hasCompletedSetup() => _repository.hasCompleted();

  Future<void> resetSetup() => _repository.clear();

  Future<void> saveDraft(Map<String, dynamic> draft) =>
      _repository.saveDraft(draft);

  Future<Map<String, dynamic>?> readDraft() => _repository.readDraft();
}
