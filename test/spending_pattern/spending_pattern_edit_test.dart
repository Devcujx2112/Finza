import 'package:app/domain/usecases/spending_pattern_usecase.dart';
import 'package:app/src/feature/spending_pattern/spending_pattern_edit_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_spending_pattern_repository.dart';
import '../support/recording_setup_repository.dart';

void main() {
  final today = DateTime(2026, 12, 25);
  late SpendingPatternUsecase usecase;

  setUp(() async {
    final repository = MemorySpendingPatternRepository();
    await repository.upsert(planOf(DateTime(2026, 10), 10000000));
    usecase = SpendingPatternUsecase(repository, RecordingSetupRepository());
  });

  Future<SpendingPatternEditController> edit() async {
    final c = SpendingPatternEditController(usecase, clock: () => today);
    await c.load();
    return c;
  }

  Future<double?> incomeIn(int year, int month) async =>
      (await usecase.patternFor(DateTime(year, month, 9)))?.monthlyIncome;

  test('an edit starts next month, across the new year', () async {
    final c = await edit()
      ..setIncome(12000000);
    expect(await c.save(), SpendingPatternSaveOutcome.scheduled);

    expect(await incomeIn(2026, 12), 10000000);
    expect(await incomeIn(2027, 1), 12000000);
    expect(await incomeIn(2026, 9), isNull);
  });

  test('a second edit replaces the scheduled plan', () async {
    await (await edit()..setIncome(12000000)).save();
    final second = await edit();
    expect(second.draft.value!.monthlyIncome, 12000000);
    second.setIncome(15000000);
    await second.save();

    expect(await incomeIn(2026, 12), 10000000);
    expect(await incomeIn(2027, 1), 15000000);
  });

  test('going back to the current figures drops the scheduled plan', () async {
    await (await edit()..setIncome(12000000)).save();
    final outcome = await (await edit()..setIncome(10000000)).save();

    expect(outcome, SpendingPatternSaveOutcome.reverted);
    expect((await usecase.loadOverview(today)).upcoming, isNull);
  });

  test('nothing is saved without a change or with a problem', () async {
    final c = await edit();
    expect(await c.save(), isNull);

    c.setSavingGoal(10000000);
    expect(c.budgetIssue, SpendingPatternIssue.savingGoalNotBelowIncome);
    expect(await c.save(), isNull);
    expect(await incomeIn(2027, 1), 10000000);
  });
}
