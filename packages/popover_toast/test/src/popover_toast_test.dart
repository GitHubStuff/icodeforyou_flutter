// packages/popover_toast/test/src/popover_toast_test.dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:popover_toast/popover_toast.dart';

const _showButton = 'show';
const _content = 'content';
const _popButton = 'pop';
const _popValue = 'done';
const _coverButton = 'cover';
const _coverContent = 'cover content';
const _secondContent = 'second content';

/// Far from the centred content, so a tap here lands on the barrier.
const _barrierPoint = Offset(10, 10);

/// Pumps a host screen and presents a [PopoverToast] from it via [show].
///
/// The host trigger is a splash-free [GestureDetector] on purpose: an ink
/// button keeps `pumpAndSettle` pumping through its splash animation, which
/// walks the fake clock to the auto-dismiss deadline before the test starts.
///
/// Returns the future [show] returned. Callers attach `.then` rather than
/// awaiting it, because awaiting a not-yet-dismissed popover would hang.
Future<Future<T?>> _present<T>(
  WidgetTester tester, {
  required Widget child,
  Duration duration = PopoverToast.defaultDuration,
  bool barrierDismissible = true,
  Alignment alignment = Alignment.center,
  Color barrierColor = PopoverToast.defaultBarrierColor,
}) async {
  late Future<T?> result;

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => GestureDetector(
            onTap: () {
              result = PopoverToast.show<T>(
                context,
                duration: duration,
                barrierDismissible: barrierDismissible,
                alignment: alignment,
                barrierColor: barrierColor,
                child: child,
              );
            },
            child: const Text(_showButton),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text(_showButton));
  await tester.pumpAndSettle();

  // Hands back the pending future so callers can await it later. Awaiting it
  // here would block until the toast is dismissed.
  // ignore: async_return_with_no_await
  return result;
}

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

/// A child that pops the popover with [_popValue] when tapped.
Widget _poppingChild() => Builder(
  builder: (context) => GestureDetector(
    onTap: () => Navigator.of(context).pop(_popValue),
    child: const Text(_popButton),
  ),
);

/// A child that pushes an opaque page over the popover when tapped.
Widget _coveringChild() => Builder(
  builder: (context) => GestureDetector(
    onTap: () => Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const Scaffold(body: Text(_coverContent)),
      ),
    ),
    child: const Text(_coverButton),
  ),
);

