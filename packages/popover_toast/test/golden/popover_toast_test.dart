// packages/popover_toast/test/golden/popover_toast_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:popover_toast/popover_toast.dart' show PopoverToast;

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  /// Long enough that the auto-dismiss timer cannot fire mid-test.
  const duration = Duration(seconds: 5);

  testWidgets(
    'PopoverToast renders over the host screen while shown',
    tags: golden,
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const _Host(duration: duration));

      // Present the popover and run the route transition to completion.
      // pumpAndSettle only waits on frames, not timers, so the 5 s
      // auto-dismiss timer does not hold it up.
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<void>), findsOneWidget);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/popover_toast_shown.png'),
      );

      // Let the timer dismiss the popover so nothing is pending at teardown.
      await tester.pump(duration);
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<void>), findsNothing);
    },
  );
}

/// Minimal screen that presents the popover above itself.
///
/// The trigger sits at the bottom so the centred popover is isolated in
/// the golden rather than overlapping the button that opened it.
class _Host extends StatelessWidget {
  const _Host({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Host screen')),
        body: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => PopoverToast.show<void>(
                  context,
                  duration: duration,
                  child: const _ToastContent(),
                ),
                child: const Text('[btn] Show popover'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The content rendered on top of the barrier.
class _ToastContent extends StatelessWidget {
  const _ToastContent();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Text('Save the King'),
      ),
    );
  }
}
