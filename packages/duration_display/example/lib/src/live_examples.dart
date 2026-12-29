// packages/duration_display/example/lib/src/live_examples.dart

import 'package:duration_display/duration_display.dart';
import 'package:material_ui/material_ui.dart';

/// Durations that update themselves: one counts up, two count down.
class LiveExamples extends StatefulWidget {
  /// Creates the live examples. Tests can pass their own [clock].
  const new({this.clock = DateTime.now, super.key});

  /// Reads the current time.
  final ValueGetter<DateTime> clock;

  @override
  State<LiveExamples> createState() => _LiveExamplesState();
}

class _LiveExamplesState extends State<LiveExamples> {
  late final DateTime _opened = widget.clock();

  DateTime _nextNewYear() => DateTime(widget.clock().year + 1);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      const Text('Live: time since you opened this page'),
      Chip(
        label: DurationTicker.between(
          start: () => _opened,
          end: widget.clock,
          builder: (context, value) => DurationThumbnail(value: value),
        ),
      ),
      const SizedBox(height: 8),
      const Text('Live: time until the next new year'),
      DurationTicker.between(
        start: widget.clock,
        end: _nextNewYear,
        builder: (context, value) => DurationBoard(value: value),
      ),
      const SizedBox(height: 8),
      const Text('Live: five minutes, counting down'),
      DurationTicker(
        value: const CalendarDuration(minutes: 5),
        countDown: true,
        clock: widget.clock,
        builder: (context, value) => value.isNegative
            ? const Text('Time is up')
            : DurationBoard(value: value),
      ),
    ],
  );
}
