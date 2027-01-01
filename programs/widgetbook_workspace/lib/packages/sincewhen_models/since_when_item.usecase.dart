// programs/widgetbook_workspace/lib/packages/sincewhen_models/since_when_item.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show SinceWhenItem;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_models/model_stage.dart'
    show ModelStage;

const SinceWhenItem _original = SinceWhenItem(
  id: 1,
  createdTimestamp: 1798761600000000,
  reviewedTimestamp: 1798761600000000,
  editedTimestamp: 1798761600000000,
  sequenceNumber: 0,
  content: 'Replaced the kitchen tap',
  tldr: 'New tap',
);

/// [SinceWhenItem.copyWith] with knobs for its text and its order.
///
/// Set the summary to null to clear it: the copy tells a cleared value from
/// one that was left alone.
@widgetbook.UseCase(name: 'Interactive', type: SinceWhenItem)
Widget buildSinceWhenItemInteractive(BuildContext context) {
  final copy = _original.copyWith(
    content: context.knobs.string(
      label: 'Content',
      initialValue: _original.content,
    ),
    tldr: context.knobs.stringOrNull(
      label: 'Summary (tldr)',
      initialValue: _original.tldr,
    ),
    sequenceNumber: context.knobs.int.slider(
      label: 'Sequence number',
      initialValue: _original.sequenceNumber,
      min: 0,
      max: 10,
    ),
  );

  return ModelStage(original: _original, copy: copy);
}
