// packages/demo/test/src/popover_toast_demo/static_child_demo_test.dart

import 'package:demo/demo.dart' show StaticChildDemo, ToastButton;
import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:popover_toast/popover_toast.dart' show PopoverToast;

const _showToast = 'Show toast';
const _saved = 'Saved';

/// The popover's own lifetime, as configured by [ToastButton].
const _toastDuration = Duration(milliseconds: 750);

/// Long enough for the popover's enter or exit transition to finish.
const _transition = Duration(milliseconds: 200);

/// Far from the popover content, so a tap here lands on the barrier.
const _barrierPoint = Offset(10, 10);

Future<void> _pumpButton(WidgetTester tester) {
  // Constructed at runtime so the constructor counts towards coverage.
  // ignore: prefer_const_constructors
  final Widget button = ToastButton();
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: button)),
    ),
  );
}

/// Taps the button and runs the popover's enter transition.
///
/// Never settles: the button's ink splash would walk the fake clock past
/// the popover's 750 ms lifetime.
Future<void> _showPopover(WidgetTester tester) async {
  await tester.tap(find.text(_showToast));
  await tester.pump();
  await tester.pump(_transition);
}

void main() {
  group('StaticChildDemo', () {
    testWidgets('centres a ToastButton in its own app and scaffold', (
      tester,
    ) async {
      // ignore: prefer_const_constructors
      final Widget demo = StaticChildDemo();

      await tester.pumpWidget(demo);

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(Center),
          matching: find.byType(ToastButton),
        ),
        findsOneWidget,
      );
      expect(find.text(_showToast), findsOneWidget);
    });
  });

  group('ToastButton', () {
    testWidgets('renders an ElevatedButton labelled Show toast', (
      tester,
    ) async {
      await _pumpButton(tester);

      expect(
        find.widgetWithText(ElevatedButton, _showToast),
        findsOneWidget,
      );
      expect(find.byType(PopoverToast<void>), findsNothing);
    });

    testWidgets('shows a Saved card in a popover when tapped', (tester) async {
      await _pumpButton(tester);

      await _showPopover(tester);

      final popover = find.byType(PopoverToast<void>);
      expect(popover, findsOneWidget);
      expect(
        find.descendant(of: popover, matching: find.byType(Card)),
        findsOneWidget,
      );
      expect(find.text(_saved), findsOneWidget);

      await tester.pump(_toastDuration);
      await tester.pumpAndSettle();
    });

    testWidgets('configures the popover alignment, barrier and lifetime', (
      tester,
    ) async {
      await _pumpButton(tester);

      await _showPopover(tester);

      final popover = tester.widget<PopoverToast<void>>(
        find.byType(PopoverToast<void>),
      );
      expect(popover.alignment, const Alignment(0, 0.25));
      expect(popover.barrierColor, Colors.black87);
      expect(popover.barrierDismissible, isTrue);
      expect(popover.duration, _toastDuration);

      await tester.pump(_toastDuration);
      await tester.pumpAndSettle();
    });

    testWidgets('fires a light haptic when tapped', (tester) async {
      final hapticCalls = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            hapticCalls.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pumpButton(tester);

      await _showPopover(tester);

      expect(hapticCalls, <Object?>['HapticFeedbackType.lightImpact']);

      await tester.pump(_toastDuration);
      await tester.pumpAndSettle();
    });

    testWidgets('dismisses the popover when its duration elapses', (
      tester,
    ) async {
      await _pumpButton(tester);
      await _showPopover(tester);

      await tester.pump(_toastDuration);
      await tester.pumpAndSettle();

      expect(find.byType(PopoverToast<void>), findsNothing);
      expect(find.text(_saved), findsNothing);
      expect(find.text(_showToast), findsOneWidget);
    });

    testWidgets('dismisses the popover on a barrier tap', (tester) async {
      await _pumpButton(tester);
      await _showPopover(tester);

      await tester.tapAt(_barrierPoint);
      await tester.pump();
      await tester.pump(_transition);

      expect(find.byType(PopoverToast<void>), findsNothing);
      expect(find.text(_showToast), findsOneWidget);

      await tester.pumpAndSettle();
    });
  });
}
