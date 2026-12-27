// packages/sincewhen_screens/test/src/widgets/event_timestamp_row_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_screens/sincewhen_screens.dart'
    show EventTimestampPickerSheet, EventTimestampRow, TimestampDisplay;
import 'package:sincewhen_screens/src/util/sincewhen_mini_constants.dart'
    show SinceWhenMiniDimensions;

/// Records every call made to the row's two callbacks.
class _CallbackSpy {
  final List<DateTime> selected = <DateTime>[];
  int cleared = 0;

  void onEventSelected(DateTime dateTime) => selected.add(dateTime);

  void onEventCleared() => cleared++;
}

/// Pumps the row under test and drives its picker sheet.
extension _RowTester on WidgetTester {
  /// Pumps an [EventTimestampRow] wired to [spy] inside a minimal app.
  Future<void> pumpRow({
    required _CallbackSpy spy,
    int? eventTimestamp,
    DateTime Function() now = DateTime.now,
  }) {
    return pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EventTimestampRow(
            eventTimestamp: eventTimestamp,
            onEventSelected: spy.onEventSelected,
            onEventCleared: spy.onEventCleared,
            now: now,
          ),
        ),
      ),
    );
  }

  /// Taps the field's value text, which sits inside the field's ink well
  /// and outside the clear affordance, then lets the sheet settle.
  Future<void> openPicker(int? eventTimestamp) async {
    await tap(find.text(TimestampDisplay.formatOrPlaceholder(eventTimestamp)));
    await pumpAndSettle();
  }

  /// The sheet currently presented by the row.
  EventTimestampPickerSheet get sheet => widget<EventTimestampPickerSheet>(
    find.byType(EventTimestampPickerSheet),
  );

  /// The decorator that draws the field.
  InputDecorator get decorator =>
      widget<InputDecorator>(find.byType(InputDecorator));
}

