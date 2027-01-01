// programs/widgetbook_workspace/lib/packages/uninherited_text/uninherited_text.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:uninherited_text/uninherited_text.dart' show UninheritedText;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [UninheritedText] with knobs for its text, colors and size.
@widgetbook.UseCase(name: 'Interactive', type: UninheritedText)
Widget buildUninheritedTextInteractive(BuildContext context) {
  final text = context.knobs.string(
    label: 'Text',
    initialValue: 'Startup failed',
  );
  final backgroundColor = context.knobs.color(
    label: 'Background color',
    initialValue: Colors.black,
  );
  final textColor = context.knobs.color(
    label: 'Text color',
    initialValue: Colors.redAccent,
  );
  final fontSize = context.knobs.double.slider(
    label: 'Font size',
    initialValue: 32,
    min: 12,
    max: 72,
  );

  return UninheritedText(
    text,
    backgroundColor: backgroundColor,
    style: TextStyle(
      color: textColor,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.none,
    ),
  );
}

/// [UninheritedText] with nothing but its text.
@widgetbook.UseCase(name: 'Default', type: UninheritedText)
Widget buildUninheritedTextDefault(BuildContext context) =>
    const UninheritedText('Startup failed');
