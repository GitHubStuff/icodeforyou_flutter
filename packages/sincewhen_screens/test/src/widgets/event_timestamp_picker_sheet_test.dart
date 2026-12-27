// packages/sincewhen_screens/test/src/widgets/event_timestamp_picker_sheet_test.dart

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPicker;
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart'
    show FatPicker, PickerSize;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_screens/src/widgets/event_timestamp_picker_sheet.dart';

/// Drives the host screen and the wheels of the sheet under test.
extension _SheetTester on WidgetTester {
  /// Pumps an empty host screen and returns a context below its navigator.
  Future<BuildContext> pumpHost() async {
    await pumpWidget(const MaterialApp(home: Scaffold()));
    return element(find.byType(Scaffold));
  }

  /// Moves the wheel at [column], counted from the leading edge, to [item]
  /// and lets every animation settle.
  Future<void> spinWheel(int column, int item) async {
    widgetList<CupertinoPicker>(
      find.byType(CupertinoPicker),
    ).elementAt(column).scrollController!.jumpToItem(item);
    await pumpAndSettle();
  }
}

void main() {
  const dayWheel = 0;
  const minuteWheel = 4;

  final initial = DateTime(2024, 3, 15, 13, 45);

  group('EventTimestampPickerSheet', () {
    group('construction', () {
      test('keeps the initial instant', () {
        final sheet = EventTimestampPickerSheet(initialDateTime: initial);

        expect(sheet.initialDateTime, initial);
      });
    });

    group('layout', () {
      testWidgets('shows the Cancel and Done affordances', (tester) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        expect(find.byType(EventTimestampPickerSheet), findsOneWidget);
        expect(
          find.widgetWithText(
            TextButton,
            EventTimestampPickerSheet.cancelLabel,
          ),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextButton, EventTimestampPickerSheet.doneLabel),
          findsOneWidget,
        );

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();
        await result;
      });

      testWidgets('configures the FatPicker from its presets', (tester) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        final pickerFinder = find.byType(FatPicker);
        final picker = tester.widget<FatPicker>(pickerFinder);
        final theme = Theme.of(tester.element(pickerFinder));

        expect(picker.size, EventTimestampPickerSheet.pickerSize);
        expect(picker.size, PickerSize.extraSmall);
        expect(picker.showSeconds, isFalse);
        expect(picker.initialDateTime, initial);
        expect(picker.textStyle?.color, theme.colorScheme.onSurface);

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();
        await result;
      });

      testWidgets('insets the picker by verticalPadding', (tester) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        final padding = tester.widget<Padding>(
          find
              .ancestor(
                of: find.byType(FatPicker),
                matching: find.byType(Padding),
              )
              .first,
        );

        expect(
          padding.padding,
          const EdgeInsets.symmetric(
            vertical: EventTimestampPickerSheet.verticalPadding,
          ),
        );

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();
        await result;
      });
    });

    group('confirming', () {
      testWidgets('Done returns the initial instant when nothing changed', (
        tester,
      ) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(EventTimestampPickerSheet.doneLabel));
        await tester.pumpAndSettle();

        expect(await result, initial);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });

      testWidgets('Done returns the instant the wheels settled on', (
        tester,
      ) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.spinWheel(dayWheel, 19);

        await tester.tap(find.text(EventTimestampPickerSheet.doneLabel));
        await tester.pumpAndSettle();

        expect(await result, DateTime(2024, 3, 20, 13, 45));
      });

      testWidgets('Done returns the last of several wheel changes', (
        tester,
      ) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.spinWheel(dayWheel, 19);
        await tester.spinWheel(minuteWheel, 30);

        await tester.tap(find.text(EventTimestampPickerSheet.doneLabel));
        await tester.pumpAndSettle();

        expect(await result, DateTime(2024, 3, 20, 13, 30));
      });

      testWidgets('holds wheel changes without closing the sheet', (
        tester,
      ) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.spinWheel(dayWheel, 19);

        expect(find.byType(EventTimestampPickerSheet), findsOneWidget);

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();
        await result;
      });
    });

    group('dismissing', () {
      testWidgets('Cancel returns null', (tester) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();

        expect(await result, isNull);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });

      testWidgets('Cancel discards a pending wheel change', (tester) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.spinWheel(dayWheel, 19);

        await tester.tap(find.text(EventTimestampPickerSheet.cancelLabel));
        await tester.pumpAndSettle();

        expect(await result, isNull);
      });

      testWidgets('a barrier tap returns null', (tester) async {
        final context = await tester.pumpHost();

        final result = EventTimestampPickerSheet.show(
          context,
          initialDateTime: initial,
        );
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(await result, isNull);
        expect(find.byType(EventTimestampPickerSheet), findsNothing);
      });
    });
  });
}
