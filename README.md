# notification_scheduler_kit

[![pub package](https://img.shields.io/pub/v/notification_scheduler_kit.svg)](https://pub.dev/packages/notification_scheduler_kit) [![pub points](https://img.shields.io/pub/points/notification_scheduler_kit)](https://pub.dev/packages/notification_scheduler_kit/score) [![likes](https://img.shields.io/pub/likes/notification_scheduler_kit)](https://pub.dev/packages/notification_scheduler_kit)

**Notification times that survive timezones, DST and quiet hours.**

## Why

'Remind me at 9am daily' is easy until the user flies, DST springs forward and 2:30am doesn't exist, or the reminder fires at 3am during quiet hours. Notification plugins schedule instants; computing the right instant is your problem.

## Features

- Daily and weekly (weekday-set) rules
- Timezone-aware via your offset resolver — works with any tz database
- DST spring-forward gaps shift forward instead of firing an hour off
- Quiet hours push notifications to the end of the quiet window
- Stable 31-bit notification IDs from string keys (FNV-1a)
- Pure Dart, zero dependencies — pair with flutter_local_notifications or any plugin

## Installation

```yaml
dependencies:
  notification_scheduler_kit: ^0.1.1
```

```bash
flutter pub add notification_scheduler_kit
```

## Usage

```dart
import 'package:notification_scheduler_kit/notification_scheduler_kit.dart';

// Offset resolver from your timezone database (minutes east of UTC):
int offsetFor(DateTime utc) => tzOffsetMinutes('Asia/Qatar', utc);

final when = nextOccurrence(
  const ScheduleRule.daily(hour: 9),          // 9:00 local, every day
  DateTime.now().toUtc(),
  offsetFor: offsetFor,
  quietHours: const QuietHours(22, 7),        // never 22:00-07:00
);

final weekdays = nextOccurrence(
  const ScheduleRule.weekly(weekdays: {1, 2, 3, 4, 5}, hour: 8, minute: 30),
  DateTime.now().toUtc(),
  offsetFor: offsetFor,
);

await notifications.schedule(
  id: notificationIdFor('meds-morning'), // stable across launches
  when: when,
);
```

## API

| API | Description |
| --- | --- |
| `ScheduleRule.daily / .weekly` | Local `hour`, `minute`, weekday set (1=Mon … 7=Sun) |
| `nextOccurrence(rule, afterUtc, offsetFor, quietHours)` | Next UTC instant strictly after `afterUtc` |
| `QuietHours(start, end)` | Local hours, may wrap midnight |
| `notificationIdFor(key)` | Stable positive 31-bit ID from a string |
| `OffsetResolver` | `int Function(DateTime utc)` — minutes east of UTC |

## How it works

Candidate local times are converted to UTC using the offset in force at that instant, then verified by converting back — a mismatch means the local time fell in a DST gap and is shifted forward by the gap. Quiet hours are applied in local time before conversion. Search is bounded to a year and always terminates.

## Example

See [`example/example.dart`](example/example.dart) for a runnable minimal example.

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/romaan-khan/notification_scheduler_kit).

## License

MIT © Romaan Ahmad Khan
