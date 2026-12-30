import 'package:notification_scheduler_kit/notification_scheduler_kit.dart';

void main() {
  final next = nextOccurrence(
    const ScheduleRule.daily(hour: 9),
    DateTime.now().toUtc(),
    offsetFor: (_) => 180,
  );
  assert(next.isAfter(DateTime.now().toUtc()));
}
