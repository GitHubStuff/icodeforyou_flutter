// programs/widgetbook_workspace/lib/packages/ext_duration/duration_ext.usecase.dart
import 'package:ext_duration/ext_duration.dart' show DurationExt;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;

/// Slides one marker over [DurationExt.animate] and another over a duration
/// chosen by knob, so the two can be judged side by side.
@UseCase(name: 'animate', type: DurationExtShowcase)
Widget animateUseCase(BuildContext context) {
  final milliseconds = context.knobs.int.slider(
    label: 'Compare with (ms)',
    initialValue: 50,
    max: 1000,
  );
  final comparison = Duration(milliseconds: milliseconds);

  return DurationExtShowcase(
    children: [
      _ToggleHost(
        builder: (isMoved) => [
          _Captioned(
            caption: 'DurationExt.animate: ${_label(DurationExt.animate)}',
            child: _SlidingMarker(
              duration: DurationExt.animate,
              isMoved: isMoved,
            ),
          ),
          _Captioned(
            caption: 'Comparison: ${_label(comparison)}',
            child: _SlidingMarker(duration: comparison, isMoved: isMoved),
          ),
        ],
      ),
    ],
  );
}

/// Applies [DurationExt.animate] to a fade, a scale, a resize and a color
/// change.
@UseCase(name: 'animate transitions', type: DurationExtShowcase)
Widget animateTransitionsUseCase(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;

  return DurationExtShowcase(
    children: [
      _ToggleHost(
        builder: (isChanged) => [
          _Captioned(
            caption: 'Fade',
            child: AnimatedOpacity(
              duration: DurationExt.animate,
              opacity: isChanged ? 0.1 : 1,
              child: _Marker(color: colorScheme.primary),
            ),
          ),
          _Captioned(
            caption: 'Scale',
            child: AnimatedScale(
              duration: DurationExt.animate,
              scale: isChanged ? 0.4 : 1,
              child: _Marker(color: colorScheme.primary),
            ),
          ),
          _Captioned(
            caption: 'Resize',
            child: AnimatedContainer(
              duration: DurationExt.animate,
              width: isChanged ? _Marker.edge * 4 : _Marker.edge,
              height: _Marker.edge,
              color: colorScheme.primary,
            ),
          ),
          _Captioned(
            caption: 'Color',
            child: AnimatedContainer(
              duration: DurationExt.animate,
              width: _Marker.edge,
              height: _Marker.edge,
              color: isChanged ? colorScheme.error : colorScheme.primary,
            ),
          ),
        ],
      ),
    ],
  );
}

/// Anchor widget for the [DurationExt] use cases. An extension is not a
/// [Type], so it cannot be the `type` of a use case itself.
class DurationExtShowcase extends StatelessWidget {
  /// Creates a showcase that stacks [children] vertically.
  const DurationExtShowcase({required this.children, super.key});

  /// The samples to display.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Formats [duration] in milliseconds.
String _label(Duration duration) => '${duration.inMilliseconds} ms';

/// Rebuilds its samples between two states each time its button is pressed.
final class _ToggleHost extends StatefulWidget {
  const _ToggleHost({required this.builder});

  /// Builds the samples for the current state.
  final List<Widget> Function(bool isToggled) builder;

  @override
  State<_ToggleHost> createState() => _ToggleHostState();
}

final class _ToggleHostState extends State<_ToggleHost> {
  bool _isToggled = false;

  void _toggle() => setState(() => _isToggled = !_isToggled);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        ...widget.builder(_isToggled),
        FilledButton(onPressed: _toggle, child: const Text('Animate')),
      ],
    );
  }
}

/// Places [caption] above a start-aligned [child].
final class _Captioned extends StatelessWidget {
  const _Captioned({required this.caption, required this.child});

  final String caption;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(caption, style: Theme.of(context).textTheme.labelLarge),
        child,
      ],
    );
  }
}

/// A marker that crosses its track over [duration] when [isMoved] changes.
final class _SlidingMarker extends StatelessWidget {
  const _SlidingMarker({required this.duration, required this.isMoved});

  final Duration duration;

  final bool isMoved;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: SizedBox(
        width: double.infinity,
        height: _Marker.edge,
        child: AnimatedAlign(
          duration: duration,
          alignment: isMoved ? Alignment.centerRight : Alignment.centerLeft,
          child: _Marker(color: colorScheme.primary),
        ),
      ),
    );
  }
}

/// A solid square of the given [color].
final class _Marker extends StatelessWidget {
  const _Marker({required this.color});

  /// The length of each side, in logical pixels.
  static const double edge = 48;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: edge,
      child: ColoredBox(color: color),
    );
  }
}
