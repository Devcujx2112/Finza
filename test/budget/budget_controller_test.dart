import 'package:app/domain/usecases/spending_pattern_usecase.dart';
import 'package:app/src/feature/budget/budget_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_spending_pattern_repository.dart';
import '../support/recording_setup_repository.dart';

void main() {
  late MemorySpendingPatternRepository plans;

  setUp(() => plans = MemorySpendingPatternRepository());

  /// On November 2026, a month without sample expenses.
  Future<BudgetController> open() async {
    final c = BudgetController(
      spendingPatternUsecase: SpendingPatternUsecase(
        plans,
        RecordingSetupRepository(),
      ),
      clock: () => DateTime(2026, 11, 20),
    )..onInit();
    addTearDown(c.onDelete.call);
    c.setSelectedMonth(DateTime(2026, 11, 20));
    await pumpEventQueue();
    return c;
  }

  void add(BudgetController c, double amount, DateTime date) => c.addExpense(
    amount: amount,
    categoryId: 'food',
    date: date,
    note: ' Ăn trưa ',
  );

  test('adding, editing and deleting move the totals', () async {
    await plans.upsert(planOf(DateTime(2026, 11), 10000000, saving: 2000000));
    final c = await open();
    expect(c.monthlyBudget.value, 8000000);
    expect(c.totalSpent, 0);

    add(c, 2000000, DateTime(2026, 11, 3));
    final item = c.filteredExpenses.single;
    expect(item.note, 'Ăn trưa');
    expect(c.remainingBudget, 6000000);
    expect(c.budgetProgressPercentage, 25);

    c.editExpense(
      id: item.id,
      amount: 9000000,
      categoryId: 'food',
      date: item.date,
      note: '',
    );
    expect(c.remainingBudget, -1000000);
    expect(c.budgetProgressRatio, 1);

    c.deleteExpense(item.id);
    expect(c.totalSpent, 0);
  });

  test('an expense in another month moves the screen there', () async {
    final c = await open();
    add(c, 1000, DateTime(2026, 12, 31, 23, 59));
    await pumpEventQueue();

    expect(c.selectedMonth.value, DateTime(2026, 12));
    expect(c.filteredExpenses, hasLength(1));
    expect(c.isDayExpanded('2026-12-31'), isTrue);

    c.changeMonth(1);
    expect(c.selectedMonth.value, DateTime(2027));
    expect(c.filteredExpenses, isEmpty);
  });

  test('days are grouped newest first with their own totals', () async {
    final c = await open();
    add(c, 1000, DateTime(2026, 11, 3, 8));
    add(c, 2000, DateTime(2026, 11, 3, 20));
    add(c, 5000, DateTime(2026, 11, 9));

    final groups = c.groupedExpensesByDay;
    expect(groups.keys, ['2026-11-09', '2026-11-03']);
    expect(groups['2026-11-03']!.totalAmount, 3000);
  });

  test('each month shows the plan that was in force', () async {
    await plans.upsert(planOf(DateTime(2026, 11), 10000000));
    await plans.upsert(planOf(DateTime(2026, 12), 12000000));
    final c = await open();
    expect(c.monthlyBudget.value, 10000000);
    expect(c.upcomingPlan.value?.monthlyIncome, 12000000);

    c.changeMonth(1);
    await pumpEventQueue();
    expect(c.monthlyBudget.value, 12000000);
  });
}
