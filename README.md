# notification_scheduler_kit

Reliable local-notification scheduling logic for Dart and Flutter: daily and weekly rules, timezone offsets, DST gaps, and quiet hours.

## Install

```yaml
dependencies:
  notification_scheduler_kit: ^0.1.0
```

## Usage

```dart
final when = nextOccurrence(ScheduleRule.daily(hour: 9), DateTime.now().toUtc(), offsetFor: tzOffsetMinutes);
await notifications.schedule(id: notificationIdFor('meds'), when: when);
```

## License

MIT © Romaan Ahmad Khan
