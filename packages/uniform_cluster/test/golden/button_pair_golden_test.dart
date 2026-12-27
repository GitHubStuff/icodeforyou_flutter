// packages/uniform_cluster/test/golden/button_pair_golden_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uniform_cluster/uniform_cluster.dart' show ButtonPair;

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// The viewport every golden is captured in, in logical pixels.
const Size _kViewport = Size(400, 300);

/// Space between the pair and the edge of the captured surface.
const EdgeInsets _kSurfacePadding = EdgeInsets.all(16);

/// One golden: a name plus the configuration that produces it.
final class _Case {
  const _Case({
    required this.name,
    required this.description,
    this.axis = Axis.horizontal,
    this.textDirection = TextDirection.ltr,
    this.enabled = true,
  });

  /// Suffix of the golden file name.
  final String name;

  /// What the golden demonstrates; completes the test description.
  final String description;

  /// The axis the pair is laid out along.
  final Axis axis;

  /// The ambient text direction.
  final TextDirection textDirection;

  /// Whether both buttons receive a callback.
  final bool enabled;
}

const List<_Case> _kCases = <_Case>[
  _Case(
    name: 'horizontal',
    description: 'places Cancel leading and Save trailing at equal width',
  ),
  _Case(
    name: 'vertical',
    description: 'places Save above Cancel at the wider label width',
    axis: Axis.vertical,
  ),
  _Case(
    name: 'horizontal_rtl',
    description: 'mirrors the horizontal order in a right-to-left context',
    textDirection: TextDirection.rtl,
  ),
  _Case(
    name: 'disabled',
    description: 'renders both buttons disabled when the callbacks are null',
    enabled: false,
  ),
];

void main() {
  for (final testCase in _kCases) {
    testWidgets(
      'ButtonPair ${testCase.description}',
      tags: _kGoldenTags,
      (tester) async {
        tester.view.physicalSize = _kViewport;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_Subject(testCase: testCase));

        await expectLater(
          find.byType(ButtonPair),
          matchesGoldenFile('goldens/button_pair_${testCase.name}.png'),
        );
      },
    );
  }
}

/// Stands in for a real action so a button renders enabled.
void _noop() {}

/// The widget under test inside the Material ancestors its buttons need.
///
/// [MaterialApp] supplies the theme the buttons are styled from.
/// [Directionality] applies the case's text direction. [Center] gives the
/// pair loose constraints, so a vertical pair is free to shrink to its
/// wider label. [RepaintBoundary] bounds the captured image to the padded
/// [Material] surface around the [ButtonPair].
class _Subject extends StatelessWidget {
  const _Subject({required this.testCase});

  /// The configuration to render.
  final _Case testCase;

  @override
  Widget build(BuildContext context) {
    final callback = testCase.enabled ? _noop : null;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: testCase.textDirection,
        child: Center(
          child: RepaintBoundary(
            child: Material(
              child: Padding(
                padding: _kSurfacePadding,
                child: ButtonPair(
                  onPrimary: callback,
                  onSecondary: callback,
                  axis: testCase.axis,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
