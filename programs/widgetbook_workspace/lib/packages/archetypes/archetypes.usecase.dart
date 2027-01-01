// programs/widgetbook_workspace/lib/packages/archetypes/archetypes.usecase.dart

import 'package:archetypes/archetypes.dart' show ArcheTypes;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Shows that [ArcheTypes] can be created.
///
/// The package is a template and its gateway class has no members yet, so
/// there is nothing more to demonstrate.
@widgetbook.UseCase(name: 'Default', type: ArcheTypes)
Widget buildArcheTypesDefault(BuildContext context) =>
    Material(child: Center(child: Text('${ArcheTypes()}')));
