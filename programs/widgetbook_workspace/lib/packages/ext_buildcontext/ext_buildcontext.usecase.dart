// programs/widgetbook_workspace/lib/packages/ext_buildcontext/ext_buildcontext.usecase.dart

import 'package:ext_buildcontext/ext_buildcontext.dart' show ExtBuildContext;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

/// Anchor component for the `ext_buildcontext` Widgetbook use cases.
///
/// Dart extensions are not [Type]s, so Widgetbook cannot group use cases
/// under [ExtBuildContext] directly. This widget exists purely to give the
/// `orientation`, `isKeyboardOpen` / `hideKeyboard`, and `widgetBounds` /
/// `widgetGlobalOffset` use cases a home in the navigation tree; it renders
/// whatever [child] it is given inside a consistent, padded frame.
class ExtBuildContextShowcase extends StatelessWidget {
  /// Creates a showcase frame around [child].
  const ExtBuildContextShowcase({required this.child, super.key});

  /// The use-case content to display.
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
    ),
  );
}

/// Demonstrates [ExtBuildContext.orientation] for the real window and for
/// a simulated one whose width and height come from knobs.
///
/// The simulated window is a [MediaQuery] override, which is all
/// `orientation` reads.
@UseCase(name: 'orientation', type: ExtBuildContextShowcase)
Widget orientationUseCase(BuildContext context) {
  final width = context.knobs.double.slider(
    label: 'Simulated width',
    initialValue: 400,
    min: 100,
    max: 1200,
    divisions: 110,
  );
  final height = context.knobs.double.slider(
    label: 'Simulated height',
    initialValue: 800,
    min: 100,
    max: 1200,
    divisions: 110,
  );

  final actualSize = MediaQuery.sizeOf(context);
  final textTheme = Theme.of(context).textTheme;

  return ExtBuildContextShowcase(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultTile(
          label: 'orientation in the real window (${_size(actualSize)})',
          value: context.orientation.name,
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        MediaQuery(
          data: MediaQuery.of(context).copyWith(size: Size(width, height)),
          child: Builder(
            builder: (simulated) => _ResultTile(
              label:
                  'orientation in a simulated window '
                  '(${_size(Size(width, height))})',
              value: simulated.orientation.name,
              textTheme: textTheme,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Demonstrates [ExtBuildContext.isKeyboardOpen] and
/// [ExtBuildContext.hideKeyboard] with a text field to focus and a button
/// that dismisses it.
///
/// `isKeyboardOpen` is read above the showcase's [Scaffold], because a
/// scaffold removes the bottom view inset from its body. The inset knob
/// stands in for a keyboard where the platform has none on screen.
@UseCase(name: 'isKeyboardOpen / hideKeyboard', type: ExtBuildContextShowcase)
Widget keyboardUseCase(BuildContext context) {
  final simulatedInset = context.knobs.double.slider(
    label: 'Simulated keyboard inset',
    initialValue: 0,
    max: 400,
    divisions: 40,
  );

  final data = MediaQuery.of(context);

  return MediaQuery(
    data: data.copyWith(
      viewInsets: data.viewInsets.copyWith(
        bottom: data.viewInsets.bottom + simulatedInset,
      ),
    ),
    child: Builder(
      builder: (aboveScaffold) => ExtBuildContextShowcase(
        child: _KeyboardDemo(isKeyboardOpen: aboveScaffold.isKeyboardOpen),
      ),
    ),
  );
}

/// Demonstrates [ExtBuildContext.widgetBounds] and
/// [ExtBuildContext.widgetGlobalOffset] on a box whose size and position
/// come from knobs.
@UseCase(
  name: 'widgetBounds / widgetGlobalOffset',
  type: ExtBuildContextShowcase,
)
Widget geometryUseCase(BuildContext context) {
  final width = context.knobs.double.slider(
    label: 'Box width',
    initialValue: 160,
    min: 40,
    max: 320,
    divisions: 28,
  );
  final height = context.knobs.double.slider(
    label: 'Box height',
    initialValue: 80,
    min: 40,
    max: 240,
    divisions: 20,
  );
  final left = context.knobs.double.slider(
    label: 'Left inset',
    initialValue: 0,
    max: 160,
    divisions: 16,
  );
  final top = context.knobs.double.slider(
    label: 'Top inset',
    initialValue: 0,
    max: 160,
    divisions: 16,
  );

  return ExtBuildContextShowcase(
    child: _GeometryDemo(
      boxSize: Size(width, height),
      inset: Offset(left, top),
    ),
  );
}

/// Formats [size] as `width × height` without fractional parts.
String _size(Size size) =>
    '${size.width.toStringAsFixed(0)} × ${size.height.toStringAsFixed(0)}';

/// A text field to focus, its focus state, the [isKeyboardOpen] value
/// read by the use case, and a button that calls `hideKeyboard()`.
class _KeyboardDemo extends StatefulWidget {
  const _KeyboardDemo({required this.isKeyboardOpen});

  final bool isKeyboardOpen;

  @override
  State<_KeyboardDemo> createState() => _KeyboardDemoState();
}

class _KeyboardDemoState extends State<_KeyboardDemo> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          focusNode: _focusNode,
          decoration: const InputDecoration(
            labelText: 'Tap to focus',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'Text field has focus',
          value: '${_focusNode.hasFocus}',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'isKeyboardOpen',
          value: '${widget.isKeyboardOpen}',
          textTheme: textTheme,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: context.hideKeyboard,
          child: const Text('hideKeyboard()'),
        ),
      ],
    );
  }
}

/// Lays out a box of [boxSize], pushed right and down by [inset], and
/// shows what `widgetBounds()` and `widgetGlobalOffset()` return for it.
///
/// Both read the render box, which has no geometry until layout has run,
/// so the box is measured after each frame and the readout updated when
/// the result changes.
class _GeometryDemo extends StatefulWidget {
  const _GeometryDemo({required this.boxSize, required this.inset});

  final Size boxSize;
  final Offset inset;

  @override
  State<_GeometryDemo> createState() => _GeometryDemoState();
}

class _GeometryDemoState extends State<_GeometryDemo> {
  final GlobalKey _boxKey = GlobalKey();

  Rect? _bounds;
  Offset? _globalOffset;

  void _measure() {
    if (!mounted) return;

    final boxContext = _boxKey.currentContext;
    final bounds = boxContext?.widgetBounds();
    final globalOffset = boxContext?.widgetGlobalOffset();
    if (bounds == _bounds && globalOffset == _globalOffset) return;

    setState(() {
      _bounds = bounds;
      _globalOffset = globalOffset;
    });
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());

    final theme = Theme.of(context);
    final bounds = _bounds;
    final globalOffset = _globalOffset;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.only(
              left: widget.inset.dx,
              top: widget.inset.dy,
            ),
            child: SizedBox.fromSize(
              key: _boxKey,
              size: widget.boxSize,
              child: ColoredBox(color: theme.colorScheme.primaryContainer),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'widgetBounds()',
          value: bounds == null
              ? 'null'
              : 'left ${bounds.left.toStringAsFixed(1)}, '
                    'top ${bounds.top.toStringAsFixed(1)}, '
                    'width ${bounds.width.toStringAsFixed(1)}, '
                    'height ${bounds.height.toStringAsFixed(1)}',
          textTheme: theme.textTheme,
        ),
        const SizedBox(height: 24),
        _ResultTile(
          label: 'widgetGlobalOffset()',
          value: globalOffset == null
              ? 'null'
              : 'dx ${globalOffset.dx.toStringAsFixed(1)}, '
                    'dy ${globalOffset.dy.toStringAsFixed(1)}',
          textTheme: theme.textTheme,
        ),
      ],
    );
  }
}

/// A labelled expression/result pair used by the use cases above.
class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.label,
    required this.value,
    required this.textTheme,
  });

  final String label;
  final String value;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: textTheme.bodySmall),
      const SizedBox(height: 4),
      SelectableText(value, style: textTheme.headlineSmall),
    ],
  );
}
