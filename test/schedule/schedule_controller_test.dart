import 'package:app/src/feature/schedule/models/day_event_model.dart';
import 'package:app/src/feature/schedule/models/schedule_item_model.dart';
import 'package:app/src/feature/schedule/schedule_controller.dart';
import 'package:flutter_test/flutter_test.dart';

ScheduleItemModel _item(String id, DateTime date, String start) =>
    ScheduleItemModel(
      id: id,
      title: id,
      date: date,
      startTime: start,
      endTime: '23:00',
    );

DayEventModel _event(String id, DateTime date, {bool yearly = false}) =>
    DayEventModel(
      id: id,
      title: id,
      date: date,
      type: DayEventType.birthday,
      colorValue: 0xFF276EF1,
      iconKey: 'cake',
      repeatsYearly: yearly,
    );

void main() {
  final day = DateTime(2026, 11, 3);
  late ScheduleController c;

  // Without onInit, so the sample data stays out.
  setUp(() => c = ScheduleController());

  Iterable<String> idsOn(DateTime date) =>
      c.scheduleItemsOn(date).map((item) => item.id);

  test('activities are listed by start time, on their day only', () {
    c
      ..addScheduleItem(_item('late', day, '18:00'))
      ..addScheduleItem(_item('early', DateTime(2026, 11, 3, 23), '08:00'))
      ..addScheduleItem(_item('other', DateTime(2026, 11, 4), '07:00'));

    expect(idsOn(day), ['early', 'late']);
  });

  test('editing moves an activity, completing toggles it', () {
    final item = _item('a', day, '08:00');
    c
      ..addScheduleItem(item)
      ..updateScheduleItem(item.copyWith(date: DateTime(2026, 11, 5)))
      ..toggleComplete('a');

    expect(idsOn(day), isEmpty);
    expect(c.items.single.isCompleted, isTrue);
    c.toggleComplete('a');
    expect(c.items.single.isCompleted, isFalse);
  });

  test('undo puts a deleted activity back in its place, once', () {
    for (final id in ['a', 'b', 'c']) {
      c.addScheduleItem(_item(id, day, '08:00'));
    }
    c.deleteScheduleItem('b');
    expect(c.items.map((e) => e.id), ['a', 'c']);

    c
      ..undoDelete()
      ..undoDelete();
    expect(c.items.map((e) => e.id), ['a', 'b', 'c']);
  });

  test('undo restores a deleted day event', () {
    c
      ..addDayEvent(_event('a', day))
      ..addDayEvent(_event('b', day))
      ..deleteDayEvent('a')
      ..undoDeleteDayEvent();

    expect(c.userEvents.map((e) => e.id), ['a', 'b']);
  });

  test('a yearly event returns each year, never before it began', () {
    c.addDayEvent(_event('a', DateTime(2020, 11, 3), yearly: true));

    expect(c.dayEventsOn(day), hasLength(1));
    expect(c.dayEventsOn(DateTime(2019, 11, 3)), isEmpty);
  });

  test('the calendar marks holidays, events and activities', () {
    c
      ..addScheduleItem(_item('a', DateTime(2026, 9, 30), '08:00'))
      ..addDayEvent(_event('b', DateTime(2026, 9, 2)));

    final marks = c.markersForMonth(DateTime(2026, 9));
    // National Day, Mid-Autumn, and the activity on the last day.
    expect(marks.keys, [2, 25, 30]);
    expect(marks[2]!.hasHoliday, isTrue);
    expect(marks[2]!.eventColors, hasLength(1));
    expect(marks[30]!.hasSchedule, isTrue);
  });

  test('months step across the new year', () {
    c.selectedMonth.value = DateTime(2026, 12);
    c.nextMonth();
    expect(c.selectedMonth.value, DateTime(2027));
    c.previousMonth();
    expect(c.selectedMonth.value, DateTime(2026, 12));
  });
}
