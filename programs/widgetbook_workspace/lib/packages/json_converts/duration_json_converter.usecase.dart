// programs/widgetbook_workspace/lib/packages/json_converts/duration_json_converter.usecase.dart

import 'dart:convert' show jsonEncode;

import 'package:json_converts/json_converts.dart' show DurationJsonConverter;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show DurationUnit, KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;
import 'package:widgetbook_workspace/packages/json_converts/converter_stage.dart'
    show ConverterStage, ResultTile;

const _converter = DurationJsonConverter();

/// Converts the duration chosen with a knob to JSON and back.
@UseCase(name: 'Interactive', type: DurationJsonConverterShowcase)
Widget interactiveUseCase(BuildContext context) {
  final duration = context.knobs.duration(
    label: 'Duration',
    initialValue: const Duration(minutes: 1, seconds: 30),
    units: DurationUnit.values.toSet(),
  );
  final json = _converter.toJson(duration);

  return DurationJsonConverterShowcase(
    title: 'DurationJsonConverter',
    hint: 'The duration comes back exactly as it went in.',
    children: [
      ResultTile(label: 'Duration', value: '$duration'),
      ResultTile(label: 'toJson', value: '$json'),
      ResultTile(label: 'JSON', value: jsonEncode({'timeout': json})),
      ResultTile(label: 'fromJson', value: '${_converter.fromJson(json)}'),
    ],
  );
}

/// Reads integers as microseconds.
@UseCase(name: 'fromJson', type: DurationJsonConverterShowcase)
Widget fromJsonUseCase(BuildContext context) {
  return DurationJsonConverterShowcase(
    title: 'fromJson',
    hint: 'The integer is a number of microseconds.',
    children: [
      for (final json in const [0, 1, 1000, 1000000, 60000000, -5000000])
        ResultTile(label: '$json', value: '${_converter.fromJson(json)}'),
    ],
  );
}

/// Writes durations as microseconds.
@UseCase(name: 'toJson', type: DurationJsonConverterShowcase)
Widget toJsonUseCase(BuildContext context) {
  const durations = <String, Duration>{
    'Zero': Duration.zero,
    '1 microsecond': Duration(microseconds: 1),
    '1 millisecond': Duration(milliseconds: 1),
    '1 second': Duration(seconds: 1),
    '1 day': Duration(days: 1),
    '-5 seconds': Duration(seconds: -5),
  };

  return DurationJsonConverterShowcase(
    title: 'toJson',
    hint: 'The result is a whole number of microseconds.',
    children: [
      for (final MapEntry(key: name, value: duration) in durations.entries)
        ResultTile(label: name, value: '${_converter.toJson(duration)}'),
    ],
  );
}

/// Anchor widget for the [DurationJsonConverter] use cases.
///
/// [DurationJsonConverter] is not a [Widget], so Widgetbook lists its use
/// cases under this showcase instead.
class DurationJsonConverterShowcase extends ConverterStage {
  /// Creates a showcase for [DurationJsonConverter].
  const DurationJsonConverterShowcase({
    required super.title,
    required super.hint,
    required super.children,
    super.key,
  });
}