void main() {
  final eventDateTime = DateTime(2024, 3, 15, 13, 45);
  final eventTimestamp = eventDateTime.microsecondsSinceEpoch;
  final fixedNow = DateTime(2026, 7, 14, 18, 27);

  late _CallbackSpy spy;

  setUp(() => spy = _CallbackSpy());

  group('EventTimestampRow', () {
    group('construction', () {
      test('keeps the data and callbacks it is given', () {
        DateTime clock() => fixedNow;

        final row = EventTimestampRow(
          eventTimestamp: eventTimestamp,
          onEventSelected: spy.onEventSelected,
          onEventCleared: spy.onEventCleared,
          now: clock,
        );

        expect(row.eventTimestamp, eventTimestamp);
        expect(row.onEventSelected, spy.onEventSelected);
        expect(row.onEventCleared, spy.onEventCleared);
        expect(row.now, clock);
      });

      test('defaults the clock to DateTime.now', () {
        final row = EventTimestampRow(
          eventTimestamp: null,
          onEventSelected: spy.onEventSelected,
          onEventCleared: spy.onEventCleared,
        );

        expect(row.now, DateTime.now);
      });
    });

    group('layout', () {
      testWidgets('shows the label and the placeholder without a value', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy);

        expect(find.text(EventTimestampRow.fieldLabel), findsOneWidget);
        expect(find.text(TimestampDisplay.noValue), findsOneWidget);
        expect(tester.decorator.isEmpty, isTrue);
      });

      testWidgets('shows the formatted instant when a value is present', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy, eventTimestamp: eventTimestamp);

        expect(find.text(EventTimestampRow.fieldLabel), findsOneWidget);
        expect(
          find.text(TimestampDisplay.format(eventTimestamp)),
          findsOneWidget,
        );
        expect(find.text(TimestampDisplay.noValue), findsNothing);
        expect(tester.decorator.isEmpty, isFalse);
      });

      testWidgets('renders the value in the bodyLarge text style', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy, eventTimestamp: eventTimestamp);

        final valueFinder = find.text(TimestampDisplay.format(eventTimestamp));
        final theme = Theme.of(tester.element(valueFinder));

        expect(
          tester.widget<Text>(valueFinder).style,
          theme.textTheme.bodyLarge,
        );
      });

      testWidgets('decorates the field from the theme and the dimensions', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy);

        final theme = Theme.of(tester.element(find.byType(InputDecorator)));
        final borderRadius = BorderRadius.circular(
          SinceWhenMiniDimensions.eventFieldBorderRadius,
        );
        final decoration = tester.decorator.decoration;

        expect(decoration.labelText, EventTimestampRow.fieldLabel);
        expect(
          decoration.floatingLabelBehavior,
          FloatingLabelBehavior.always,
        );
        expect(decoration.filled, isTrue);
        expect(decoration.fillColor, theme.colorScheme.surface);
        expect(
          decoration.enabledBorder,
          OutlineInputBorder(
            borderSide: BorderSide(color: theme.colorScheme.outline),
            borderRadius: borderRadius,
          ),
        );
        expect(
          decoration.focusedBorder,
          OutlineInputBorder(
            borderSide: BorderSide(
              color: theme.colorScheme.outline,
              width: EventTimestampRow.focusedBorderWidth,
            ),
            borderRadius: borderRadius,
          ),
        );
        expect(
          decoration.contentPadding,
          const EdgeInsets.symmetric(
            vertical: SinceWhenMiniDimensions.eventFieldVerticalPadding,
            horizontal: SinceWhenMiniDimensions.eventFieldHorizontalPadding,
          ),
        );
      });

      testWidgets('rounds the ink well to match the field border', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy);

        final inkWell = tester.widget<InkWell>(
          find
              .descendant(
                of: find.byType(EventTimestampRow),
                matching: find.byType(InkWell),
              )
              .first,
        );

        expect(
          inkWell.borderRadius,
          BorderRadius.circular(
            SinceWhenMiniDimensions.eventFieldBorderRadius,
          ),
        );
      });
    });

    group('clear affordance', () {
      testWidgets('is absent without a value', (tester) async {
        await tester.pumpRow(spy: spy);

        expect(tester.decorator.decoration.suffixIcon, isNull);
        expect(find.byIcon(Icons.clear), findsNothing);
        expect(find.byTooltip(EventTimestampRow.clearTooltip), findsNothing);
      });

      testWidgets('is present and labelled when a value is present', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy, eventTimestamp: eventTimestamp);

        expect(find.widgetWithIcon(IconButton, Icons.clear), findsOneWidget);
        expect(
          find.byTooltip(EventTimestampRow.clearTooltip),
          findsOneWidget,
        );
      });

      testWidgets('reports onEventCleared and nothing else when pressed', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy, eventTimestamp: eventTimestamp);

        await tester.tap(find.byIcon(Icons.clear));
        await tester.pumpAndSettle();

        expect(spy.cleared, 1);
        expect(spy.selected, isEmpty);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });
    });

    group('opening the picker', () {
      testWidgets('seeds the sheet from the clock when there is no value', (
        tester,
      ) async {
        var clockReads = 0;

        await tester.pumpRow(
          spy: spy,
          now: () {
            clockReads++;
            return fixedNow;
          },
        );
        await tester.openPicker(null);

        expect(find.byType(EventTimestampPickerSheet), findsOneWidget);
        expect(tester.sheet.initialDateTime, fixedNow);
        expect(clockReads, 1);
        expect(spy.selected, isEmpty);
        expect(spy.cleared, 0);
      });

      testWidgets('seeds the sheet from the value and leaves the clock alone', (
        tester,
      ) async {
        var clockReads = 0;

        await tester.pumpRow(
          spy: spy,
          eventTimestamp: eventTimestamp,
          now: () {
            clockReads++;
            return fixedNow;
          },
        );
        await tester.openPicker(eventTimestamp);

        expect(find.byType(EventTimestampPickerSheet), findsOneWidget);
        expect(tester.sheet.initialDateTime, eventDateTime);
        expect(clockReads, 0);
      });
    });

    group('confirming the picker', () {
      testWidgets('Done reports the clock seed through onEventSelected', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy, now: () => fixedNow);
        await tester.openPicker(null);

        await tester.tap(find.text(EventTimestampPickerSheet.doneLabel));
        await tester.pumpAndSettle();

        expect(spy.selected, [fixedNow]);
        expect(spy.cleared, 0);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });

      testWidgets('Done reports the existing value through onEventSelected', (
        tester,
      ) async {
        await tester.pumpRow(spy: spy, eventTimestamp: eventTimestamp);
        await tester.openPicker(eventTimestamp);

        await tester.tap(find.text(EventTimestampPickerSheet.doneLabel));
        await tester.pumpAndSettle();

        expect(spy.selected, [eventDateTime]);
        expect(spy.cleared, 0);
      });
    });

    group('dismissing the picker', () {
      testWidgets('Cancel reports nothing', (tester) async {
        await tester.pumpRow(spy: spy, eventTimestamp: eventTimestamp);
        await tester.openPicker(eventTimestamp);

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();

        expect(spy.selected, isEmpty);
        expect(spy.cleared, 0);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });

      testWidgets('a barrier tap reports nothing', (tester) async {
        await tester.pumpRow(spy: spy, now: () => fixedNow);
        await tester.openPicker(null);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(spy.selected, isEmpty);
        expect(spy.cleared, 0);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });
    });
  });
}
