// packages/length_colored_border_field/test/src/length_colored_border_field_test.dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Imported through the barrel, so the test fails if it stops exporting a type
// that a caller needs.
import 'package:length_colored_border_field/length_colored_border_field.dart'
    show ColorPoint, ColorPointRamp, LengthColoredBorderField;
import 'package:material_ui/material_ui.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
const _green = Color(0xFF00FF00);

/// red for length < 3, blue for length >= 3.
ColorPointRamp _redBlueRamp() => ColorPointRamp(const [
  ColorPoint(point: 0, color: _red),
  ColorPoint(point: 3, color: _blue),
]);

/// green for length < 3, blue for length >= 3 (differs from red/blue at len 0).
ColorPointRamp _greenBlueRamp() => ColorPointRamp(const [
  ColorPoint(point: 0, color: _green),
  ColorPoint(point: 3, color: _blue),
]);

/// green at length 0 (same as green/blue at len 0) but a different shape.
ColorPointRamp _greenRedRamp() => ColorPointRamp(const [
  ColorPoint(point: 0, color: _green),
  ColorPoint(point: 2, color: _red),
]);

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

TextField _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

Color _enabledBorderColor(WidgetTester tester) {
  final border =
      _field(tester).decoration!.enabledBorder! as OutlineInputBorder;
  return border.borderSide.color;
}

