// packages/anchored/test/golden/anchored_golden_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/anchored.dart' show Anchored;

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  /// Identifies the boundary the golden image is captured from.
  const goldenKey = ValueKey<String>('anchored_golden');

  /// Room around the anchor so the overhanging child is inside the capture.
  const overhangRoom = EdgeInsets.all(24);

  const anchorSize = Size(120, 80);
  const badgeSize = Size.square(24);
  const anchorColor = Color(0xFF1565C0);
  const badgeColor = Color(0xFFD32F2F);
  const backgroundColor = Color(0xFFFFFFFF);

  testWidgets(
    'Anchored renders correctly',
    tags: golden,
    (tester) async {
      // Explicit surface size for consistent rendering across platforms.
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: goldenKey,
              child: ColoredBox(
                color: backgroundColor,
                child: Padding(
                  padding: overhangRoom,
                  child: Anchored(
                    alignment: Alignment.topRight,
                    offset: const Offset(8, -8),
                    toAnchor: SizedBox.fromSize(
                      size: anchorSize,
                      child: const ColoredBox(color: anchorColor),
                    ),
                    child: SizedBox.fromSize(
                      size: badgeSize,
                      child: const ColoredBox(color: badgeColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/anchored.png'),
      );
    },
  );
}
