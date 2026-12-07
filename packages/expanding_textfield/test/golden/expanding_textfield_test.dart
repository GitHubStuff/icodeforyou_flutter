// packages/expanding_textfield/test/golden/expanding_textfield_golden_test.dart

import 'package:expanding_textfield/expanding_textfield.dart'
    show ExpandingTextField;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  /// Identifies the boundary the golden image is captured from.
  const goldenKey = ValueKey<String>('expanding_textfield_golden');

  /// Room around the field so the floating label, which sits on the top
  /// border, is inside the capture.
  const labelRoom = EdgeInsets.all(24);

  const fieldWidth = 400.0;
  const labelText = 'Notes';
  const content = 'first line\nsecond line';

  testWidgets(
    'ExpandingTextField renders correctly',
    tags: golden,
    (tester) async {
      // Explicit surface size for consistent rendering across platforms.
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = TextEditingController(text: content);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: goldenKey,
                child: Padding(
                  padding: labelRoom,
                  child: SizedBox(
                    width: fieldWidth,
                    child: ExpandingTextField(
                      controller: controller,
                      onChanged: (_) {},
                      labelText: labelText,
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
        matchesGoldenFile('goldens/expanding_textfield.png'),
      );
    },
  );
}
