// programs/widgetbook_workspace/lib/packages/analog_clock_widget/providers.usecase.dart

import 'package:analog_clock_widget/analog_clock_widget.dart'
    show AnalogClock, SystemTimeProvider, TimeProvider, flutterThemeProvider;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/analog_clock_widget/class_stage.dart'
    show ClassStage, FactCard;

const double _radius = 90;

/// The clock on the device's own time, which is also the default.
@widgetbook.UseCase(name: 'Default', type: SystemTimeProvider)
Widget buildSystemTimeProviderDefault(BuildContext context) => ClassStage(
  children: [
    AnalogClock(radius: _radius, timeProvider: const SystemTimeProvider()),
    const FactCard(
      title: 'SystemTimeProvider',
      facts: {'now': 'the time of the device'},
    ),
  ],
);

/// A custom [TimeProvider] that runs a number of hours ahead.
@widgetbook.UseCase(name: 'Custom', type: TimeProvider)
Widget buildTimeProviderCustom(BuildContext context) {
  final hours = context.knobs.int.slider(
    label: 'Hours ahead',
    initialValue: 3,
    min: -12,
    max: 12,
  );

  return ClassStage(
    children: [
      AnalogClock(radius: _radius, timeProvider: _ShiftedTime(hours)),
      Text('$hours hours ahead of the device'),
    ],
  );
}

/// Anchor widget for the `ThemeProvider` use case, because a function type
/// cannot be a use case's type.
class ThemeProviderShowcase extends StatelessWidget {
  /// Creates the showcase.
  const new({super.key});

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      const Text('flutterThemeProvider'),
      AnalogClock(radius: _radius, themeProvider: flutterThemeProvider),
      const Text('A ThemeProvider with colors of its own'),
      AnalogClock(
        radius: _radius,
        themeProvider: (_) => ColorScheme.fromSeed(seedColor: Colors.red),
      ),
    ],
  );
}

/// The default `ThemeProvider` and a custom one.
@widgetbook.UseCase(name: 'Comparison', type: ThemeProviderShowcase)
Widget buildThemeProviderComparison(BuildContext context) =>
    const ThemeProviderShowcase();

/// The time of the device, moved by a number of hours.
final class _ShiftedTime implements TimeProvider {
  const new(this.hours);

  final int hours;

  @override
  DateTime get now => DateTime.now().add(Duration(hours: hours));
}
