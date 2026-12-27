// programs/widgetbook_workspace/lib/packages/json_converts/nullable_color_converter.usecase.dart

import 'dart:convert' show jsonEncode;

import 'package:json_converts/json_converts.dart' show NullableColorConverter;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;
import 'package:widgetbook_workspace/packages/json_converts/converter_stage.dart'
    show ConverterStage, ResultTile;

const _converter = NullableColorConverter();

/// Converts the color chosen with a knob, or `null`, to JSON and back.
@UseCase(name: 'Interactive', type: NullableColorConverterShowcase)
Widget interactiveUseCase(BuildContext context) {
  final color = context.knobs.colorOrNull(
    label: 'Color',
    initialValue: const Color(0xFF3F51B5),
  );
  final json = _converter.toJson(color);
  final restored = _converter.fromJson(json);

  return NullableColorConverterShowcase(
    title: 'NullableColorConverter',
    hint: 'Turn the Color knob off to convert null.',
    children: [
      ResultTile(
        leading: _Swatch(color: color),
        label: 'Color',
        value: _hex(json),
      ),
      ResultTile(label: 'toJson', value: '$json'),
      ResultTile(label: 'JSON', value: jsonEncode({'accentColor': json})),
      ResultTile(
        leading: _Swatch(color: restored),
        label: 'fromJson',
        value: _hex(_converter.toJson(restored)),
      ),
    ],
  );
}

/// Reads ARGB integers as colors, and `null` as `null`.
@UseCase(name: 'fromJson', type: NullableColorConverterShowcase)
Widget fromJsonUseCase(BuildContext context) {
  const values = <int?>[
    0xFFB71C1C,
    0xFF1B5E20,
    0x800D47A1,
    0x00000000,
    null,
  ];

  return NullableColorConverterShowcase(
    title: 'fromJson',
    hint: 'The swatch is the resulting color. A crossed-out swatch is null.',
    children: [
      for (final json in values)
        ResultTile(
          leading: _Swatch(color: _converter.fromJson(json)),
          label: _hex(json),
          value: '$json',
        ),
    ],
  );
}

/// Writes colors as ARGB integers, and `null` as `null`.
@UseCase(name: 'toJson', type: NullableColorConverterShowcase)
Widget toJsonUseCase(BuildContext context) {
  const colors = <String, Color?>{
    'Opaque': Color(0xFFB71C1C),
    'Translucent': Color(0x80B71C1C),
    'Transparent': Color(0x00000000),
    'null': null,
  };

  return NullableColorConverterShowcase(
    title: 'toJson',
    hint: 'The alpha channel is kept, and null stays null.',
    children: [
      for (final MapEntry(key: name, value: color) in colors.entries)
        ResultTile(
          leading: _Swatch(color: color),
          label: name,
          value: _hex(_converter.toJson(color)),
        ),
    ],
  );
}

/// Shows which colors come back unchanged and which are rounded.
@UseCase(name: 'Precision', type: NullableColorConverterShowcase)
Widget precisionUseCase(BuildContext context) {
  const colors = <String, Color>{
    '8-bit channels': Color(0x80112233),
    'Alpha of 0.5': Color.from(alpha: 0.5, red: 1, green: 0, blue: 0),
    'Red of 0.3': Color.from(alpha: 1, red: 0.3, green: 0, blue: 0),
  };

  return NullableColorConverterShowcase(
    title: 'Precision',
    hint: 'JSON holds 8 bits per channel, so finer values are rounded.',
    children: [
      for (final MapEntry(key: name, value: color) in colors.entries)
        ResultTile(
          leading: _Swatch(color: color),
          label: name,
          value: _converter.fromJson(_converter.toJson(color)) == color
              ? 'Unchanged'
              : 'Rounded',
        ),
    ],
  );
}

String _hex(int? argb) => argb == null
    ? 'null'
    : '0x${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';

/// Anchor widget for the [NullableColorConverter] use cases.
///
/// [NullableColorConverter] is not a [Widget], so Widgetbook lists its use
/// cases under this showcase instead.
class NullableColorConverterShowcase extends ConverterStage {
  /// Creates a showcase for [NullableColorConverter].
  const NullableColorConverterShowcase({
    required super.title,
    required super.hint,
    required super.children,
    super.key,
  });
}

/// A square filled with [color], or crossed out when [color] is `null`.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  static const double _size = 32;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: outline),
      ),
      child: color == null ? Icon(Icons.close, color: outline) : null,
    );
  }
}
