// packages/uniform_cluster/test/golden/uniform_cluster_golden_test.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniform_cluster/uniform_cluster.dart' show UniformCluster;

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// The viewport every golden is captured in, in logical pixels.
const Size _kViewport = Size(400, 300);

/// Height of every swatch, in logical pixels.
const double _kSwatchHeight = 48;

/// A spacing that differs from the cluster's default, for the
/// custom-spacing golden.
const double _kCustomSpacing = 24;

/// Each child's own preferred width paired with its color. The widths
/// differ on purpose: the cluster's job is to make the children uniform
/// anyway. Solid colors keep the goldens independent of font rendering.
const List<(double, Color)> _kSwatches = <(double, Color)>[
  (40, Color(0xFFD32F2F)),
  (120, Color(0xFF388E3C)),
  (80, Color(0xFF1976D2)),
];

/// The layout axes under test, keyed by the name used in both the test
/// description and the golden file name.
const Map<String, Axis> _kAxes = <String, Axis>{
  'horizontal': Axis.horizontal,
  'vertical': Axis.vertical,
};

void main() {
  for (final MapEntry(key: name, value: axis) in _kAxes.entries) {
    testWidgets(
      'UniformCluster equalizes its children along the $name axis',
      tags: _kGoldenTags,
      (tester) async {
        _sizeView(tester);

        await tester.pumpWidget(_Subject(axis: axis));

        await _expectGolden(name);
      },
    );
  }

  testWidgets(
    'UniformCluster applies a custom spacing between children',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(
        const _Subject(axis: Axis.horizontal, spacing: _kCustomSpacing),
      );

      await _expectGolden('custom_spacing');
    },
  );
}

/// Sizes the test view to [_kViewport] at a 1:1 pixel ratio and restores
/// it when the test ends.
void _sizeView(WidgetTester tester) {
  tester.view.physicalSize = _kViewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Compares the cluster against `goldens/uniform_cluster_<name>.png`.
Future<void> _expectGolden(String name) {
  return expectLater(
    find.byType(UniformCluster),
    matchesGoldenFile('goldens/uniform_cluster_$name.png'),
  );
}

/// The widget under test, with only the ancestors it needs.
///
/// [Directionality] is required by the cluster's [Row]. [Center] gives
/// the cluster loose constraints, so a vertical cluster is free to
/// shrink to its widest child instead of being stretched to the
/// viewport. [RepaintBoundary] makes the captured image exactly the
/// [UniformCluster] and nothing else.
class _Subject extends StatelessWidget {
  const _Subject({required this.axis, this.spacing});

  /// The axis the cluster lays its children out along.
  final Axis axis;

  /// The gap between children, or `null` to use the cluster's default.
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      for (final (width, color) in _kSwatches)
        SizedBox(
          width: width,
          height: _kSwatchHeight,
          child: ColoredBox(color: color),
        ),
    ];

    final spacing = this.spacing;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          child: spacing == null
              ? UniformCluster(axis: axis, children: children)
              : UniformCluster(
                  axis: axis,
                  spacing: spacing,
                  children: children,
                ),
        ),
      ),
    );
  }
}
