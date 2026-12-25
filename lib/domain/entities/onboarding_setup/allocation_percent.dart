/// Whole percentages of [total] for each part, rounded so that parts which add
/// up to the total also add up to 100 (largest remainder).
List<int> allocationPercents(List<double> parts, double total) {
  if (total <= 0) return List<int>.filled(parts.length, 0);
  final exact = <double>[
    for (final part in parts) (part < 0 ? 0 : part) * 100 / total,
  ];
  final result = <int>[for (final value in exact) value.floor()];
  final target = exact.fold<double>(0, (sum, v) => sum + v).round();
  final order = List<int>.generate(parts.length, (i) => i)
    ..sort((a, b) => (exact[b] - result[b]).compareTo(exact[a] - result[a]));
  var missing = target - result.fold<int>(0, (sum, v) => sum + v);
  for (final index in order) {
    if (missing <= 0) break;
    result[index]++;
    missing--;
  }
  return result;
}
