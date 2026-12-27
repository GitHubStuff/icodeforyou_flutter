// programs/widgetbook_workspace/lib/packages/haptic_intensity/haptic_intensity.usecase.dart

import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// A button and a switch that share the intensity chosen with a knob.
@UseCase(name: 'Interactive', type: HapticIntensityShowcase)
Widget interactiveUseCase(BuildContext context) {
  final intensity = context.knobs.object.dropdown<HapticIntensity>(
    label: 'Intensity',
    options: HapticIntensity.values,
    initialOption: HapticIntensity.medium,
    labelBuilder: (value) => value.name,
  );
  final isEnabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
  );

  return HapticIntensityShowcase(
    title: 'HapticIntensity',
    hint:
        'Run on a physical phone to feel the feedback. Turn the Enabled '
        'knob off to pass null callbacks.',
    child: _Controls(intensity: intensity, isEnabled: isEnabled),
  );
}

/// One button per value, each firing its feedback directly.
@UseCase(name: 'trigger', type: HapticIntensityShowcase)
Widget triggerUseCase(BuildContext context) {
  return HapticIntensityShowcase(
    title: 'trigger',
    hint:
        'Tap the values in turn to compare them. "none" is silent and '
        '"primary" fires as the current primaryTarget.',
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final intensity in HapticIntensity.values)
          OutlinedButton(
            onPressed: intensity.trigger,
            child: Text(intensity.name),
          ),
      ],
    ),
  );
}

/// Decorates a callback, and passes `null` straight through.
@UseCase(name: 'wrap', type: HapticIntensityShowcase)
Widget wrapUseCase(BuildContext context) {
  return const HapticIntensityShowcase(
    title: 'wrap',
    hint:
        'The first button fires a medium impact and then counts the tap. '
        'The second wraps a null callback, so it stays disabled.',
    child: _WrapDemo(),
  );
}

/// Decorates a callback that takes a value, and passes `null` through.
@UseCase(name: 'wrapValue', type: HapticIntensityShowcase)
Widget wrapValueUseCase(BuildContext context) {
  return const HapticIntensityShowcase(
    title: 'wrapValue',
    hint:
        'The first switch and the slider fire a selection click and then '
        'receive their value. The last switch wraps a null callback, so it '
        'stays disabled.',
    child: _WrapValueDemo(),
  );
}

/// Lists the concrete intensity behind every value.
@UseCase(name: 'resolve', type: HapticIntensityShowcase)
Widget resolveUseCase(BuildContext context) {
  return HapticIntensityShowcase(
    title: 'resolve',
    hint:
        'Every value resolves to itself except "primary", which resolves '
        'to the target chosen in the primaryTarget use case.',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final intensity in HapticIntensity.values)
          _ResultTile(label: intensity.name, value: intensity.resolve().name),
      ],
    ),
  );
}

/// Changes the app-wide target that `primary` follows, and resets it.
@UseCase(name: 'primaryTarget', type: HapticIntensityShowcase)
Widget primaryTargetUseCase(BuildContext context) {
  return const HapticIntensityShowcase(
    title: 'primaryTarget',
    hint:
        'Choose a target, then fire "primary". The setting is '
        'process-wide, so it stays in force in the other use cases until it '
        'is reset.',
    child: _PrimaryTargetDemo(),
  );
}

/// Anchor widget for the [HapticIntensity] use cases.
///
/// [HapticIntensity] is an enum, not a [Widget], so Widgetbook lists its use
/// cases under this showcase instead.
class HapticIntensityShowcase extends StatelessWidget {
  /// Creates a showcase that presents [child] below [title] and [hint].
  const HapticIntensityShowcase({
    required this.title,
    required this.hint,
    required this.child,
    super.key,
  });

  /// The name of the member on display.
  final String title;

  /// What to try, and what to expect.
  final String hint;

