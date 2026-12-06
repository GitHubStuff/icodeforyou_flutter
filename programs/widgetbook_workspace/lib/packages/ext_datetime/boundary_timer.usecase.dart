// programs/widgetbook_workspace/lib/packages/ext_datetime/boundary_timer.usecase.dart
import 'package:ext_datetime/ext_datetime.dart'
    show BoundaryTimer, DateTimeUnit, ExtDateTime;
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Units offered by the interactive knob. Finer units would tick faster
/// than a frame; coarser ones would not tick within a session.
const List<DateTimeUnit> _demoUnits = [
  DateTimeUnit.second,
  DateTimeUnit.minute,
  DateTimeUnit.hour,
];

/// How many tick times the demo keeps on screen, newest first.
const int _recentTickCount = 5;

/// Interactive use case: the boundary unit and an optional tick limit
/// exposed as knobs.
///
/// The timer starts with the use case. Each tick is stamped with the
/// wall-clock time it ran at, so the milliseconds show how close to the
/// boundary it landed. With the limit on, the tick callback returns
/// `false` on the last tick and the timer stops itself.
@widgetbook.UseCase(name: 'Interactive', type: BoundaryTimer)
Widget buildBoundaryTimerInteractive(BuildContext context) {
  final unit = context.knobs.object.dropdown<DateTimeUnit>(
    label: 'Unit',
    options: _demoUnits,
    initialOption: DateTimeUnit.second,
    labelBuilder: (unit) => unit.name,
  );

  final maxTicks = context.knobs.intOrNull.slider(
    label: 'Stop after ticks',
    initialValue: null,
    min: 1,
    max: 10,
  );

  return _Stage(
    // The demo builds its timer once, when its state is created; a new
    // key builds a new timer when either knob changes.
    child: _BoundaryTimerDemo(
      key: ValueKey<(DateTimeUnit, int?)>((unit, maxTicks)),
      unit: unit,
      maxTicks: maxTicks,
    ),
  );
}

/// Preset use case: the tick callback returns `false` on the fifth
/// second boundary, which stops the timer from inside.
@widgetbook.UseCase(name: 'Stops After Five', type: BoundaryTimer)
Widget buildBoundaryTimerStopsAfterFive(BuildContext context) {
  return const _Stage(
    child: _BoundaryTimerDemo(unit: DateTimeUnit.second, maxTicks: 5),
  );
}

/// Preset use case: the tick callback throws on the third second
/// boundary. The timer stops, the error reaches `onError`, and Start
/// runs it again.
@widgetbook.UseCase(name: 'Fails On Third Tick', type: BoundaryTimer)
Widget buildBoundaryTimerFailsOnThirdTick(BuildContext context) {
  return const _Stage(
    child: _BoundaryTimerDemo(unit: DateTimeUnit.second, failOnTick: 3),
  );
}

/// Owns a [BoundaryTimer] aligned to [unit] and shows its status, its
/// tick count and the times of its most recent ticks, with buttons to
/// stop and restart it.
///
/// The tick callback returns `false` once [maxTicks] ticks have run and
/// throws on tick number [failOnTick]; both are off when `null`.
class _BoundaryTimerDemo extends StatefulWidget {
  const _BoundaryTimerDemo({
    required this.unit,
    this.maxTicks,
    this.failOnTick,
    super.key,
  });

  final DateTimeUnit unit;
  final int? maxTicks;
  final int? failOnTick;

  @override
  State<_BoundaryTimerDemo> createState() => _BoundaryTimerDemoState();
}

class _BoundaryTimerDemoState extends State<_BoundaryTimerDemo> {
  late final BoundaryTimer _timer;

  int _tickCount = 0;
  List<DateTime> _recentTicks = const [];
  String? _error;

  /// Whether the tick callback has asked the timer to stop.
  bool get _limitReached {
    final maxTicks = widget.maxTicks;
    return maxTicks != null && _tickCount >= maxTicks;
  }

  /// The timer still reports itself active while the callback that
  /// returns `false` is running, so the limit is checked as well.
  bool get _isActive => _timer.isActive && !_limitReached;

  @override
  void initState() {
    super.initState();
    _timer = BoundaryTimer(
      unit: widget.unit,
      onTick: _onTick,
      onError: _onError,
    )..start();
  }

  @override
  void dispose() {
    _timer.stop();
    super.dispose();
  }

  bool _onTick() {
    final tick = _tickCount + 1;
    if (tick == widget.failOnTick) {
      throw StateError('Demo failure on tick $tick');
    }

    setState(() {
      _tickCount = tick;
      _recentTicks = [
        DateTime.now(),
        ..._recentTicks.take(_recentTickCount - 1),
      ];
    });

    return !_limitReached;
  }

  void _onError(Object error, StackTrace stackTrace) {
    setState(() => _error = '$error');
  }

  void _start() {
    setState(() {
      _tickCount = 0;
      _recentTicks = const [];
      _error = null;
      _timer.start();
    });
  }

  void _stop() => setState(_timer.stop);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text(
          'Every ${widget.unit.name} boundary  ·  '
          '${_isActive ? 'active' : 'stopped'}',
          style: theme.textTheme.labelLarge,
        ),
        Text('$_tickCount', style: theme.textTheme.displayMedium),
        Text(
          _recentTicks.isEmpty
              ? 'Waiting for the first boundary'
              : [
                  for (final tick in _recentTicks)
                    tick.timeStamp(showMilliseconds: true),
                ].join('\n'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (error != null)
          Text(
            error,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            FilledButton(
              onPressed: _isActive ? null : _start,
              child: const Text('Start'),
            ),
            OutlinedButton(
              onPressed: _isActive ? _stop : null,
              child: const Text('Stop'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Centred, padded, scrollable backdrop shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: child,
      ),
    );
  }
}
