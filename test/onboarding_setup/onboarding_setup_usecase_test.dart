import 'package:app/domain/entities/onboarding_setup/cycle_day.dart';
import 'package:app/domain/entities/onboarding_setup/custom_category.dart';
import 'package:app/domain/entities/onboarding_setup/fixed_expense.dart';
import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/usecases/onboarding_setup_usecase.dart';
import 'package:app/models/onboarding/setup_user_budget_request_model.dart';
import 'package:app/src/core/constant/constant.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/recording_setup_repository.dart';

OnboardingSetupConfig _config(
  ExpenseManagementMode mode, {
  CycleDay day = const CycleDay.onDay(5),
}) => OnboardingSetupConfig(
  mode: mode,
  cycleStartDay: day,
  monthlyIncome: mode == ExpenseManagementMode.budget ? 25000000 : 0,
  monthlySavingGoal: mode == ExpenseManagementMode.budget ? 5000000 : 0,
  fixedExpenses: const <FixedExpense>[],
  allocationMode: null,
  customCategories: const <CustomCategory>[],
  budgetAllocations: const <String, double>{},
  completedAt: DateTime(2026, 10, 6),
);

const _budgetLine = SetupUserBudgetRequestModel(
  typeCost: Constants.flexibleCosts,
  nameCost: 'Di chuyển',
  amount: 2000000,
  categoriesName: 'Di chuyển',
  stringIcon: '🚕',
);

void main() {
  test('spending analysis sends only the cycle day', () async {
    final repository = RecordingSetupRepository();
    final saved = await OnboardingSetupUsecase(repository).completeSetup(
      _config(ExpenseManagementMode.analytics),
      budgets: const [_budgetLine],
      countryCode: 'VN',
      openingBalance: 1,
    );

    expect(saved, isTrue);
    final request = repository.requests.single;
    expect(request.spendingMethod, Constants.expenditureAnalysis);
    expect(request.dayStarted, 5);
    expect(request.isLastDayOfMonth, isFalse);
    expect(request.totalInCome, isNull);
    expect(request.countryCode, isNull);
    expect(request.openingBalance, isNull);
    expect(request.budgets, isEmpty);
    expect(repository.saved, isNotNull);
    expect(repository.setupDone, isTrue);
  });

  test('budget management sends everything in one request', () async {
    final repository = RecordingSetupRepository();
    final saved = await OnboardingSetupUsecase(repository).completeSetup(
      _config(ExpenseManagementMode.budget),
      budgets: const [_budgetLine, _budgetLine],
      countryCode: 'VN',
      openingBalance: 0,
    );

    expect(saved, isTrue);
    final request = repository.requests.single;
    expect(request.spendingMethod, Constants.budgetManagement);
    expect(request.totalInCome, 25000000);
    expect(request.monthlySaving, 5000000);
    expect(request.countryCode, 'VN');
    expect(request.openingBalance, 0);
    expect(request.budgets, hasLength(2));
    expect(request.toJson()['budgets'], isA<List<dynamic>>());
  });

  test('the last day of the month is sent as a flag, without a day', () {
    final request = OnboardingSetupUsecase.requestOf(
      _config(
        ExpenseManagementMode.analytics,
        day: const CycleDay.lastDayOfMonth(),
      ),
    );

    expect(request.dayStarted, isNull);
    expect(request.isLastDayOfMonth, isTrue);
  });

  test('a declined request leaves setup open and keeps the draft', () async {
    final repository = RecordingSetupRepository(accepted: false)
      ..draft = <String, dynamic>{'step': 'income'};
    final saved = await OnboardingSetupUsecase(repository).completeSetup(
      _config(ExpenseManagementMode.budget),
      budgets: const [_budgetLine],
    );

    expect(saved, isFalse);
    expect(repository.saved, isNull);
    expect(repository.draft, isNotNull);
    expect(repository.setupDone, isFalse);
  });
}
