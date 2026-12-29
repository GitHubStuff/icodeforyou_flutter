// packages/duration_display/lib/src/live/duration_ticker.dart

import 'dart:async' show Timer;

import 'package:duration_display/src/live/duration_count.dart';
import 'package:duration_display/src/model/calendar_duration.dart';
import 'package:flutter/widgets.dart';

/// Builds a widget from the current duration of a [DurationTicker].
typedef DurationWidgetBuilder = Widget Function(
  BuildContext context,
  CalendarDuration value,
);

/// Keeps a duration up to date.
///
/// ```dart
/// DurationTicker(
///   value: const CalendarDuration(minutes: 5),
///   countDown: true,
///   builder: (context, value) => DurationBoard(value: value),
/// )
/// ```
///
/// Use [DurationTicker.between] for the time between two dates.
///
/// A countdown does not stop at zero. From there on
/// [CalendarDuration.isNegative] is true.
///
/// The clocks may run at any speed, stand still or jump. They are read every
/// [checkEvery], and [builder] runs again only when the duration has changed by
/// at least a second.
///
/// It rests while [TickerMode] is off, such as on a page behind another one,
/// and catches up afterwards.
class DurationTicker extends StatefulWidget {
  /// Creates a ticker that starts at [value] when it first appears.
  ///
  /// It adds the time that passes on [clock], or takes it off if [countDown]
  /// is true. It starts over when it gets another [value] or [countDown], and
  /// also when it is removed and shown again.
  ///
  /// Full units carry over, so 90 minutes show as 1 hour and 30 minutes. The
  /// lengths of months are counted from the first day of the current month.
  new({
    required CalendarDuration value,
    required this.builder,
    bool countDown = false,
    ValueGetter<DateTime> clock = DateTime.now,
    this.checkEvery = _defaultCheckEvery,
    super.key,
  }) : assert(checkEvery > Duration.zero, 'checkEvery must be above zero'),
       _source = _Count(value: value, countDown: countDown, clock: clock);

  /// Creates a ticker for the time from [start] to [end].
  ///
  /// Both are read again each time. Both must be UTC, or both local. To count
  /// down, use the current time as [start].
  new between({
    required ValueGetter<DateTime> start,
    required ValueGetter<DateTime> end,
    required this.builder,
    this.checkEvery = _defaultCheckEvery,
    super.key,
  }) : assert(checkEvery > Duration.zero, 'checkEvery must be above zero'),
       _source = _Dates(start: start, end: end);

  static const Duration _defaultCheckEvery = Duration(milliseconds: 100);

  /// Builds the widget that shows the duration.
  final DurationWidgetBuilder builder;

  /// How often the clocks are read, so also how late a change can show.
  final Duration checkEvery;

  final _Source _source;

  @override
  State<DurationTicker> createState() => _DurationTickerState();
}

/// Where a [DurationTicker] gets its duration from.
sealed class _Source {
  const new();

  /// Starts reading. The result gives the duration at the moment of each call.
  ///
  /// It goes on with [previous] if that shows the same thing.
  _Reader open([_Reader? previous]);
}

final class _Dates extends _Source {
  const new({required this.start, required this.end});

  final ValueGetter<DateTime> start;
  final ValueGetter<DateTime> end;

  @override
  _Reader open([_Reader? previous]) =>
      _Reader(() => CalendarDuration.between(start(), end()));
}

final class _Count extends _Source {
  const new({
    required this.value,
    required this.countDown,
    required this.clock,
  });

  final CalendarDuration value;
  final bool countDown;
  final ValueGetter<DateTime> clock;

  @override
  _Reader open([_Reader? previous]) {
    final running = previous?.count;
    final count =
        running != null &&
            running.value == value &&
            running.countDown == countDown
        ? running
        : DurationCount(value: value, countDown: countDown, startedAt: clock());
    return _Reader(() => count.at(clock()), count: count);
  }
}

final class _Reader {
  const new(this.read, {this.count});

  final ValueGetter<CalendarDuration> read;

  /// The count that is running, if there is one.
  final DurationCount? count;
}

class _DurationTickerState extends State<DurationTicker> {
  late _Reader _reader = widget._source.open();
  late CalendarDuration _value;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _value = _reader.read();
    _restartTimer();
  }

  @override
  void didUpdateWidget(DurationTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reader = widget._source.open(_reader);
    _value = _reader.read();
    if (widget.checkEvery != oldWidget.checkEvery) _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = TickerMode.valuesOf(context).enabled
        ? Timer.periodic(widget.checkEvery, (_) => _refresh())
        : null;
  }

  void _refresh() {
    final value = _reader.read();
    if (value != _value) setState(() => _value = value);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
