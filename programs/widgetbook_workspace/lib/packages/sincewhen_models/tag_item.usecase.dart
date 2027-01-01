// programs/widgetbook_workspace/lib/packages/sincewhen_models/tag_item.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show TagItem;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_models/model_stage.dart'
    show ModelStage;

const TagItem _original = TagItem(
  id: 1,
  recordTimestamp: 100,
  glossaryTimestamp: 200,
);

/// [TagItem.copyWith] with knobs for the record and the glossary entry that
/// the tag links.
@widgetbook.UseCase(name: 'Interactive', type: TagItem)
Widget buildTagItemInteractive(BuildContext context) {
  final copy = _original.copyWith(
    recordTimestamp: context.knobs.int.input(
      label: 'Record timestamp',
      initialValue: _original.recordTimestamp,
    ),
    glossaryTimestamp: context.knobs.int.input(
      label: 'Glossary timestamp',
      initialValue: _original.glossaryTimestamp,
    ),
  );

  return ModelStage(original: _original, copy: copy);
}
