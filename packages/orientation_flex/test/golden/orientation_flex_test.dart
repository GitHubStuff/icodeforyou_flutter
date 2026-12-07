// packages/orientation_flex/test/golden/orientation_flex_golden_test.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orientation_flex/orientation_flex.dart' show OrientationFlex;

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// Side length, in logical pixels, of each swatch laid out by the flex.
const double _kSwatchExtent = 100;

/// One solid swatch per child. Solid colors keep the goldens independent
/// of font rendering, so they are stable across platforms.
const List<Color> _kSwatchColors = <Color>[
  Color(0xFFD32F2F),
  Color(0xFF388E3C),
  Color(0xFF1976D2),
];

/// One viewport per `AspectShape`, keyed by the name used in both the
/// test description and the golden file name.
const Map<String, Size> _kViewports = <String, Size>{
  'portrait': Size(600, 800),
  'landscape': Size(800, 600),
  'square': Size(600, 600),
};

void main() {
  for (final MapEntry(key: shape, value: size) in _kViewports.entries) {
    testWidgets(
      'OrientationFlex matches its golden in a $shape viewport',
      tags: _kGoldenTags,
      (tester) async {
        // OrientationFlex reads MediaQuery.sizeOf, which is fed by the
        // view, not by the surface size. Size the view itself.
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const _Subject());

        await expectLater(
          find.byType(OrientationFlex),
          matchesGoldenFile('goldens/orientation_flex_$shape.png'),
        );
      },
    );
  }
}

/// The widget under test, with only the ancestors it needs.
///
/// [Directionality] is required by a horizontal [Flex]. [RepaintBoundary]
/// makes the captured image exactly the [OrientationFlex] and nothing else.
class _Subject extends StatelessWidget {
  const _Subject();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: OrientationFlex(
          children: <Widget>[
            for (final color in _kSwatchColors)
              SizedBox.square(
                dimension: _kSwatchExtent,
                child: ColoredBox(color: color),
              ),
          ],
        ),
      ),
    );
  }
}
