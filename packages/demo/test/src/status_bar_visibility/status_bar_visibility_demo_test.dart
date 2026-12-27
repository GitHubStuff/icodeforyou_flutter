// packages/demo/test/src/status_bar_visibility/status_bar_visibility_demo_test.dart

import 'dart:async' show Completer;

import 'package:demo/demo.dart' show StatusBarVisibilityDemo;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

const _initializeButton = 'Initialize Status Bar Visibility';
const _showButton = 'Show Status Bar';
const _hideButton = 'Hide Status Bar';

const _notInitialized = 'Not Initialized';
const _notSupported = 'Not Supported';
const _hidden = 'Status Bar Hidden';
const _visible = 'Status Bar Visible';
const _notSupportedMessage =
    'Status bar visibility is not supported on this platform';

/// An in-memory [StatusBarVisibilityAbstract] that honours the contract.
///
/// [isBarHidden] throws until initialized, exactly as the real
/// implementation does, so a premature query from the widget fails the test.
class _FakeController implements StatusBarVisibilityAbstract {
  /// What the two async methods report; `false` simulates an unsupported
  /// platform.
  bool isSupported = true;

  /// When non-null, the async methods stay pending until this completes.
  Completer<void>? gate;

  /// Every async call received, in order.
  final List<String> calls = <String>[];

  bool? _isHidden;

  @override
  bool isInitialized() => _isHidden != null;

  @override
  bool isBarHidden() {
    final isHidden = _isHidden;
    if (isHidden == null) {
      throw StateError('isBarHidden() queried before initialize()');
    }
    return isHidden;
  }

  @override
  Future<bool> initialize({required bool isHidden}) {
    calls.add('initialize($isHidden)');
    return _apply(isHidden);
  }

  @override
  Future<bool> setStatusBarVisibility({required bool isHidden}) {
    calls.add('setStatusBarVisibility($isHidden)');
    return _apply(isHidden);
  }

  Future<bool> _apply(bool isHidden) async {
    await gate?.future;
    if (isSupported) _isHidden = isHidden;
    return isSupported;
  }
}

Future<void> _pumpDemo(WidgetTester tester, _FakeController controller) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(child: StatusBarVisibilityDemo(controller: controller)),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, String button) async {
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
}

bool _isEnabled(WidgetTester tester, String button) {
  final widget = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, button),
  );
  return widget.onPressed != null;
}

/// The value shown beside [label] in one of the read-only rows.
String? _rowValue(WidgetTester tester, String label) {
  final row = find
      .ancestor(of: find.text('$label: '), matching: find.byType(Row))
      .first;
  final texts = tester.widgetList<Text>(
    find.descendant(of: row, matching: find.byType(Text)),
  );
  return texts.last.data;
}

