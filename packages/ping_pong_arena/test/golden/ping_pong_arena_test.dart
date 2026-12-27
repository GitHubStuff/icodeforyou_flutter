// packages/ping_pong_arena/test/golden/ping_pong_arena_golden_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../lib/ping_pong_arena.dart'
    show PingPongArena, PingPongBall, PingPongController;

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  testWidgets('PingPongArena renders correctly', tags: golden, (tester) async {
    // 1. Set explicit surface size for consistent rendering across platforms
    await tester.binding.setSurfaceSize(const Size(600, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // 2. Pump widget wrapped in MaterialApp. The ball fills the arena, so
    //    there is only one place for it.
    final controller = PingPongController()
      ..add(
        const PingPongBall(
          id: 1,
          radius: 300,
          speed: 0,
          border: Colors.indigo,
          color: Colors.amber,
          child: Center(child: FlutterLogo(size: 200)),
        ),
      );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PingPongArena(controller: controller)),
      ),
    );
    await tester.pump();
    await tester.pump();
    controller.stop();

    // 3. Ensure asynchronous image decoding completes in real-time execution
    await tester.runAsync(() async {
      final element = find.byType(PingPongArena).evaluate().first;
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
      find.byType(PingPongArena),
      matchesGoldenFile('goldens/ping_pong_arena.png'),
    );
  });
}
