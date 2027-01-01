// programs/widgetbook_workspace/lib/packages/template_dart/template_dart.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:template_dart/template_dart.dart' show TemplateDart;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The value of [TemplateDart.isAwesome].
@widgetbook.UseCase(name: 'isAwesome', type: TemplateDart)
Widget buildTemplateDartIsAwesome(BuildContext context) => Material(
  child: Center(child: Text('isAwesome: ${TemplateDart().isAwesome}')),
);
