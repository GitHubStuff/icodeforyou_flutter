// programs/widgetbook_workspace/lib/packages/slide_indexed_stack/slide_indexed_stack.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:slide_indexed_stack/slide_indexed_stack.dart'
    show SlideIndexedStack;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The curves offered by the knob.
const Map<String, Curve> _curves = {
  'easeInOutCubic': Curves.easeInOutCubic,
  'linear': Curves.linear,
  'easeOutBack': Curves.easeOutBack,
  'bounceOut': Curves.bounceOut,
};

/// Three pages with a counter each, and knobs for the slide.
///
/// A counter keeps its value while another page is shown, because every page
/// stays mounted.
@widgetbook.UseCase(name: 'Interactive', type: SlideIndexedStack)
Widget buildSlideIndexedStackInteractive(BuildContext context) {
  final milliseconds = context.knobs.int.slider(
    label: 'Duration (ms)',
    initialValue: 750,
    min: 100,
    max: 3000,
  );
  final curve = context.knobs.object.dropdown<String>(
    label: 'Curve',
    options: _curves.keys.toList(),
    initialOption: _curves.keys.first,
  );

  return _PagedDemo(
    duration: Duration(milliseconds: milliseconds),
    curve: _curves[curve]!,
  );
}

/// Owns the index of a [SlideIndexedStack] and the buttons that change it.
class _PagedDemo extends StatefulWidget {
  const new({required this.duration, required this.curve});

  final Duration duration;
  final Curve curve;

  @override
  State<_PagedDemo> createState() => _PagedDemoState();
}

class _PagedDemoState extends State<_PagedDemo> {
  static const List<({String name, Color color})> _pages = [
    (name: 'First', color: Colors.indigo),
    (name: 'Second', color: Colors.teal),
    (name: 'Third', color: Colors.deepOrange),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) => Material(
    child: Column(
      children: [
        Expanded(
          child: SlideIndexedStack(
            index: _index,
            duration: widget.duration,
            curve: widget.curve,
            children: [
              for (final (:name, :color) in _pages)
                _CounterPage(name: name, color: color),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final (index, page) in _pages.indexed)
                ButtonSegment(value: index, label: Text(page.name)),
            ],
            selected: {_index},
            onSelectionChanged: (selection) =>
                setState(() => _index = selection.single),
          ),
        ),
      ],
    ),
  );
}

/// A page whose counter shows whether its state was kept.
class _CounterPage extends StatefulWidget {
  const new({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  State<_CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<_CounterPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: widget.color,
    child: Center(
      child: FilledButton.tonal(
        onPressed: () => setState(() => _count++),
        child: Text('${widget.name}: $_count'),
      ),
    ),
  );
}
