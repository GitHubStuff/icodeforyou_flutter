// packages/sequenced_animations/test/golden/sequenced_animations_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange, SequencedGrow;

List<AnimationRange> _growRanges = [
  const AnimationRange(
    begin: 0,
    end: 1.5,
    duration: Duration(milliseconds: 950),
  ),
  const AnimationRange(
    begin: 1.5,
    end: 1,
    duration: Duration(milliseconds: 100),
  ),
];

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  testWidgets(
    'SequencedAnimations renders correctly',
    tags: golden,
    (tester) async {
      // 1. Set explicit surface size for consistent rendering across platforms
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 2. Pump widget wrapped in MaterialApp
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SequencedGrow(
              ranges: _growRanges,
              child: const Text('Hi Friend'),
            ),
          ),
        ),
      );

      // 3. Ensure asynchronous image decoding completes in real-time execution
      await tester.runAsync(() async {
        final element = find.byType(SequencedGrow).evaluate().first;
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
        find.byType(SequencedGrow),
        matchesGoldenFile('goldens/sequenced_grow.png'),
      );
    },
  );
}
