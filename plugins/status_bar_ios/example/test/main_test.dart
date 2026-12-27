// plugins/status_bar_ios/example/test/main_test.dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_ios/status_bar_ios.dart' show StatusBarIosPlatform;
import 'package:status_bar_ios_example/main.dart' as app;

/// Records every visibility request instead of talking to iOS.
///
/// Leave [pendingCall] `null` for calls that complete immediately. Assign
/// a [Completer] to hold a call open until the test completes it.
class FakeStatusBarIosPlatform extends StatusBarIosPlatform {
  final List<bool> isHiddenCalls = <bool>[];

  Completer<void>? pendingCall;

  @override
  Future<void> setVisibility({required bool isHidden}) {
    isHiddenCalls.add(isHidden);
    return pendingCall?.future ?? Future<void>.value();
  }
}

const _showLabel = 'Show Status Bar';
const _hideLabel = 'Hide Status Bar';

Future<void> _pumpTogglePage(WidgetTester tester) {
  return tester.pumpWidget(
    const MaterialApp(home: app.StatusBarTogglePage()),
  );
}

Future<void> _tapToggleButton(WidgetTester tester) async {
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
}

void main() {
  late StatusBarIosPlatform originalPlatform;
  late FakeStatusBarIosPlatform fakePlatform;

  setUp(() {
    originalPlatform = StatusBarIosPlatform.instance;
    fakePlatform = FakeStatusBarIosPlatform();
    StatusBarIosPlatform.instance = fakePlatform;
  });

  tearDown(() {
    StatusBarIosPlatform.instance = originalPlatform;
  });

  group('main', () {
    testWidgets('hides the status bar once before the app is shown', (
      tester,
    ) async {
      await app.main();
      await tester.pumpAndSettle();

      expect(fakePlatform.isHiddenCalls, <bool>[true]);
      expect(find.byType(app.StatusBarExampleApp), findsOneWidget);
    });

    testWidgets('starts on the toggle page offering to show the bar', (
      tester,
    ) async {
      await app.main();
      await tester.pumpAndSettle();

      expect(find.byType(app.StatusBarTogglePage), findsOneWidget);
      expect(find.text(_showLabel), findsOneWidget);
    });
  });

  group('StatusBarExampleApp', () {
    testWidgets('uses a black scaffold background', (tester) async {
      await tester.pumpWidget(const app.StatusBarExampleApp());

      final materialApp = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );

      expect(materialApp.theme?.scaffoldBackgroundColor, Colors.black);
    });

    testWidgets('shows the toggle page as its home', (tester) async {
      await tester.pumpWidget(const app.StatusBarExampleApp());

      expect(find.byType(app.StatusBarTogglePage), findsOneWidget);
    });

    testWidgets('makes no platform call by itself', (tester) async {
      await tester.pumpWidget(const app.StatusBarExampleApp());

      expect(fakePlatform.isHiddenCalls, isEmpty);
    });
  });

  group('StatusBarTogglePage', () {
    testWidgets('initially offers to show the status bar', (tester) async {
      await _pumpTogglePage(tester);

      expect(find.text(_showLabel), findsOneWidget);
      expect(find.text(_hideLabel), findsNothing);
      expect(fakePlatform.isHiddenCalls, isEmpty);
    });

    testWidgets('centers a single toggle button', (tester) async {
      await _pumpTogglePage(tester);

      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byType(ElevatedButton),
          matching: find.byType(Center),
        ),
        findsOneWidget,
      );
    });

    testWidgets('first tap shows the bar and offers to hide it', (
      tester,
    ) async {
      await _pumpTogglePage(tester);

      await _tapToggleButton(tester);

      expect(fakePlatform.isHiddenCalls, <bool>[false]);
      expect(find.text(_hideLabel), findsOneWidget);
      expect(find.text(_showLabel), findsNothing);
    });

    testWidgets('second tap hides the bar and offers to show it again', (
      tester,
    ) async {
      await _pumpTogglePage(tester);

      await _tapToggleButton(tester);
      await _tapToggleButton(tester);

      expect(fakePlatform.isHiddenCalls, <bool>[false, true]);
      expect(find.text(_showLabel), findsOneWidget);
      expect(find.text(_hideLabel), findsNothing);
    });

    testWidgets('keeps the old label until the platform call completes', (
      tester,
    ) async {
      final pendingCall = Completer<void>();
      fakePlatform.pendingCall = pendingCall;
      await _pumpTogglePage(tester);

      await _tapToggleButton(tester);

      expect(fakePlatform.isHiddenCalls, <bool>[false]);
      expect(find.text(_showLabel), findsOneWidget);

      pendingCall.complete();
      await tester.pumpAndSettle();

      expect(find.text(_hideLabel), findsOneWidget);
    });

    testWidgets('ignores a platform call that completes after disposal', (
      tester,
    ) async {
      final pendingCall = Completer<void>();
      fakePlatform.pendingCall = pendingCall;
      await _pumpTogglePage(tester);
      await _tapToggleButton(tester);

      await tester.pumpWidget(const SizedBox.shrink());
      pendingCall.complete();
      await tester.pumpAndSettle();

      expect(find.byType(app.StatusBarTogglePage), findsNothing);
      expect(fakePlatform.isHiddenCalls, <bool>[false]);
      expect(tester.takeException(), isNull);
    });
  });
}
