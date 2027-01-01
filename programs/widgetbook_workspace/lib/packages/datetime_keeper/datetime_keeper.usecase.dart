// programs/widgetbook_workspace/lib/packages/datetime_keeper/datetime_keeper.usecase.dart

import 'package:datetime_keeper/datetime_keeper.dart' show DateTimeKeeper;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The time at which every clock starts.
final DateTime _reference = DateTime(2027, 1, 1, 12);

/// A clock with a knob for its rate and buttons to pause and move it.
@widgetbook.UseCase(name: 'Interactive', type: DateTimeKeeper)
Widget buildDateTimeKeeperInteractive(BuildContext context) {
  final rate = context.knobs.double.slider(
    label: 'Rate',
    initialValue: 1,
    min: -10,
    max: 10,
    divisions: 40,
  );

  return _Stage(children: [_ControlledClock(rate: rate)]);
}

/// The same starting time at six rates, side by side.
@widgetbook.UseCase(name: 'Rate Gallery', type: DateTimeKeeper)
Widget buildDateTimeKeeperRateGallery(BuildContext context) {
  const rates = <double>[1, 2, 60, 0.5, 0, -1];

  return _Stage(children: [for (final rate in rates) _RatedClock(rate: rate)]);
}

/// [DateTimeKeeper.add] and [DateTimeKeeper.subtract], which both scale the
/// duration by the rate.
@widgetbook.UseCase(name: 'Add and Subtract', type: DateTimeKeeper)
Widget buildDateTimeKeeperAddAndSubtract(BuildContext context) {
  final rate = context.knobs.double.slider(
    label: 'Rate',
    initialValue: 2,
    min: -4,
    max: 4,
    divisions: 16,
  );
  final duration = context.knobs.duration(
    label: 'Duration',
    initialValue: const Duration(hours: 1),
  );
  // A time source that stands still keeps the results easy to compare.
  final keeper = DateTimeKeeper(
    reference: _reference,
    rate: rate,
    timeSource: () => _reference,
  );

  return _Stage(
    children: [
      _ResultRow(label: 'now()', value: _format(keeper.now())),
      _ResultRow(label: 'add()', value: _format(keeper.add(duration))),
      _ResultRow(
        label: 'subtract()',
        value: _format(keeper.subtract(duration)),
      ),
      _ResultRow(
        label: 'now().add(), not scaled',
        value: _format(keeper.now().add(duration)),
      ),
    ],
  );
}

/// [time] to a tenth of a second.
String _format(DateTime time) => '$time'.substring(0, 21);

/// Owns a [DateTimeKeeper] and the buttons that act on it.
class _ControlledClock extends StatefulWidget {
  const new({required this.rate});

  final double rate;

  @override
  State<_ControlledClock> createState() => _ControlledClockState();
}

class _ControlledClockState extends State<_ControlledClock> {
  late final DateTimeKeeper _keeper = DateTimeKeeper(
    reference: _reference,
    rate: widget.rate,
  );

  @override
  void didUpdateWidget(_ControlledClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rate != widget.rate) _keeper.rate = widget.rate;
  }

  void _togglePause() =>
      setState(_keeper.isPaused ? _keeper.resume : _keeper.pause);

  void _jumpToReference() => setState(() => _keeper.jumpTo(_reference));

  void _jumpToDeviceTime() => setState(() => _keeper.jumpTo(DateTime.now()));

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      _Reading(
        keeper: _keeper,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      _ResultRow(label: 'rate', value: '${_keeper.rate}'),
      _ResultRow(label: 'isPaused', value: '${_keeper.isPaused}'),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: _togglePause,
            child: Text(_keeper.isPaused ? 'Resume' : 'Pause'),
          ),
          OutlinedButton(
            onPressed: _jumpToReference,
            child: const Text('Back to start'),
          ),
          OutlinedButton(
            onPressed: _jumpToDeviceTime,
            child: const Text('Device time'),
          ),
        ],
      ),
    ],
  );
}

/// A clock that runs at [rate], beside its rate.
class _RatedClock extends StatefulWidget {
  const new({required this.rate});

  final double rate;

  @override
  State<_RatedClock> createState() => _RatedClockState();
}

class _RatedClockState extends State<_RatedClock> {
  late final DateTimeKeeper _keeper = DateTimeKeeper(
    reference: _reference,
    rate: widget.rate,
  );

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    children: [
      SizedBox(width: 72, child: Text('× ${widget.rate}')),
      Expanded(child: _Reading(keeper: _keeper)),
    ],
  );
}

/// The time of [keeper], read again on every frame.
class _Reading extends StatefulWidget {
  const new({required this.keeper, this.style});

  final DateTimeKeeper keeper;
  final TextStyle? style;

  @override
  State<_Reading> createState() => _ReadingState();
}

class _ReadingState extends State<_Reading>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) => setState(() {}))..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text(_format(widget.keeper.now()), style: widget.style);
}

/// A [label] and its current [value] on one row.
class _ResultRow extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      Expanded(child: Text(value, textAlign: TextAlign.end)),
    ],
  );
}

/// Scrolling backdrop that supplies the [Material] ancestor and a bounded
/// width.
class _Stage extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}
