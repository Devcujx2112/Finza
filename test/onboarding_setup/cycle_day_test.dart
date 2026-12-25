import 'package:app/domain/entities/onboarding_setup/cycle_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<String> preview(CycleDay day, DateTime today) => day
      .upcomingStarts(today)
      .map((date) => '${date.day}/${date.month}/${date.year}')
      .toList();

  // A normal February follows (2027), then a leap one (2028).
  final normal = DateTime(2026, 12, 24);
  final leap = DateTime(2027, 12, 24);

  test('day 29 falls back to the 28th only in a normal February', () {
    const day = CycleDay.onDay(29);
    expect(preview(day, normal), ['29/12/2026', '29/1/2027', '28/2/2027']);
    expect(preview(day, leap), ['29/12/2027', '29/1/2028', '29/2/2028']);
  });

  test('day 30 is clamped to the end of February', () {
    const day = CycleDay.onDay(30);
    expect(preview(day, normal), ['30/12/2026', '30/1/2027', '28/2/2027']);
    expect(preview(day, leap), ['30/12/2027', '30/1/2028', '29/2/2028']);
  });

  test('the last day follows the length of each month', () {
    const day = CycleDay.lastDayOfMonth();
    expect(preview(day, normal), ['31/12/2026', '31/1/2027', '28/2/2027']);
    expect(preview(day, leap), ['31/12/2027', '31/1/2028', '29/2/2028']);
  });

  test('today is not an upcoming start', () {
    expect(preview(const CycleDay.onDay(24), normal).first, '24/1/2027');
  });

  test('the 31st means the last day of every month', () {
    expect(CycleDay.fromDay(31), const CycleDay.lastDayOfMonth());
    expect(CycleDay.fromDay(30), const CycleDay.onDay(30));
    expect(
      CycleDay.fromJson(const {'day': 31}),
      const CycleDay.lastDayOfMonth(),
    );
  });
}
