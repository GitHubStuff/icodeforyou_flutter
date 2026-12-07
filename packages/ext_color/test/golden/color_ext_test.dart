// packages/ext_color/test/golden/ext_color_golden_test.dart
import 'package:ext_color/ext_color.dart' show ColorExt;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// One row per source color. Grey is included because it has no hue, so
/// `toNeonAccent()` must return it unchanged.
const List<Color> _sources = <Color>[
  Colors.red,
  Colors.green,
  Colors.blue,
  Colors.grey,
];

/// The edge of one swatch, in logical pixels.
const double _swatchEdge = 100;

/// One row of swatches: the [source], then every color [ColorExt]
/// derives from it, left to right.
List<Color> _swatchRow(Color source) => <Color>[
  source,
  source.contrastingColor(),
  source.withAlphaValue(),
  source.toNeonAccent(),
  source.toNeonCore(),
];

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  testWidgets(
    'ColorExt renders its derived colors',
    tags: golden,
    (tester) async {
      // 1. Size the surface to exactly fit the swatch grid
      final columns = _swatchRow(_sources.first).length;
      await tester.binding.setSurfaceSize(
        Size(_swatchEdge * columns, _swatchEdge * _sources.length),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 2. Pump the swatch grid
      await tester.pumpWidget(const _Swatches());

      // 3. Compare golden file
      await expectLater(
        find.byType(_Swatches),
        matchesGoldenFile('goldens/ext_color.png'),
      );
    },
  );
}

/// A grid of solid swatches: one row per entry in [_sources], one column
/// per color in [_swatchRow].
///
/// Solid colors keep the golden independent of font rendering. The white
/// backdrop is what the translucent `withAlphaValue()` swatch blends
/// over. [RepaintBoundary] makes the captured image exactly the grid.
class _Swatches extends StatelessWidget {
  const _Swatches();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: ColoredBox(
          color: Colors.white,
          child: Column(
            children: <Widget>[
              for (final source in _sources)
                Row(
                  children: <Widget>[
                    for (final color in _swatchRow(source))
                      SizedBox.square(
                        dimension: _swatchEdge,
                        child: ColoredBox(color: color),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