  /// The controls that demonstrate the member.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(title, style: textTheme.titleLarge),
                Text(hint, style: textTheme.bodyMedium),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatefulWidget {
  const _Controls({required this.intensity, required this.isEnabled});

  final HapticIntensity intensity;

  final bool isEnabled;

  @override
  State<_Controls> createState() => _ControlsState();
}

class _ControlsState extends State<_Controls> {
  int _taps = 0;
  bool _isOn = false;

  void _onTap() => setState(() => _taps++);

  void _onToggled(bool value) => setState(() => _isOn = value);

  @override
  Widget build(BuildContext context) {
    final intensity = widget.intensity;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _ResultTile(label: 'Fires as', value: intensity.resolve().name),
        _ResultTile(label: 'Taps', value: '$_taps'),
        FilledButton(
          onPressed: intensity.wrap(widget.isEnabled ? _onTap : null),
          child: const Text('Tap'),
        ),
        Switch(
          value: _isOn,
          onChanged: intensity.wrapValue(widget.isEnabled ? _onToggled : null),
        ),
      ],
    );
  }
}

class _WrapDemo extends StatefulWidget {
  const _WrapDemo();

  @override
  State<_WrapDemo> createState() => _WrapDemoState();
}

class _WrapDemoState extends State<_WrapDemo> {
  int _taps = 0;

  void _onTap() => setState(() => _taps++);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _ResultTile(label: 'Taps', value: '$_taps'),
        FilledButton(
          onPressed: HapticIntensity.medium.wrap(_onTap),
          child: const Text('Callback'),
        ),
        FilledButton(
          onPressed: HapticIntensity.medium.wrap(null),
          child: const Text('Null callback'),
        ),
      ],
    );
  }
}

class _WrapValueDemo extends StatefulWidget {
  const _WrapValueDemo();

  @override
  State<_WrapValueDemo> createState() => _WrapValueDemoState();
}

class _WrapValueDemoState extends State<_WrapValueDemo> {
  static const double _maxLevel = 5;

  bool _isOn = false;
  double _level = 0;

  void _onToggled(bool value) => setState(() => _isOn = value);

  void _onLevelChanged(double value) => setState(() => _level = value);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _ResultTile(label: 'Switch', value: '$_isOn'),
        Switch(
          value: _isOn,
          onChanged: HapticIntensity.selection.wrapValue(_onToggled),
        ),
        _ResultTile(label: 'Slider', value: _level.toStringAsFixed(0)),
        Slider(
          value: _level,
          max: _maxLevel,
          divisions: _maxLevel.toInt(),
          onChanged: HapticIntensity.selection.wrapValue(_onLevelChanged),
        ),
        const _ResultTile(label: 'Null callback', value: 'disabled'),
        Switch(
          value: false,
          onChanged: HapticIntensity.selection.wrapValue(null),
        ),
      ],
    );
  }
}

class _PrimaryTargetDemo extends StatefulWidget {
  const _PrimaryTargetDemo();

  @override
  State<_PrimaryTargetDemo> createState() => _PrimaryTargetDemoState();
}

class _PrimaryTargetDemoState extends State<_PrimaryTargetDemo> {
  static final List<HapticIntensity> _targets = [
    for (final intensity in HapticIntensity.values)
      if (intensity != HapticIntensity.primary) intensity,
  ];

  void _select(HapticIntensity target) =>
      setState(() => HapticIntensity.primaryTarget = target);

  void _reset() => setState(HapticIntensity.resetPrimaryTarget);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final target in _targets)
              ChoiceChip(
                label: Text(target.name),
                selected: target == HapticIntensity.primaryTarget,
                onSelected: (_) => _select(target),
              ),
          ],
        ),
        FilledButton(
          onPressed: HapticIntensity.primary.trigger,
          child: const Text('Fire primary'),
        ),
        OutlinedButton(
          onPressed: _reset,
          child: const Text('Reset'),
        ),
      ],
    );
  }
}

/// A label and its value on one row.
class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.label, required this.value});

  final String label;

  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Text(label, style: textTheme.labelLarge),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
