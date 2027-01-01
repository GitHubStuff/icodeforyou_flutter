// programs/widgetbook_workspace/lib/packages/datetime_popover_pickers/picker_size.usecase.dart

import 'package:datetime_popover_pickers/datetime_popover_pickers.dart'
    show FatPicker, PickerSize;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/datetime_popover_pickers/class_stage.dart'
    show ClassStage, FactCard;

/// A [FatPicker] in every [PickerSize], with the measures behind it.
///
/// The larger ones are scaled down where the screen is too narrow.
@widgetbook.UseCase(name: 'Gallery', type: PickerSize)
Widget buildPickerSizeGallery(BuildContext context) => ClassStage(
  children: [
    for (final size in PickerSize.values) ...[
      FactCard(
        title: size.name,
        facts: {
          'fontSize': size.fontSize,
          'itemExtent': size.itemExtent,
          'visibleRows': size.visibleRows,
          'columnPadding': size.columnPadding,
          'groupSpacing': size.groupSpacing,
          'height': size.height,
        },
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: FatPicker(
          size: size,
          showSeconds: false,
          initialDateTime: DateTime(2027),
          onDateTimeChanged: (_) {},
        ),
      ),
    ],
  ],
);
