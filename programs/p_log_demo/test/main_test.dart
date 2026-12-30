// programs/p_log_demo/test/main_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:p_log_demo/main.dart' as app;
import 'package:status_bar_visibility/status_bar_visibility.dart';

const _statusBarChannels = [
  MethodChannel('status_bar_android'),
  MethodChannel('status_bar_ios'),
];

const _showStatusBarDelay = Duration(seconds: 3);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  /// Every `isHidden` value sent to a native plugin, in order.
  late List<Object?> sentIsHidden;

  setUp(() {
    sentIsHidden = [];
    StatusBarVisibility().reset();

    for (final channel in _statusBarChannels) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        final arguments = call.arguments as Map<Object?, Object?>;
        sentIsHidden.add(arguments['isHidden']);
        return null;
      });
    }
  });

  tearDown(() {
    for (final channel in _statusBarChannels) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
    }
  });

  group('main', () {
    testWidgets(
      'hides the status bar at launch, then shows it after the delay',
      (tester) async {
        await app.main();
        await tester.pump();

        expect(find.byType(app.MainApp), findsOneWidget);
        expect(sentIsHidden, [true]);

        await tester.pump(_showStatusBarDelay);

        expect(sentIsHidden, [true, false]);
        expect(StatusBarVisibility().isBarHidden(), isFalse);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    // An unguarded call after the delay throws NotInitializedError, which
    // fails this test.
    testWidgets('leaves the status bar alone on unsupported platforms', (
      tester,
    ) async {
      await app.main();
      await tester.pump();
      await tester.pump(_showStatusBarDelay);

      expect(find.byType(app.MainApp), findsOneWidget);
      expect(sentIsHidden, isEmpty);
      expect(StatusBarVisibility().isInitialized(), isFalse);
    }, variant: TargetPlatformVariant.desktop());
  });

  group('MainApp', () {
    testWidgets('shows white text on a black screen', (tester) async {
      await tester.pumpWidget(const app.MainApp());

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      final text = tester.widget<Text>(find.text('Hello World!'));

      expect(scaffold.backgroundColor, Colors.black);
      expect(text.style?.color, Colors.white);
    });

    // flutter_test fails any test that ends with a pending timer, so this
    // test fails if dispose() stops cancelling the status bar timer.
    testWidgets('cancels the status bar timer on dispose', (tester) async {
      await tester.pumpWidget(const app.MainApp());

      await tester.pumpWidget(const SizedBox.shrink());

      expect(find.byType(app.MainApp), findsNothing);
    });
  });
}
