import 'package:app/domain/entities/spending_pattern/spending_pattern.dart';
import 'package:app/domain/repositories/spending_pattern_repository.dart';

class MemorySpendingPatternRepository implements SpendingPatternRepository {
  final Map<DateTime, SpendingPattern> _versions = {};

  @override
  Future<List<SpendingPattern>> readAll() async =>
      _versions.values.toList()
        ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));

  @override
  Future<void> upsert(SpendingPattern pattern) async =>
      _versions[pattern.effectiveFrom] = pattern;

  @override
  Future<void> remove(DateTime effectiveFrom) async =>
      _versions.remove(effectiveFrom);
}

SpendingPattern planOf(DateTime month, double income, {double saving = 0}) =>
    SpendingPattern.empty(
      month,
    ).copyWith(monthlyIncome: income, monthlySavingGoal: saving);
