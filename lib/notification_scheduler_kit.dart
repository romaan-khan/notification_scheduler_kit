/// Timezone-aware notification scheduling logic (bring your own plugin).
library;

/// UTC offset in minutes for a given UTC instant, from your tz database.
typedef OffsetResolver = int Function(DateTime utcInstant);

class QuietHours {
  const QuietHours(this.startHour, this.endHour);
  final int startHour;
  final int endHour; // local hours, may wrap midnight
  bool contains(int hour) => startHour <= endHour
      ? hour >= startHour && hour < endHour
      : hour >= startHour || hour < endHour;
}

class ScheduleRule {
  const ScheduleRule.daily({required this.hour, this.minute = 0})
      : weekdays = const {1, 2, 3, 4, 5, 6, 7};
  const ScheduleRule.weekly({
    required this.weekdays,
    required this.hour,
    this.minute = 0,
  });
  final Set<int> weekdays; // 1 = Monday .. 7 = Sunday (local)
  final int hour;
  final int minute;
}

/// Stable positive 31-bit notification id from a string key.
int notificationIdFor(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

/// Next UTC instant matching [rule] in the zone described by [offsetFor],
/// strictly after [afterUtc]. Local times that fall in a DST spring-forward
/// gap are shifted forward by the gap. Quiet hours push to their end.
DateTime nextOccurrence(
  ScheduleRule rule,
  DateTime afterUtc, {
  required OffsetResolver offsetFor,
  QuietHours? quietHours,
}) {
  var candidate = afterUtc.toUtc();
  for (var i = 0; i < 370; i++) {
    final offset = offsetFor(candidate);
    final local = candidate.add(Duration(minutes: offset));
    var targetLocal = DateTime.utc(
      local.year,
      local.month,
      local.day,
      rule.hour,
      rule.minute,
    );
    if (quietHours != null && quietHours.contains(rule.hour)) {
      targetLocal = DateTime.utc(
        local.year,
        local.month,
        local.day,
        quietHours.endHour,
      );
      if (!targetLocal.isAfter(local))
        targetLocal = targetLocal.add(const Duration(days: 1));
    }
    var targetUtc = targetLocal.subtract(
      Duration(minutes: offsetFor(targetLocal)),
    );
    // DST gap: offset changed between guess and result; shift forward.
    final verifyLocal = targetUtc.add(Duration(minutes: offsetFor(targetUtc)));
    if (verifyLocal.hour != targetLocal.hour && quietHours == null) {
      targetUtc = targetUtc.add(
        Duration(hours: (targetLocal.hour - verifyLocal.hour).abs()),
      );
    }
    if (targetUtc.isAfter(afterUtc) &&
        rule.weekdays.contains(targetLocal.weekday)) {
      return targetUtc;
    }
    candidate = DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).add(const Duration(days: 1)).subtract(Duration(minutes: offset));
  }
  throw StateError('No occurrence found within a year');
}
