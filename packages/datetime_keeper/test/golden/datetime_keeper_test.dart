// packages/datetime_keeper/test/golden/datetime_keeper_golden_test.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/datetime_keeper.dart' show DatetimeKeeper;

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  testWidgets(
    'DatetimeKeeper renders correctly',
    tags: golden,
    (tester) async {
      // 1. Set explicit surface size for consistent rendering across platforms
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 2. Pump widget wrapped in MaterialApp
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DatetimeKeeper(),
          ),
        ),
      );

      // 3. Ensure asynchronous image decoding completes in real-time execution
      await tester.runAsync(() async {
        final element = find.byType(DatetimeKeeper).evaluate().first;
        final imageElement = find.descendant(
          of: find.byWidget(element.widget),
          matching: find.byType(Image),
        );

        if (imageElement.evaluate().isNotEmpty) {
          final Image image = tester.widget(imageElement.first);
          await precacheImage(image.image, element);
        }
      });

      await tester.pumpAndSettle();

      // 4. Compare golden file
      await expectLater(
        find.byType(DatetimeKeeper),
        matchesGoldenFile('goldens/datetime_keeper.png'),
      );
    },
  );
}
