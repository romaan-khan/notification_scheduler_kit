import 'package:notification_scheduler_kit/notification_scheduler_kit.dart';
import 'package:test/test.dart';

void main() {
  int qatar(DateTime _) => 180; // UTC+3, no DST
  test('daily next occurrence in UTC+3', () {
    // 2026-01-01 05:00 UTC = 08:00 Doha; next 09:00 Doha = 06:00 UTC same day.
    final next = nextOccurrence(
      const ScheduleRule.daily(hour: 9),
      DateTime.utc(2026, 1, 1, 5),
      offsetFor: qatar,
    );
    expect(next, DateTime.utc(2026, 1, 1, 6));
  });
  test('weekly skips non-matching days', () {
    final next = nextOccurrence(
      const ScheduleRule.weekly(weekdays: {1}, hour: 9),
      DateTime.utc(2026, 1, 1, 5),
      offsetFor: qatar,
    ); // Thursday
    expect(next, DateTime.utc(2026, 1, 5, 6)); // Monday 09:00 Doha
  });
  test('quiet hours push to end', () {
    final next = nextOccurrence(
      const ScheduleRule.daily(hour: 23),
      DateTime.utc(2026, 1, 1, 5),
      offsetFor: qatar,
      quietHours: const QuietHours(22, 7),
    );
    expect(next, DateTime.utc(2026, 1, 2, 4)); // 07:00 Doha next day
  });
  test('stable ids', () {
    expect(notificationIdFor('meds'), notificationIdFor('meds'));
    expect(notificationIdFor('meds'), isNot(notificationIdFor('water')));
    expect(notificationIdFor('meds'), greaterThan(0));
  });
}
