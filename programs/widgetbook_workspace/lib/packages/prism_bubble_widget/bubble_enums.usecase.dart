// programs/widgetbook_workspace/lib/packages/prism_bubble_widget/bubble_enums.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:prism_bubble_widget/prism_bubble_widget.dart'
    show
        AnimatedPrismBubble,
        BubbleAnimationEnum,
        BubbleFluidDynamicEnum,
        DynamicPrismBubble,
        ShaderLoadException;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/prism_bubble_widget/class_stage.dart'
    show ClassStage, FactCard;

const double _size = 140;

/// One bubble for each [BubbleAnimationEnum].
@widgetbook.UseCase(name: 'Gallery', type: BubbleAnimationEnum)
Widget buildBubbleAnimationEnumGallery(BuildContext context) => _BubbleWrap(
  children: [
    for (final mode in BubbleAnimationEnum.values)
      AnimatedPrismBubble(
        width: _size,
        height: _size,
        mode: mode,
        child: Center(child: Text(mode.name)),
      ),
  ],
);

/// One bubble for each [BubbleFluidDynamicEnum].
@widgetbook.UseCase(name: 'Gallery', type: BubbleFluidDynamicEnum)
Widget buildBubbleFluidDynamicEnumGallery(BuildContext context) => _BubbleWrap(
  children: [
    for (final preset in BubbleFluidDynamicEnum.values)
      DynamicPrismBubble(
        width: _size,
        height: _size,
        dynamicPreset: preset,
        child: Center(child: Text(preset.name)),
      ),
  ],
);

/// The exception for a shader that cannot be loaded.
@widgetbook.UseCase(name: 'Message', type: ShaderLoadException)
Widget buildShaderLoadExceptionMessage(BuildContext context) {
  final exception = ShaderLoadException(
    context.knobs.string(
      label: 'message',
      initialValue: 'prism_bubble.frag not found',
    ),
  );

  return ClassStage(
    children: [
      FactCard(
        title: 'ShaderLoadException',
        facts: {'message': exception.message, 'toString()': exception},
      ),
    ],
  );
}

class _BubbleWrap extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: children,
      ),
    ],
  );
}