void main() {
  late _FakeController controller;

  setUp(() => controller = _FakeController());

  group('StatusBarVisibilityDemo', () {
    group('before initialization', () {
      testWidgets('builds without querying isBarHidden', (tester) async {
        await _pumpDemo(tester, controller);

        expect(tester.takeException(), isNull);
        expect(find.text(_notInitialized), findsOneWidget);
        expect(_rowValue(tester, 'isInitialized()'), 'false');
        expect(_rowValue(tester, 'isBarHidden()'), 'n/a');
        expect(_rowValue(tester, 'withBarHidden'), 'false');
        expect(controller.calls, isEmpty);
      });

      testWidgets('enables only the Initialize button', (tester) async {
        await _pumpDemo(tester, controller);

        expect(_isEnabled(tester, _initializeButton), isTrue);
        expect(_isEnabled(tester, _showButton), isFalse);
        expect(_isEnabled(tester, _hideButton), isFalse);
      });
    });

    group('Initialize', () {
      testWidgets('calls initialize and reports the visible status bar', (
        tester,
      ) async {
        await _pumpDemo(tester, controller);

        await _tap(tester, _initializeButton);

        expect(controller.calls, <String>['initialize(false)']);
        expect(find.text(_visible), findsOneWidget);
        expect(_rowValue(tester, 'isInitialized()'), 'true');
        expect(_rowValue(tester, 'isBarHidden()'), 'false');
        expect(find.byType(SnackBar), findsNothing);
      });

      testWidgets('then enables Show and Hide and disables itself', (
        tester,
      ) async {
        await _pumpDemo(tester, controller);

        await _tap(tester, _initializeButton);

        expect(_isEnabled(tester, _initializeButton), isFalse);
        expect(_isEnabled(tester, _showButton), isTrue);
        expect(_isEnabled(tester, _hideButton), isTrue);
      });

      testWidgets('reports an unsupported platform and stays available', (
        tester,
      ) async {
        controller.isSupported = false;
        await _pumpDemo(tester, controller);

        await _tap(tester, _initializeButton);

        expect(find.text(_notSupported), findsOneWidget);
        expect(find.text(_notSupportedMessage), findsOneWidget);
        expect(_rowValue(tester, 'isInitialized()'), 'false');
        expect(_rowValue(tester, 'isBarHidden()'), 'n/a');
        expect(_isEnabled(tester, _initializeButton), isTrue);
        expect(_isEnabled(tester, _showButton), isFalse);
        expect(_isEnabled(tester, _hideButton), isFalse);
      });
    });

    group('Show and Hide', () {
      testWidgets('Hide calls setStatusBarVisibility(true)', (tester) async {
        await _pumpDemo(tester, controller);
        await _tap(tester, _initializeButton);

        await _tap(tester, _hideButton);

        expect(controller.calls.last, 'setStatusBarVisibility(true)');
        expect(find.text(_hidden), findsOneWidget);
        expect(_rowValue(tester, 'isBarHidden()'), 'true');
      });

      testWidgets('Show calls setStatusBarVisibility(false)', (tester) async {
        await _pumpDemo(tester, controller);
        await _tap(tester, _initializeButton);
        await _tap(tester, _hideButton);

        await _tap(tester, _showButton);

        expect(controller.calls.last, 'setStatusBarVisibility(false)');
        expect(find.text(_visible), findsOneWidget);
        expect(_rowValue(tester, 'isBarHidden()'), 'false');
      });

      testWidgets('report an unsupported result and keep the last value', (
        tester,
      ) async {
        await _pumpDemo(tester, controller);
        await _tap(tester, _initializeButton);
        controller.isSupported = false;

        await _tap(tester, _hideButton);

        expect(find.text(_notSupported), findsOneWidget);
        expect(find.text(_notSupportedMessage), findsOneWidget);
        expect(_rowValue(tester, 'isInitialized()'), 'true');
        expect(_rowValue(tester, 'isBarHidden()'), 'false');
      });
    });

    group('while a call is in flight', () {
      testWidgets('disables every button until it completes', (tester) async {
        final gate = Completer<void>();
        controller.gate = gate;
        await _pumpDemo(tester, controller);

        await tester.tap(find.text(_initializeButton));
        await tester.pump();

        expect(_isEnabled(tester, _initializeButton), isFalse);
        expect(_isEnabled(tester, _showButton), isFalse);
        expect(_isEnabled(tester, _hideButton), isFalse);

        // A second tap lands on a disabled button and reaches nothing.
        await tester.tap(find.text(_initializeButton));
        await tester.pump();
        expect(controller.calls, <String>['initialize(false)']);

        gate.complete();
        await tester.pumpAndSettle();

        expect(find.text(_visible), findsOneWidget);
        expect(_isEnabled(tester, _initializeButton), isFalse);
        expect(_isEnabled(tester, _showButton), isTrue);
        expect(_isEnabled(tester, _hideButton), isTrue);
      });

      testWidgets('ignores the result when disposed before it completes', (
        tester,
      ) async {
        final gate = Completer<void>();
        controller.gate = gate;
        await _pumpDemo(tester, controller);

        await tester.tap(find.text(_initializeButton));
        await tester.pump();
        await tester.pumpWidget(const SizedBox.shrink());

        gate.complete();
        await tester.pump();

        expect(controller.isInitialized(), isTrue);
        expect(tester.takeException(), isNull);
      });
    });
  });
}
