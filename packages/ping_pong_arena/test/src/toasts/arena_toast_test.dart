// packages/ping_pong_arena/test/src/toasts/arena_toast_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/toasts/arena_toast.dart' show ArenaToast;

void main() {
  const message = 'No Ping Pong Balls';
  const moment = Duration(milliseconds: 1);

  Widget arena({Widget? toast, VoidCallback? onTap}) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: [
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: const SizedBox.expand(),
        ),
        ?toast,
      ],
    ),
  );

  group('ArenaToast', () {
    const toast = ArenaToast(message: message);

    testWidgets('appears after the delay and then goes away', (tester) async {
      await tester.pumpWidget(arena(toast: toast));
      await tester.pump(ArenaToast.delay - moment);
      expect(find.text(message), findsNothing);

      await tester.pump(moment);
      expect(find.text(message), findsOneWidget);

      await tester.pump(ArenaToast.visibleTime - moment);
      expect(find.text(message), findsOneWidget);

      await tester.pump(moment);
      await tester.pumpAndSettle();
      expect(find.text(message), findsNothing);
    });

    testWidgets('never appears if it is removed in time', (tester) async {
      await tester.pumpWidget(arena(toast: toast));
      await tester.pump(ArenaToast.delay - moment);
      await tester.pumpWidget(arena());
      await tester.pump(ArenaToast.visibleTime);

      expect(find.text(message), findsNothing);
    });

    testWidgets('sits at the bottom center', (tester) async {
      await tester.pumpWidget(arena(toast: toast));
      await tester.pump(ArenaToast.delay);
      await tester.pump(ArenaToast.fadeTime);

      final screen = tester.getRect(find.byType(Stack).first);
      final text = tester.getRect(find.text(message));
      expect(text.center.dx, closeTo(screen.center.dx, 0.5));
      expect(text.bottom, screen.bottom - 28);
    });

    testWidgets('lets taps through', (tester) async {
      var taps = 0;
      await tester.pumpWidget(arena(toast: toast, onTap: () => taps++));
      await tester.pump(ArenaToast.delay);
      await tester.tapAt(tester.getCenter(find.text(message)));

      expect(taps, 1);
    });

    testWidgets('is announced to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(arena(toast: toast));
      await tester.pump(ArenaToast.delay);
      await tester.pump(ArenaToast.fadeTime);

      expect(
        tester.getSemantics(find.text(message)),
        matchesSemantics(label: message, isLiveRegion: true),
      );
      handle.dispose();
    });
  });
}
