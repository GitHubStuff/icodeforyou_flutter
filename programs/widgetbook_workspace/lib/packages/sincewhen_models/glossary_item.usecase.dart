// programs/widgetbook_workspace/lib/packages/sincewhen_models/glossary_item.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart'
    show GlossaryItem, GlossaryItemExt;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_models/model_stage.dart'
    show ModelStage;

const GlossaryItem _original = GlossaryItem(
  id: 1,
  createdTimestamp: 1798761600000000,
  tag: 'garden',
  colorArgb: 0xFF2E7D32,
  descr: 'Anything that grows outside',
);

/// [GlossaryItem.copyWith] with a knob for each thing a user can edit.
@widgetbook.UseCase(name: 'Interactive', type: GlossaryItem)
Widget buildGlossaryItemInteractive(BuildContext context) {
  final copy = _original.copyWith(
    tag: context.knobs.string(label: 'Tag', initialValue: _original.tag),
    descr: context.knobs.string(
      label: 'Description',
      initialValue: _original.descr,
    ),
    colorArgb: context.knobs
        .color(label: 'Color', initialValue: _original.color)
        .toARGB32(),
  );

  return ModelStage(
    original: _original,
    copy: copy,
    header: _GlossaryChip(item: copy),
  );
}

/// [item] as a tag, by way of [GlossaryItemExt].
class _GlossaryChip extends StatelessWidget {
  const new({required this.item});

  final GlossaryItem item;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      Chip(
        avatar: CircleAvatar(backgroundColor: item.color),
        label: Text(item.tag),
      ),
      Text('createTimeStamp: ${item.createTimeStamp}'),
    ],
  );
}