void main() {
  group('PopoverToast', () {
    testWidgets('show presents the child over the barrier', (tester) async {
      await _present<void>(tester, child: const Text(_content));

      expect(find.byType(PopoverToast<void>), findsOneWidget);
      expect(find.text(_content), findsOneWidget);
      expect(find.text(_showButton), findsOneWidget);
    });

    testWidgets('applies default alignment and barrier color', (tester) async {
      await _present<void>(tester, child: const Text(_content));

      final popover = find.byType(PopoverToast<void>);
      final align = tester.widget<Align>(
        find.descendant(of: popover, matching: find.byType(Align)),
      );
      final barrier = tester.widget<ColoredBox>(
        find.descendant(of: popover, matching: find.byType(ColoredBox)),
      );

      expect(align.alignment, Alignment.center);
      expect(barrier.color, PopoverToast.defaultBarrierColor);
    });

    testWidgets('applies custom alignment and barrier color', (tester) async {
      const alignment = Alignment.bottomRight;
      const barrierColor = Colors.red;

      await _present<void>(
        tester,
        alignment: alignment,
        barrierColor: barrierColor,
        child: const Text(_content),
      );

      final popover = find.byType(PopoverToast<void>);
      final align = tester.widget<Align>(
        find.descendant(of: popover, matching: find.byType(Align)),
      );
      final barrier = tester.widget<ColoredBox>(
        find.descendant(of: popover, matching: find.byType(ColoredBox)),
      );

      expect(align.alignment, alignment);
      expect(barrier.color, barrierColor);
    });

    testWidgets('dismisses with null when duration elapses', (tester) async {
      var completed = false;
      Object? value = _popValue;

      final result = await _present<String>(
        tester,
        child: const Text(_content),
      );
      unawaited(
        result.then((v) {
          completed = true;
          value = v;
        }),
      );

      await tester.pump(PopoverToast.defaultDuration);
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<String>), findsNothing);
      expect(completed, isTrue);
      expect(value, isNull);
    });

    testWidgets('honors a custom duration', (tester) async {
      const duration = Duration(seconds: 3);

      await _present<void>(
        tester,
        duration: duration,
        child: const Text(_content),
      );

      await tester.pump(PopoverToast.defaultDuration);
      await tester.pumpAndSettle();
      expect(find.byType(PopoverToast<void>), findsOneWidget);

      await tester.pump(duration);
      await tester.pumpAndSettle();
      expect(find.byType(PopoverToast<void>), findsNothing);
    });

    testWidgets('a barrier tap dismisses with null', (tester) async {
      var completed = false;
      Object? value = _popValue;

      final result = await _present<String>(
        tester,
        child: const Text(_content),
      );
      unawaited(
        result.then((v) {
          completed = true;
          value = v;
        }),
      );

      await tester.tapAt(_barrierPoint);
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<String>), findsNothing);
      expect(completed, isTrue);
      expect(value, isNull);
    });

    testWidgets('a tap on the child does not dismiss', (tester) async {
      await _present<void>(tester, child: const Text(_content));

      await tester.tap(find.text(_content));
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<void>), findsOneWidget);
    });

    testWidgets('completes with the value the child pops with', (tester) async {
      var completed = false;
      String? value;

      final result = await _present<String>(tester, child: _poppingChild());
      unawaited(
        result.then((v) {
          completed = true;
          value = v;
        }),
      );

      await tester.tap(find.text(_popButton));
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<String>), findsNothing);
      expect(completed, isTrue);
      expect(value, _popValue);
    });

    testWidgets('the back action dismisses when barrierDismissible', (
      tester,
    ) async {
      var completed = false;

      final result = await _present<void>(tester, child: const Text(_content));
      unawaited(result.then((_) => completed = true));

      await _navigator(tester).maybePop();
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<void>), findsNothing);
      expect(completed, isTrue);
    });

    group('when the timer fires during the exit transition', () {
      testWidgets('after a barrier tap it does not pop the host', (
        tester,
      ) async {
        await _present<void>(tester, child: const Text(_content));

        await tester.tapAt(_barrierPoint);
        // No settle: the route is popped but still in the tree for its
        // exit transition when the deadline passes.
        await tester.pump(PopoverToast.defaultDuration);
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsNothing);
        expect(find.text(_showButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('after the child pops it does not pop the host', (
        tester,
      ) async {
        await _present<String>(tester, child: _poppingChild());

        await tester.tap(find.text(_popButton));
        await tester.pump(PopoverToast.defaultDuration);
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<String>), findsNothing);
        expect(find.text(_showButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });

    group('when another route covers it', () {
      testWidgets('duration removes it from underneath and completes with '
          'null', (tester) async {
        const duration = Duration(seconds: 3);
        var completed = false;
        Object? value = _popValue;

        final result = await _present<String>(
          tester,
          duration: duration,
          child: _coveringChild(),
        );
        unawaited(
          result.then((v) {
            completed = true;
            value = v;
          }),
        );

        await tester.tap(find.text(_coverButton));
        await tester.pumpAndSettle();

        expect(find.text(_coverContent), findsOneWidget);
        expect(
          find.byType(PopoverToast<String>, skipOffstage: false),
          findsOneWidget,
        );
        expect(completed, isFalse);

        await tester.pump(duration);
        await tester.pumpAndSettle();

        expect(
          find.byType(PopoverToast<String>, skipOffstage: false),
          findsNothing,
        );
        expect(completed, isTrue);
        expect(value, isNull);
        expect(find.text(_coverContent), findsOneWidget);
        expect(tester.takeException(), isNull);

        _navigator(tester).pop();
        await tester.pumpAndSettle();

        expect(find.text(_coverContent), findsNothing);
        expect(find.text(_showButton), findsOneWidget);
      });

      testWidgets('a non-dismissible popover under a second popover still '
          'ends at its own duration', (tester) async {
        const firstDuration = Duration(seconds: 2);
        const secondDuration = Duration(seconds: 6);

        await _present<void>(
          tester,
          duration: firstDuration,
          barrierDismissible: false,
          child: const Text(_content),
        );

        final hostContext = tester.element(find.text(_showButton));
        unawaited(
          PopoverToast.show<void>(
            hostContext,
            duration: secondDuration,
            child: const Text(_secondContent),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsNWidgets(2));

        await tester.pump(firstDuration);
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsOneWidget);
        expect(find.text(_content), findsNothing);
        expect(find.text(_secondContent), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pump(secondDuration);
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsNothing);
        expect(find.text(_showButton), findsOneWidget);
      });
    });

    group('when barrierDismissible is false', () {
      testWidgets('a barrier tap does not dismiss', (tester) async {
        await _present<void>(
          tester,
          barrierDismissible: false,
          child: const Text(_content),
        );

        await tester.tapAt(_barrierPoint);
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsOneWidget);
      });

      testWidgets('the back action does not dismiss', (tester) async {
        await _present<void>(
          tester,
          barrierDismissible: false,
          child: const Text(_content),
        );

        await _navigator(tester).maybePop();
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsOneWidget);
      });

      testWidgets('duration still dismisses', (tester) async {
        await _present<void>(
          tester,
          barrierDismissible: false,
          child: const Text(_content),
        );

        await tester.pump(PopoverToast.defaultDuration);
        await tester.pumpAndSettle();

        expect(find.byType(PopoverToast<void>), findsNothing);
      });
    });
  });
}
