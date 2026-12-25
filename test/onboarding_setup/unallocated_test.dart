import 'package:app/domain/entities/onboarding_setup/allocation_percent.dart';
import 'package:app/domain/entities/onboarding_setup/cycle_day.dart';
import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/entities/spending_pattern/spending_pattern.dart';
import 'package:app/domain/repositories/spending_pattern_repository.dart';
import 'package:app/domain/usecases/onboarding_setup_usecase.dart';
import 'package:app/domain/usecases/spending_pattern_usecase.dart';
import 'package:app/src/feature/onboarding_setup/onboarding_setup_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/recording_setup_repository.dart';

class _NoPatterns implements SpendingPatternRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

OnboardingSetupController _controller(RecordingSetupRepository repository) =>
    OnboardingSetupController(
      OnboardingSetupUsecase(repository),
      clock: () => DateTime(2026, 12, 24),
      deviceLocale: const Locale('vi', 'VN'),
      userId: () async => '7',
    );

/// Budget setup standing on the allocation question, 10,000,000 to split.
OnboardingSetupController _atAllocation(RecordingSetupRepository repository) {
  final controller = _controller(repository)
    ..selectMode(ExpenseManagementMode.budget)
    ..selectIncomeDay(const CycleDay.onDay(24))
    ..setMonthlyIncome(10000000)
    ..selectAllocationMode(BudgetAllocationMode.manual);
  controller.stepIndex.value = controller.steps.indexOf(SetupStep.allocation);
  return controller;
}

void main() {
  test('money may stay unallocated', () {
    final controller = _atAllocation(RecordingSetupRepository())
      ..setManualAllocation(SetupCategory.values.first, 4000000);

    expect(controller.unallocatedAmount, 6000000);
    expect(controller.validationIssue, isNull);
    expect(controller.canContinue, isTrue);
  });

  test('more than the budget cannot be allocated', () {
    final controller = _atAllocation(RecordingSetupRepository())
      ..setManualAllocation(SetupCategory.values.first, 10000001);

    expect(
      controller.validationIssue,
      SetupValidationIssue.allocationOverBudget,
    );
    expect(controller.canContinue, isFalse);
  });

  test('the unallocated money is not sent as a budget line', () {
    final controller = _atAllocation(RecordingSetupRepository())
      ..setManualAllocation(SetupCategory.values.first, 4000000);

    final lines = controller.budgetRequests(
      categoryName: (category) => category.id,
      fixedCostCategoryName: 'fixed',
    );

    expect(lines.single.amount, 4000000);
  });

  test('mid-cycle setup asks for the opening balance', () {
    final controller = _controller(RecordingSetupRepository())
      ..selectMode(ExpenseManagementMode.budget)
      ..selectIncomeDay(const CycleDay.onDay(5));
    expect(controller.steps, contains(SetupStep.openingBalance));

    controller.selectIncomeDay(const CycleDay.onDay(24));
    expect(controller.steps, isNot(contains(SetupStep.openingBalance)));
  });

  test('a half-finished setup is restored for the same account only', () async {
    final repository = RecordingSetupRepository();
    final first = _atAllocation(repository);
    await first.saveDraft();

    final again = _controller(repository);
    await again.prepare();
    expect(again.currentStep, SetupStep.allocation);
    expect(again.monthlyIncome.value, 10000000);

    repository.draft!['userId'] = '8';
    final other = _controller(repository);
    await other.prepare();
    expect(other.currentStep, SetupStep.method);
  });

  test('a trial account only picks its cycle day', () async {
    final controller = _controller(RecordingSetupRepository());
    await controller.prepare(trial: true);

    expect(controller.steps, const [SetupStep.analyticsCycleDay]);
    expect(controller.questionCount, 1);
    expect(controller.isLastStep, isTrue);
  });

  test('a saved plan may leave money unallocated but not overspend', () {
    final usecase = SpendingPatternUsecase(
      _NoPatterns(),
      RecordingSetupRepository(),
    );
    SpendingPattern plan(double amount) =>
        SpendingPattern.empty(DateTime(2027)).copyWith(
          monthlyIncome: 10000000,
          categoryAllocations: {SetupCategory.values.first.id: amount},
        );

    expect(usecase.validate(plan(4000000)), isEmpty);
    expect(usecase.validate(plan(11000000)), [
      SpendingPatternIssue.allocationOverBudget,
    ]);
  });

  test('percentages of the parts add up to 100', () {
    final third = allocationPercents(<double>[1, 1, 1], 3);
    expect(third.fold<int>(0, (a, b) => a + b), 100);
    expect(allocationPercents(<double>[0, 0], 0), [0, 0]);
    expect(allocationPercents(<double>[4000000, 6000000], 10000000), [40, 60]);
  });
}
