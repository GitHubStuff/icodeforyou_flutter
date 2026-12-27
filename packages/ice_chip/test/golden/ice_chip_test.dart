// packages/ice_chip/test/golden/ice_chip_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ice_chip/ice_chip.dart' show IceChip;
import 'package:material_ui/material_ui.dart';

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  /// Identifies the boundary the golden image is captured from.
  const goldenKey = ValueKey<String>('ice_chip_golden');

  /// Room around the chip so its border and shadow are inside the capture.
  const chipRoom = EdgeInsets.all(24);

  const label = 'vanilla';
  const backgroundColor = Color(0xFFB3E5FC);

  testWidgets(
    'IceChip renders correctly',
    tags: golden,
    (tester) async {
      // Explicit surface size for consistent rendering across platforms.
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(brightness: Brightness.light),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: goldenKey,
                child: Padding(
                  padding: chipRoom,
                  child: IceChip.text(
                    label,
                    backgroundColor: backgroundColor,
                    showBorder: true,
                    onPress: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/ice_chip.png'),
      );
    },
  );
}
