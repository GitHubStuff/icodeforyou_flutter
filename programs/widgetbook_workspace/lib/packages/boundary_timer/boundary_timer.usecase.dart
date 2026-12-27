// programs/widgetbook_workspace/lib/packages/boundary_timer/boundary_timer.usecase.dart
import 'dart:async';
import 'dart:math' as math;

import 'package:boundary_timer/boundary_timer.dart' show BoundaryTimer;
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

/// Units short enough to watch, each with the time between its boundaries.
const Map<DateTimeUnit, Duration> _windows = {
  DateTimeUnit.second: Duration(seconds: 1),
  DateTimeUnit.minute: Duration(minutes: 1),
};

/// Work long enough to overrun two one-second boundaries.
const Duration _overrunWork = Duration(milliseconds: 2500);

/// The tick on which the self-stopping and error use cases end their run.
const int _finalTick = 3;

/// Work done on each boundary. Receives the tick's one-based position in the
/// current run, and returns `false` to stop the timer.
typedef _TickWork = FutureOr<bool> Function(int tick);

/// Ticks on every boundary of the selected unit until stopped.
@UseCase(name: 'Interactive', type: BoundaryTimer)
Widget buildBoundaryTimerInteractive(BuildContext context) {
  final unit = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'unit',
    options: _windows.keys.toList(),
    initialOption: DateTimeUnit.second,
    labelBuilder: (unit) => unit.name,
  );

  return _BoundaryTimerShowcase(
    // A timer's unit is fixed, so a new unit needs a new showcase.
    key: ValueKey(unit),
    description: 'Ticks on every boundary until you press Stop.',
    unit: unit,
    work: _keepTicking,
  );
}

/// Overruns its window, so boundaries are skipped rather than queued.
@UseCase(name: 'Overrun', type: BoundaryTimer)
Widget buildBoundaryTimerOverrun(BuildContext context) {
  return _BoundaryTimerShowcase(
    description:
        'Each tick works for ${_overrunWork.inMilliseconds} ms. Boundaries '
        'that pass meanwhile are skipped, not queued.',
    unit: DateTimeUnit.second,
    work: _overrunWindow,
  );
}

/// Stops from inside the callback by returning `false`.
@UseCase(name: 'Self-stopping', type: BoundaryTimer)
Widget buildBoundaryTimerSelfStopping(BuildContext context) {
  return const _BoundaryTimerShowcase(
    description: 'onTick returns false on tick $_finalTick.',
    unit: DateTimeUnit.second,
    work: _stopOnFinalTick,
  );
}

/// Stops because the callback throws, and reports the error.
@UseCase(name: 'Error', type: BoundaryTimer)
Widget buildBoundaryTimerError(BuildContext context) {
  return const _BoundaryTimerShowcase(
    description: 'onTick throws on tick $_finalTick; onError receives it.',
    unit: DateTimeUnit.second,
    work: _throwOnFinalTick,
  );
}

bool _keepTicking(int tick) => true;

Future<bool> _overrunWindow(int tick) async {
  await Future<void>.delayed(_overrunWork);
  return true;
}

bool _stopOnFinalTick(int tick) => tick < _finalTick;

bool _throwOnFinalTick(int tick) {
  if (tick < _finalTick) return true;
  throw StateError('Tick $tick failed');
}

/// Owns a [BoundaryTimer] and displays what each of its ticks did.
class _BoundaryTimerShowcase extends StatefulWidget {
  const _BoundaryTimerShowcase({
    required this.description,
    required this.unit,
    required this.work,
    super.key,
  });

  /// What the use case demonstrates.
  final String description;

  /// The boundary to tick on. Must be a key of [_windows].
  final DateTimeUnit unit;

  /// The work done on each tick.
  final _TickWork work;

  @override
  State<_BoundaryTimerShowcase> createState() => _BoundaryTimerShowcaseState();
}

class _BoundaryTimerShowcaseState extends State<_BoundaryTimerShowcase> {
  late final BoundaryTimer _timer;

  int _ticks = 0;
  int _skipped = 0;
  DateTime? _lastTick;
  Object? _error;

  Duration get _window => _windows[widget.unit]!;

  @override
  void initState() {
    super.initState();
    _timer = BoundaryTimer(
      unit: widget.unit,
      onTick: _onTick,
      onError: _onError,
    );
  }

  @override
  void dispose() {
    _timer.stop();
    super.dispose();
  }

  void _start() {
    setState(() {
      _clearResults();
      _timer.start();
    });
  }

  void _stop() => setState(_timer.stop);

  void _clearResults() {
    _ticks = 0;
    _skipped = 0;
    _lastTick = null;
    _error = null;
  }

  Future<bool> _onTick() async {
    _recordTick(DateTime.now());
    final shouldContinue = await widget.work(_ticks);
    // The timer goes inactive only after this callback has returned, so the
    // rebuild that shows it has to wait for a later event.
    if (!shouldContinue) Timer.run(_refresh);
    return shouldContinue;
  }

  void _onError(Object error, StackTrace stackTrace) {
    _error = error;
    _refresh();
  }

  void _recordTick(DateTime tick) {
    setState(() {
      _skipped += _boundariesSkippedBefore(tick);
      _lastTick = tick;
      _ticks++;
    });
  }

  /// Rebuilds, unless the widget was removed while a tick was in flight.
  void _refresh() {
    if (mounted) setState(() {});
  }

  int _boundariesSkippedBefore(DateTime tick) {
    final previous = _lastTick;
    if (previous == null) return 0;
    final elapsed = tick.difference(previous).inMicroseconds;
    return math.max(0, (elapsed / _window.inMicroseconds).round() - 1);
  }

  /// How far [tick] landed from its nearest boundary; negative when early.
  String _offsetLabel(DateTime tick) {
    final window = _window.inMicroseconds;
    final past = tick.microsecondsSinceEpoch % window;
    final offset = past > window ~/ 2 ? past - window : past;
    final milliseconds = offset / Duration.microsecondsPerMillisecond;
    return '${milliseconds.toStringAsFixed(1)} ms';
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _timer.isActive;
    final lastTick = _lastTick;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.description, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                _ResultTile(label: 'isActive', value: '$isActive'),
                _ResultTile(label: 'Ticks', value: '$_ticks'),
                _ResultTile(label: 'Boundaries skipped', value: '$_skipped'),
                _ResultTile(
                  label: 'Offset from boundary',
                  value: lastTick == null ? '–' : _offsetLabel(lastTick),
                ),
                _ResultTile(label: 'Error', value: '${_error ?? '–'}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: isActive ? _stop : _start,
                  child: Text(isActive ? 'Stop' : 'Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A label and its current value on one row.
class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label),
          const SizedBox(width: 16),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