void main() {
  group('LengthColoredBorderField', () {
    group('without maxLength', () {
      testWidgets(
        'renders a bare field with no counter and owns its controller',
        (tester) async {
          await tester.pumpWidget(
            _app(LengthColoredBorderField(ramp: _redBlueRamp())),
          );

          expect(find.byType(TextField), findsOneWidget);
          expect(find.textContaining('/'), findsNothing);

          final field = _field(tester);
          expect(field.maxLength, isNull);
          expect(field.inputFormatters, isNull);
          expect(_enabledBorderColor(tester), _red); // length 0

          // buildCounter is wired to the hidden (null) counter.
          final context = tester.element(find.byType(TextField));
          expect(
            field.buildCounter!(
              context,
              currentLength: 0,
              maxLength: null,
              isFocused: false,
            ),
            isNull,
          );

          // Removing the field disposes the self-owned controller cleanly; a
          // leak would surface as an exception.
          await tester.pumpWidget(const SizedBox.shrink());
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('recolors the border as text length crosses a threshold', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp())),
        );
        expect(_enabledBorderColor(tester), _red);

        await tester.enterText(find.byType(TextField), 'ab'); // length 2
        await tester.pump();
        expect(_enabledBorderColor(tester), _red);

        await tester.enterText(find.byType(TextField), 'abc'); // length 3
        await tester.pump();
        expect(_enabledBorderColor(tester), _blue);
      });
    });

    group('with maxLength', () {
      testWidgets(
        'renders the counter pill and forwards a limiting formatter',
        (tester) async {
          await tester.pumpWidget(
            _app(LengthColoredBorderField(ramp: _redBlueRamp(), maxLength: 5)),
          );

          expect(find.text('0/5'), findsOneWidget);

          final field = _field(tester);
          expect(field.maxLength, 5);
          final limiter = field.inputFormatters!
              .whereType<LengthLimitingTextInputFormatter>()
              .single;
          expect(limiter.maxLength, 5);
        },
      );

      testWidgets('hard-caps input at maxLength and updates the counter', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp(), maxLength: 5)),
        );

        await tester.enterText(find.byType(TextField), 'abcdefgh'); // 8 chars
        await tester.pump();

        expect(_field(tester).controller!.text.length, 5);
        expect(find.text('5/5'), findsOneWidget);
        expect(_enabledBorderColor(tester), _blue); // length 5 >= 3
      });

      testWidgets('counts user-perceived characters, not UTF-16 units', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp(), maxLength: 5)),
        );

        await tester.enterText(find.byType(TextField), '👍👍'); // 4 units
        await tester.pump();

        expect(find.text('2/5'), findsOneWidget);
        expect(_enabledBorderColor(tester), _red); // length 2 < 3
      });

      test('asserts when maxLength is not greater than zero', () {
        for (final maxLength in [0, -1]) {
          expect(
            () => LengthColoredBorderField(
              ramp: _redBlueRamp(),
              maxLength: maxLength,
            ),
            throwsAssertionError,
          );
        }
      });
    });

    group('controller ownership', () {
      testWidgets('does not dispose a caller-owned controller', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _app(
            LengthColoredBorderField(
              ramp: _redBlueRamp(),
              controller: controller,
              maxLength: 5,
            ),
          ),
        );

        await tester.enterText(find.byType(TextField), 'ab'); // length 2
        await tester.pump();
        expect(find.text('2/5'), findsOneWidget);

        // Selection-only change notifies the listener but alters neither length
        // nor color, so the guard short-circuits and the count holds.
        controller.selection = const TextSelection.collapsed(offset: 1);
        await tester.pump();
        expect(find.text('2/5'), findsOneWidget);

        // Removing the widget must NOT dispose the caller's controller.
        await tester.pumpWidget(const SizedBox.shrink());
        expect(() => controller.text = 'still alive', returnsNormally);
      });
    });

    group('didUpdateWidget', () {
      testWidgets('switches to a new caller-owned controller', (tester) async {
        final first = TextEditingController(text: 'a');
        final second = TextEditingController(text: 'abcd');
        addTearDown(first.dispose);
        addTearDown(second.dispose);

        Widget field(TextEditingController controller) => _app(
          LengthColoredBorderField(
            ramp: _redBlueRamp(),
            controller: controller,
            maxLength: 5,
          ),
        );

        await tester.pumpWidget(field(first));
        expect(find.text('1/5'), findsOneWidget);

        await tester.pumpWidget(field(second));
        expect(_field(tester).controller, same(second));
        expect(find.text('4/5'), findsOneWidget);
        expect(_enabledBorderColor(tester), _blue);

        // The old controller no longer drives the field; the new one does.
        first.text = 'ab';
        await tester.pump();
        expect(find.text('4/5'), findsOneWidget);

        second.text = 'ab';
        await tester.pump();
        expect(find.text('2/5'), findsOneWidget);
        expect(_enabledBorderColor(tester), _red);
      });

      testWidgets('keeps the text when the caller takes its controller away, '
          'and drops its own when one is supplied', (tester) async {
        final controller = TextEditingController(text: 'abc');
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _app(
            LengthColoredBorderField(
              ramp: _redBlueRamp(),
              controller: controller,
            ),
          ),
        );
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp())),
        );

        final owned = _field(tester).controller!;
        expect(owned, isNot(same(controller)));
        expect(owned.text, 'abc');
        expect(_enabledBorderColor(tester), _blue);

        await tester.pumpWidget(
          _app(
            LengthColoredBorderField(
              ramp: _redBlueRamp(),
              controller: controller,
            ),
          ),
        );

        expect(_field(tester).controller, same(controller));
        // The widget disposed the controller that it owned.
        expect(() => owned.addListener(() {}), throwsFlutterError);
        expect(tester.takeException(), isNull);
      });

      testWidgets('keeps focus and text when maxLength is added', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp())),
        );
        await tester.enterText(find.byType(TextField), 'ab');
        final before = tester.state(find.byType(TextField));

        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp(), maxLength: 5)),
        );

        expect(tester.state(find.byType(TextField)), same(before));
        expect(find.text('ab'), findsOneWidget);
        expect(find.text('2/5'), findsOneWidget);
      });

      testWidgets('recolors when the ramp changes, holds otherwise', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _redBlueRamp())),
        );
        expect(_enabledBorderColor(tester), _red); // length 0

        // New ramp -> different color at length 0.
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _greenBlueRamp())),
        );
        expect(_enabledBorderColor(tester), _green);

        // Equal ramp (same content) + a style change -> same color.
        await tester.pumpWidget(
          _app(
            LengthColoredBorderField(
              ramp: _greenBlueRamp(),
              style: const TextStyle(fontSize: 20),
            ),
          ),
        );
        expect(_enabledBorderColor(tester), _green);

        // Different ramp but identical color at length 0 -> same color.
        await tester.pumpWidget(
          _app(LengthColoredBorderField(ramp: _greenRedRamp())),
        );
        expect(_enabledBorderColor(tester), _green);
      });
    });
  });
}
