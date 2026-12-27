// programs/widgetbook_workspace/lib/packages/place_holder_widget/place_holder_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:place_holder_widget/place_holder_widget.dart'
    show PlaceholderWidget;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Knobs for the header, the body and the space that is available.
@widgetbook.UseCase(name: 'Interactive', type: PlaceholderWidget)
Widget buildPlaceholderWidgetInteractive(BuildContext context) {
  final header = context.knobs.string(
    label: 'Header',
    initialValue: 'Reports',
    description: 'Leave empty for no header.',
  );
  final hasBody = context.knobs.boolean(label: 'Custom body');
  final width = _extentKnob(context, label: 'Width');
  final height = _extentKnob(context, label: 'Height');

  return _Stage(
    children: [
      _Box(
        size: Size(width, height),
        child: PlaceholderWidget(
          header: header.isEmpty ? null : Text(header),
          body: hasBody ? const _CustomBody() : null,
        ),
      ),
    ],
  );
}

/// No parameters: the bundled image alone.
@widgetbook.UseCase(name: 'Default', type: PlaceholderWidget)
Widget buildPlaceholderWidgetDefault(BuildContext context) {
  return const Scaffold(body: PlaceholderWidget());
}

/// A header above the bundled image.
@widgetbook.UseCase(name: 'Header', type: PlaceholderWidget)
Widget buildPlaceholderWidgetHeader(BuildContext context) {
  return const Scaffold(body: PlaceholderWidget(header: Text('Reports')));
}

/// A body in place of the bundled image.
@widgetbook.UseCase(name: 'Custom body', type: PlaceholderWidget)
Widget buildPlaceholderWidgetCustomBody(BuildContext context) {
  return const Scaffold(
    body: PlaceholderWidget(header: Text('Reports'), body: _CustomBody()),
  );
}

/// The image shrinks to fit, with and without a header.
@widgetbook.UseCase(name: 'Small spaces', type: PlaceholderWidget)
Widget buildPlaceholderWidgetSmallSpaces(BuildContext context) {
  return _Stage(
    children: [
      for (final extent in const [200.0, 140.0, 80.0]) ...[
        _Box(size: Size.square(extent), child: const PlaceholderWidget()),
        _Box(
          size: Size.square(extent),
          child: const PlaceholderWidget(header: Text('Reports')),
        ),
      ],
    ],
  );
}

double _extentKnob(BuildContext context, {required String label}) {
  return context.knobs.double.slider(
    label: label,
    initialValue: 320,
    min: 80,
    max: 480,
    divisions: 40,
    precision: 0,
  );
}

/// Backdrop that supplies the `Material` ancestor and lays out [children].
class _Stage extends StatelessWidget {
  const _Stage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// An outlined box of [size], standing in for a slot in a layout.
class _Box extends StatelessWidget {
  const _Box({required this.size, required this.child});

  final Size size;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: child,
    );
  }
}

class _CustomBody extends StatelessWidget {
  const _CustomBody();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.scaleDown,
      child: Icon(Icons.bar_chart, size: 128),
    );
  }
}
