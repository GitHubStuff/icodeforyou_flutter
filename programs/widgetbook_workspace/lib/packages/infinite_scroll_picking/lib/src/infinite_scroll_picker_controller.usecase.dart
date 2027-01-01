// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking/lib/src/infinite_scroll_picker_controller.usecase.dart

import 'package:infinite_scroll_picking/infinite_scroll_picking.dart'
    show
        InfiniteScrollPicker,
        InfiniteScrollPickerConfig,
        InfiniteScrollPickerController;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking/class_stage.dart'
    show ClassStage, FactCard;

const int _itemCount = 20;
const int _startingIndex = 5;

/// [InfiniteScrollPickerController] with a button for every call it has.
@widgetbook.UseCase(name: 'Interactive', type: InfiniteScrollPickerController)
Widget buildInfiniteScrollPickerControllerInteractive(BuildContext context) =>
    _ControllerDemo(
      target: context.knobs.int.slider(
        label: 'Target index',
        initialValue: 15,
        max: _itemCount - 1,
      ),
    );

/// A picker moved by buttons, above the index it has selected.
class _ControllerDemo extends StatefulWidget {
  const new({required this.target});

  final int target;

  @override
  State<_ControllerDemo> createState() => _ControllerDemoState();
}

class _ControllerDemoState extends State<_ControllerDemo> {
  final InfiniteScrollPickerController _controller =
      InfiniteScrollPickerController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      InfiniteScrollPicker<int, String>(
        controller: _controller,
        config: InfiniteScrollPickerConfig(
          items: List.generate(_itemCount, (index) => index),
          pickerId: 'controlled',
          startingIndex: _startingIndex,
        ),
        label: const Text('Number'),
        itemBuilder: (item, _) => Text('$item'),
        onItemSelected: (_, _) {},
      ),
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => FactCard(
          title: 'InfiniteScrollPickerController',
          facts: {'currentIndex': _controller.currentIndex ?? _startingIndex},
        ),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: () => _controller.animateToIndex(widget.target),
            child: const Text('animateToIndex'),
          ),
          FilledButton.tonal(
            onPressed: () => _controller.jumpToIndex(widget.target),
            child: const Text('jumpToIndex'),
          ),
          OutlinedButton(
            onPressed: _controller.reset,
            child: const Text('reset'),
          ),
        ],
      ),
    ],
  );
}
