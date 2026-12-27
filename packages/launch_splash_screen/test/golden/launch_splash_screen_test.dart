// packages/launch_splash_screen/test/golden/launch_splash_screen_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:launch_splash_screen/launch_splash_screen.dart'
    show LaunchSplashScreen;
import 'package:material_ui/material_ui.dart';

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  testWidgets(
    'LaunchSplashScreen renders correctly',
    tags: golden,
    (tester) async {
      // 1. Set explicit surface size for consistent rendering across platforms
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // 2. Pump widget wrapped in MaterialApp
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaunchSplashScreen(
              timeoutDuration: const Duration(seconds: 30),
              spinner: const CircularProgressIndicator(),
              onCompleted: (context) {},
              onFailure: (
                BuildContext context,
                Object error,
                StackTrace stackTrace,
              ) {},
              splashDuration: const Duration(seconds: 15),
              child: Container(
                width: 150,
                height: 150,
                color: Colors.deepPurpleAccent,
              ),
            ),
          ),
        ),
      );

      // 3. Ensure asynchronous image decoding completes in real-time execution
      await tester.runAsync(() async {
        final element = find.byType(LaunchSplashScreen).evaluate().first;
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
        find.byType(LaunchSplashScreen),
        matchesGoldenFile('goldens/launch_splash_screen.png'),
      );
    },
  );
}
