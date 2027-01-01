// programs/widgetbook_workspace/lib/packages/border_caption/border_position.usecase.dart

import 'package:border_caption/border_caption.dart'
    show BorderCaption, BorderPosition;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/border_caption/class_stage.dart'
    show ClassStage;

/// A caption on each [BorderPosition].
@widgetbook.UseCase(name: 'Gallery', type: BorderPosition)
Widget buildBorderPositionGallery(BuildContext context) => ClassStage(
  children: [
    for (final position in BorderPosition.values)
      BorderCaption.outlined(
        label: position.name,
        borderPosition: position,
        borderColor: Theme.of(context).colorScheme.outline,
        child: SizedBox(
          width: double.infinity,
          child: Text('BorderPosition.${position.name}'),
        ),
      ),
  ],
);
