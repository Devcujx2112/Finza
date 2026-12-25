import 'package:app/domain/entities/onboarding_setup/cycle_day.dart';
import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/usecases/onboarding_setup_usecase.dart';
import 'package:app/models/request/complete_setup_request.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/feature/onboarding_setup/onboarding_setup_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/recording_setup_repository.dart';

class _RefusingRepository extends RecordingSetupRepository {
  @override
  Future<bool> submit(CompleteSetupRequest request) async =>
      throw AppException(statusCode: 500, message: 'server text');
}

OnboardingSetupController _controller(RecordingSetupRepository repository) =>
    OnboardingSetupController(
      OnboardingSetupUsecase(repository),
      clock: () => DateTime(2026, 12, 24),
      deviceLocale: const Locale('vi', 'VN'),
      userId: () async => '7',
    );

/// Answers every question of the budget path, up to the review screen.
OnboardingSetupController _atCompletion(RecordingSetupRepository repository) {
  final c = _controller(repository)
    ..selectMode(ExpenseManagementMode.budget)
    ..goNext()
    ..selectIncomeDay(const CycleDay.onDay(5))
    ..goNext();
  expect(c.currentStep, SetupStep.openingBalance);
  c.openingBalance.value = 3000000;
  c
    ..goNext()
    ..setMonthlyIncome(20000000)
    ..goNext()
    ..selectSavingGoalPreset(5000000)
    ..goNext()
    ..addFixedExpense(' Tiền nhà ', 5000000)
    ..goNext()
    ..selectAllocationMode(BudgetAllocationMode.automatic)
    ..goNext();
  return c;
}

Future<bool> _persist(OnboardingSetupController c, List<String> errors) =>
    c.persist(
      categoryName: (category) => category.id,
      fixedCostCategoryName: 'fixed',
      showError: errors.add,
      fallbackError: 'fallback',
    );

void main() {
  test('the budget path sends what was answered', () async {
    final repository = RecordingSetupRepository();
    final c = _atCompletion(repository);
    expect(c.currentStep, SetupStep.completion);

    final errors = <String>[];
    expect(await _persist(c, errors), isTrue);
    expect(errors, isEmpty);

    final request = repository.requests.single;
    expect(request.dayStarted, 5);
    expect(request.totalInCome, 20000000);
    expect(request.monthlySaving, 5000000);
    expect(request.openingBalance, 3000000);
    expect(request.countryCode, 'VN');
    expect(request.budgets.first.nameCost, 'Tiền nhà');
    // The parts plus what stays unallocated are exactly the spending budget.
    final sent = request.budgets.fold<num>(0, (sum, b) => sum + b.amount);
    expect(sent + c.unallocatedAmount, 15000000);
  });

  test('a question without an answer cannot be passed', () {
    final c = _controller(RecordingSetupRepository())..goNext();
    expect(c.currentStep, SetupStep.method);

    c
      ..selectMode(ExpenseManagementMode.budget)
      ..goNext()
      ..goNext();
    expect(c.currentStep, SetupStep.incomeDay);
  });

  test('saving goal and fixed costs must fit the income', () {
    final c = _controller(RecordingSetupRepository())
      ..selectMode(ExpenseManagementMode.budget)
      ..selectIncomeDay(const CycleDay.onDay(24))
      ..setMonthlyIncome(5000000);
    c.stepIndex.value = c.steps.indexOf(SetupStep.savingGoal);
    c.selectSavingGoalPreset(5000000);
    expect(c.validationIssue, SetupValidationIssue.savingGoalNotBelowIncome);
    expect(c.canContinue, isFalse);

    c
      ..selectSavingGoalPreset(2000000)
      ..goNext()
      ..addFixedExpense('Nhà', 3000001);
    expect(c.validationIssue, SetupValidationIssue.commitmentsExceedIncome);
    expect(c.canContinue, isFalse);
  });

  test('a refused save shows the reason and can be tried again', () async {
    final repository = _RefusingRepository();
    final c = _atCompletion(repository);
    final errors = <String>[];

    expect(await _persist(c, errors), isFalse);
    expect(errors, ['server text']);
    expect(c.isSaving.value, isFalse);
    expect(repository.setupDone, isFalse);
  });
}
