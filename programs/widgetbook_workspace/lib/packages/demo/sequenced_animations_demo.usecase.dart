// programs/widgetbook_workspace/lib/packages/demo/sequenced_animations_demo.usecase.dart

import 'package:demo/demo.dart' show SequencedAnimationsDemo;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [SequencedAnimationsDemo] with its own playback buttons.
@widgetbook.UseCase(name: 'Default', type: SequencedAnimationsDemo)
Widget buildSequencedAnimationsDemoDefault(BuildContext context) =>
    const Material(child: SequencedAnimationsDemo());
