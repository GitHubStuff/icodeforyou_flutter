// packages/datetime_popover_pickers/test/src/date/date_picker_test.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart';
import 'package:datetime_popover_pickers/src/date/date_picker.dart'
    show DateLabelFormatter;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/wheel_tester.dart';

void main() {
  const dayWheel = 0;
  const monthWheel = 1;
  const yearWheel = 2;

  int yearItem(int year) => year - DatePicker.defaultMinimumYear;

  group('DatePicker', () {
    group('construction', () {
      test('exposes the default year range', () {
        expect(DatePicker.defaultMinimumYear, 1800);
        expect(DatePicker.defaultMaximumYear, 2100);
      });

      test('defaults to the small size and the default year range', () {
        final picker = DatePicker(onDateChanged: (_) {});

        expect(picker.size, PickerSize.small);
        expect(picker.minimumYear, DatePicker.defaultMinimumYear);
        expect(picker.maximumYear, DatePicker.defaultMaximumYear);
        expect(picker.initialDate, isNull);
        expect(picker.textStyle, isNull);
      });

      test('accepts a single-year range', () {
        expect(
          () => DatePicker(
            minimumYear: 2024,
            maximumYear: 2024,
            onDateChanged: (_) {},
          ),
          returnsNormally,
        );
      });

      test('asserts that minimumYear does not exceed maximumYear', () {
        expect(
          () => DatePicker(
            minimumYear: 2025,
            maximumYear: 2024,
            onDateChanged: (_) {},
          ),
          throwsAssertionError,
        );
      });
    });

    group('layout', () {
      testWidgets('shows day, month and year wheels', (tester) async {
        await tester.pumpPicker(
          DatePicker(initialDate: DateTime(2024, 6, 15), onDateChanged: (_) {}),
        );

        expect(tester.wheelCount, 3);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('Jun'), findsOneWidget);
        expect(find.text('2024'), findsOneWidget);
      });

      testWidgets('shares one selection overlay across the wheels', (
        tester,
      ) async {
        await tester.pumpPicker(
          DatePicker(initialDate: DateTime(2024, 6, 15), onDateChanged: (_) {}),
        );

        expect(
          find.byType(CupertinoPickerDefaultSelectionOverlay),
          findsOneWidget,
        );
      });

      testWidgets('uses the small size when none is given', (tester) async {
        await tester.pumpPicker(
          DatePicker(initialDate: DateTime(2024, 6, 15), onDateChanged: (_) {}),
        );

        expect(
          tester.getSize(find.byType(DatePicker)).height,
          PickerSize.small.height,
        );
      });

      for (final size in PickerSize.values) {
        testWidgets('${size.name} sets the height and row extent', (
          tester,
        ) async {
          await tester.pumpPicker(
            DatePicker(
              size: size,
              initialDate: DateTime(2024, 6, 15),
              onDateChanged: (_) {},
            ),
          );

          expect(tester.getSize(find.byType(DatePicker)).height, size.height);
          expect(
            tester
                .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
                .map((picker) => picker.itemExtent),
            everyElement(size.itemExtent),
          );
        });
      }

      testWidgets('is exactly as wide as its three columns', (tester) async {
        await tester.pumpPicker(
          DatePicker(initialDate: DateTime(2024, 6, 15), onDateChanged: (_) {}),
        );

        final columnsWidth = tester
            .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
            .map((picker) => tester.getSize(find.byWidget(picker)).width)
            .reduce((total, width) => total + width);

        expect(
          tester.getSize(find.byType(DatePicker)).width,
          moreOrLessEquals(columnsWidth),
        );
      });
    });

    group('initial selection', () {
      testWidgets('positions every wheel on the initial date', (tester) async {
        await tester.pumpPicker(
          DatePicker(initialDate: DateTime(2024, 6, 15), onDateChanged: (_) {}),
        );

        expect(tester.wheel(dayWheel).selectedItem, 14);
        expect(tester.wheel(monthWheel).selectedItem, 5);
        expect(tester.wheel(yearWheel).selectedItem, yearItem(2024));
      });

      testWidgets('falls back to today when no initial date is given', (
        tester,
      ) async {
        final before = DateTime.now();
        await tester.pumpPicker(DatePicker(onDateChanged: (_) {}));
        final after = DateTime.now();

        expect(
          tester.wheel(yearWheel).selectedItem,
          inInclusiveRange(yearItem(before.year), yearItem(after.year)),
        );
      });

      testWidgets('clamps a year below the range to minimumYear', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(1700, 6, 15),
            onDateChanged: emitted.add,
          ),
        );

        expect(tester.wheel(yearWheel).selectedItem, 0);

        await tester.spinWheel(dayWheel, 0);

        expect(emitted, [DateTime(1800, 6)]);
      });

      testWidgets('clamps a year above the range to maximumYear', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2500, 6, 15),
            onDateChanged: emitted.add,
          ),
        );

        expect(tester.wheel(yearWheel).selectedItem, yearItem(2100));

        await tester.spinWheel(dayWheel, 0);

        expect(emitted, [DateTime(2100, 6)]);
      });

      testWidgets('offsets the year wheel by a custom minimumYear', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2005, 6, 15),
            minimumYear: 2000,
            maximumYear: 2010,
            onDateChanged: emitted.add,
          ),
        );

        expect(tester.wheel(yearWheel).selectedItem, 5);

        await tester.spinWheel(yearWheel, 10);

        expect(emitted, [DateTime(2010, 6, 15)]);
        expect(find.text('2010'), findsOneWidget);
        expect(find.text('2011'), findsNothing);
      });
    });

    group('wheel changes', () {
      testWidgets('emits the new day', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 6, 15),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(dayWheel, 19);

        expect(emitted, [DateTime(2024, 6, 20)]);
      });

      testWidgets('emits the new month without moving a valid day', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 1, 15),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(monthWheel, 1);

        expect(emitted, [DateTime(2024, 2, 15)]);
        expect(tester.wheel(dayWheel).selectedItem, 14);
      });

      testWidgets('emits the new year without moving a valid day', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 6, 15),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(yearWheel, yearItem(2030));

        expect(emitted, [DateTime(2030, 6, 15)]);
        expect(tester.wheel(dayWheel).selectedItem, 14);
      });

      testWidgets('preserves the time of day of the initial date', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 3, 15, 13, 45, 30),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(dayWheel, 19);
        await tester.spinWheel(monthWheel, 3);
        await tester.spinWheel(yearWheel, yearItem(2025));

        expect(emitted, [
          DateTime(2024, 3, 20, 13, 45, 30),
          DateTime(2024, 4, 20, 13, 45, 30),
          DateTime(2025, 4, 20, 13, 45, 30),
        ]);
      });

      testWidgets('accumulates changes across all three wheels', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 6, 15),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(yearWheel, yearItem(1999));
        await tester.spinWheel(monthWheel, 11);
        await tester.spinWheel(dayWheel, 30);

        expect(emitted.last, DateTime(1999, 12, 31));
      });
    });

    group('invalid days', () {
      testWidgets('greys out the days past the end of the month', (
        tester,
      ) async {
        await tester.pumpPicker(
          DatePicker(initialDate: DateTime(2024, 2, 29), onDateChanged: (_) {}),
        );

        expect(tester.labelStyle('30').color, CupertinoColors.inactiveGray);
        expect(
          tester.labelStyle('29').color,
          isNot(CupertinoColors.inactiveGray),
        );
      });

      testWidgets('emits the clamped day as soon as the month shortens', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 1, 31),
            onDateChanged: emitted.add,
          ),
        );

        tester.wheel(monthWheel).jumpToItem(1);

        expect(emitted, [DateTime(2024, 2, 29)]);

        await tester.pumpAndSettle();
      });

      testWidgets('snaps the day wheel back when the month shortens', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 1, 31),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(monthWheel, 1);

        expect(tester.wheel(dayWheel).selectedItem, 28);
        expect(emitted, everyElement(DateTime(2024, 2, 29)));
      });

      testWidgets('snaps the day wheel back when the year stops being leap', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 2, 29),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(yearWheel, yearItem(2023));

        expect(tester.wheel(dayWheel).selectedItem, 27);
        expect(emitted, everyElement(DateTime(2023, 2, 28)));
      });

      testWidgets('keeps the snapped day for later changes', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 1, 31),
            onDateChanged: emitted.add,
          ),
        );

        await tester.spinWheel(monthWheel, 1);
        await tester.spinWheel(monthWheel, 2);

        expect(emitted.last, DateTime(2024, 3, 29));
      });

      testWidgets('skips the snap when removed before the next frame', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          DatePicker(
            initialDate: DateTime(2024, 1, 31),
            onDateChanged: emitted.add,
          ),
        );

        tester.wheel(monthWheel).jumpToItem(1);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        expect(emitted, [DateTime(2024, 2, 29)]);
        expect(tester.takeException(), isNull);
      });
    });

    group('text style', () {
      testWidgets('takes the font size from the size preset', (tester) async {
        await tester.pumpPicker(
          DatePicker(
            size: PickerSize.large,
            initialDate: DateTime(2024, 6, 15),
            onDateChanged: (_) {},
          ),
        );

        expect(tester.labelStyle('15').fontSize, PickerSize.large.fontSize);
        expect(tester.labelStyle('Jun').fontSize, PickerSize.large.fontSize);
        expect(tester.labelStyle('2024').fontSize, PickerSize.large.fontSize);
      });

      testWidgets('applies textStyle but never its font size', (tester) async {
        const color = Color(0xFF112233);

        await tester.pumpPicker(
          DatePicker(
            size: PickerSize.large,
            initialDate: DateTime(2024, 6, 15),
            textStyle: const TextStyle(
              color: color,
              fontSize: 99,
              fontWeight: FontWeight.w700,
            ),
            onDateChanged: (_) {},
          ),
        );

        final style = tester.labelStyle('Jun');

        expect(style.color, color);
        expect(style.fontWeight, FontWeight.w700);
        expect(style.fontSize, PickerSize.large.fontSize);
      });
    });

    group('dark mode', () {
      final dark = CupertinoColors.label.darkColor.toARGB32();
      final light = CupertinoColors.label.color.toARGB32();

      DatePicker picker({TextStyle? textStyle}) => DatePicker(
        initialDate: DateTime(2024, 2, 29),
        textStyle: textStyle,
        onDateChanged: (_) {},
      );

      testWidgets('uses light labels under a dark theme', (tester) async {
        await tester.pumpPicker(picker(), brightness: Brightness.dark);

        expect(tester.labelColor('29'), dark);
        expect(tester.labelColor('Feb'), dark);
        expect(tester.labelColor('2024'), dark);
      });

      testWidgets('greys out invalid days in the dark shade', (tester) async {
        await tester.pumpPicker(picker(), brightness: Brightness.dark);

        expect(
          tester.labelColor('30'),
          CupertinoColors.inactiveGray.darkColor.toARGB32(),
        );
      });

      testWidgets('stays readable on a dark surface in a light app', (
        tester,
      ) async {
        await tester.pumpOnSurface(
          picker(),
          textColor: const Color(0xFFFFFFFF),
          system: Brightness.dark,
          appTheme: Brightness.light,
        );

        expect(tester.labelColor('29'), dark);
        expect(tester.labelColor('Feb'), dark);
        expect(tester.labelColor('2024'), dark);
      });

      testWidgets('stays readable on a light surface in a dark system', (
        tester,
      ) async {
        await tester.pumpOnSurface(
          picker(),
          textColor: const Color(0xFF000000),
          system: Brightness.dark,
        );

        expect(tester.labelColor('29'), light);
        expect(tester.labelColor('Feb'), light);
        expect(tester.labelColor('2024'), light);
      });

      testWidgets('keeps the wheel positions when the surface changes', (
        tester,
      ) async {
        await tester.pumpOnSurface(
          picker(),
          textColor: const Color(0xFF000000),
          system: Brightness.dark,
        );
        await tester.spinWheel(dayWheel, 9);

        await tester.pumpOnSurface(
          picker(),
          textColor: const Color(0xFFFFFFFF),
          system: Brightness.dark,
        );

        expect(tester.wheel(dayWheel).selectedItem, 9);
        expect(tester.labelColor('10'), dark);
      });
    });
  });

  group('DateLabelFormatter', () {
    // Constructed at runtime (not const) so the constructor is executed
    // and recorded by coverage.
    // ignore: prefer_const_constructors
    final formatter = DateLabelFormatter();

    test('formats day, abbreviated month and four-digit year', () {
      expect(formatter.format(DateTime(2024, 12, 21)), '21 Dec 2024');
    });

    test('does not pad a single-digit day', () {
      expect(formatter.format(DateTime(2024, 1, 5)), '5 Jan 2024');
    });

    test('ignores the time of day', () {
      expect(
        formatter.format(DateTime(2024, 12, 21, 23, 59, 59)),
        '21 Dec 2024',
      );
    });
  });
}
