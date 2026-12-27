// packages/datetime_popover_pickers/test/src/fat_picker/fat_picker_test.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/wheel_tester.dart';

void main() {
  const dayWheel = 0;
  const monthWheel = 1;
  const yearWheel = 2;
  const hourWheel = 3;
  const minuteWheel = 4;
  const secondWheel = 5;
  const periodWheelWithSeconds = 6;
  const periodWheelWithoutSeconds = 5;

  const pm = 1;

  group('FatPicker', () {
    group('construction', () {
      test('leaves the optional values unset', () {
        final picker = FatPicker(
          size: PickerSize.medium,
          showSeconds: true,
          onDateTimeChanged: (_) {},
        );

        expect(picker.initialDateTime, isNull);
        expect(picker.minimumYear, isNull);
        expect(picker.maximumYear, isNull);
        expect(picker.textStyle, isNull);
      });
    });

    group('layout', () {
      testWidgets('composes a DatePicker and a TimePicker', (tester) async {
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: (_) {},
          ),
        );

        expect(find.byType(DatePicker), findsOneWidget);
        expect(find.byType(TimePicker), findsOneWidget);
        expect(tester.wheelCount, 7);
      });

      testWidgets('drops the second wheel when seconds are hidden', (
        tester,
      ) async {
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: (_) {},
          ),
        );

        expect(tester.wheelCount, 6);
        expect(
          tester.widget<TimePicker>(find.byType(TimePicker)).showSeconds,
          isFalse,
        );
      });

      for (final size in [PickerSize.extraSmall, PickerSize.medium]) {
        testWidgets('${size.name} separates the groups by its groupSpacing', (
          tester,
        ) async {
          await tester.pumpPicker(
            FatPicker(
              size: size,
              showSeconds: true,
              initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
              onDateTimeChanged: (_) {},
            ),
          );

          final dateRight = tester.getTopRight(find.byType(DatePicker)).dx;
          final timeLeft = tester.getTopLeft(find.byType(TimePicker)).dx;

          expect(timeLeft - dateRight, moreOrLessEquals(size.groupSpacing));
        });

        testWidgets('${size.name} is shared by both groups', (tester) async {
          await tester.pumpPicker(
            FatPicker(
              size: size,
              showSeconds: true,
              initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
              onDateTimeChanged: (_) {},
            ),
          );

          expect(tester.widget<DatePicker>(find.byType(DatePicker)).size, size);
          expect(tester.widget<TimePicker>(find.byType(TimePicker)).size, size);
          expect(tester.getSize(find.byType(FatPicker)).height, size.height);
        });
      }

      testWidgets('is as wide as both groups plus the spacing', (tester) async {
        const size = PickerSize.medium;

        await tester.pumpPicker(
          FatPicker(
            size: size,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: (_) {},
          ),
        );

        final dateWidth = tester.getSize(find.byType(DatePicker)).width;
        final timeWidth = tester.getSize(find.byType(TimePicker)).width;

        expect(
          tester.getSize(find.byType(FatPicker)).width,
          moreOrLessEquals(dateWidth + size.groupSpacing + timeWidth),
        );
      });
    });

    group('initial selection', () {
      testWidgets('positions every wheel on the initial date-time', (
        tester,
      ) async {
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: (_) {},
          ),
        );

        expect(tester.wheel(dayWheel).selectedItem, 14);
        expect(tester.wheel(monthWheel).selectedItem, 2);
        expect(
          tester.wheel(yearWheel).selectedItem,
          2024 - DatePicker.defaultMinimumYear,
        );
        expect(tester.wheel(hourWheel).selectedItem, 0);
        expect(tester.wheel(minuteWheel).selectedItem, 45);
        expect(tester.wheel(secondWheel).selectedItem, 30);
        expect(tester.wheel(periodWheelWithSeconds).selectedItem, pm);
      });

      testWidgets('falls back to now when no initial value is given', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        final before = DateTime.now();
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: false,
            onDateTimeChanged: emitted.add,
          ),
        );
        final after = DateTime.now();

        final minute = tester.wheel(minuteWheel).selectedItem;
        await tester.spinWheel(minuteWheel, (minute + 1) % 60);

        expect(minute, anyOf(before.minute, after.minute));
        expect(emitted.single.minute, (minute + 1) % 60);
        expect(emitted.single.second, 0);
      });
    });

    group('year range', () {
      testWidgets('uses the DatePicker defaults when none is given', (
        tester,
      ) async {
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: (_) {},
          ),
        );

        final datePicker = tester.widget<DatePicker>(find.byType(DatePicker));

        expect(datePicker.minimumYear, DatePicker.defaultMinimumYear);
        expect(datePicker.maximumYear, DatePicker.defaultMaximumYear);
      });

      testWidgets('passes a custom range to the year wheel', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            minimumYear: 2000,
            maximumYear: 2030,
            onDateTimeChanged: emitted.add,
          ),
        );

        expect(tester.wheel(yearWheel).selectedItem, 24);

        await tester.spinWheel(yearWheel, 30);

        expect(emitted, [DateTime(2030, 3, 15, 13, 45, 30)]);
      });
    });

    group('wheel changes', () {
      testWidgets('merges a date change with the current time', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(dayWheel, 19);

        expect(emitted, [DateTime(2024, 3, 20, 13, 45, 30)]);
      });

      testWidgets('merges a time change with the current date', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(hourWheel, 1);

        expect(emitted, [DateTime(2024, 3, 15, 14, 45, 30)]);
      });

      testWidgets('keeps earlier date changes when the time changes', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(dayWheel, 19);
        await tester.spinWheel(monthWheel, 11);
        await tester.spinWheel(minuteWheel, 0);
        await tester.spinWheel(secondWheel, 59);

        expect(emitted, [
          DateTime(2024, 3, 20, 13, 45, 30),
          DateTime(2024, 12, 20, 13, 45, 30),
          DateTime(2024, 12, 20, 13, 0, 30),
          DateTime(2024, 12, 20, 13, 0, 59),
        ]);
      });

      testWidgets('keeps earlier time changes when the date changes', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialDateTime: DateTime(2024, 3, 15, 9, 45, 30),
            onDateTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(periodWheelWithSeconds, pm);
        await tester.spinWheel(dayWheel, 0);

        expect(emitted, [
          DateTime(2024, 3, 15, 21, 45, 30),
          DateTime(2024, 3, 1, 21, 45, 30),
        ]);
      });
    });

    group('hidden seconds', () {
      testWidgets('emit second 0 on a date change', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialDateTime: DateTime(2024, 3, 15, 13, 45, 30),
            onDateTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(dayWheel, 19);

        expect(emitted, [DateTime(2024, 3, 20, 13, 45)]);
      });

      testWidgets('emit second 0 on a time change', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialDateTime: DateTime(2024, 3, 15, 9, 45, 30),
            onDateTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(periodWheelWithoutSeconds, pm);

        expect(emitted, [DateTime(2024, 3, 15, 21, 45)]);
      });
    });

    group('text style', () {
      testWidgets('passes textStyle to both groups', (tester) async {
        const color = Color(0xFF112233);

        await tester.pumpPicker(
          FatPicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialDateTime: DateTime(2024, 3, 15, 13, 45),
            textStyle: const TextStyle(color: color, fontSize: 99),
            onDateTimeChanged: (_) {},
          ),
        );

        final monthStyle = tester.labelStyle('Mar');
        final periodStyle = tester.labelStyle('PM');

        expect(monthStyle.color, color);
        expect(periodStyle.color, color);
        expect(monthStyle.fontSize, PickerSize.medium.fontSize);
        expect(periodStyle.fontSize, PickerSize.medium.fontSize);
      });
    });
  });
}
