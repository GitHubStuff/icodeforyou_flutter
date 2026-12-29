// packages/datetime_popover_pickers/test/src/time/time_picker_test.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/wheel_tester.dart';

void main() {
  const hourWheel = 0;
  const minuteWheel = 1;
  const secondWheel = 2;
  const periodWheelWithSeconds = 3;
  const periodWheelWithoutSeconds = 2;

  const am = 0;
  const pm = 1;

  group('TimePicker', () {
    group('construction', () {
      test('leaves the optional values unset', () {
        final picker = TimePicker(
          size: PickerSize.medium,
          showSeconds: true,
          onTimeChanged: (_) {},
        );

        expect(picker.initialTime, isNull);
        expect(picker.textStyle, isNull);
      });
    });

    group('layout', () {
      testWidgets('shows hour, minute, second and period wheels', (
        tester,
      ) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 45),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.wheelCount, 4);
        expect(find.text('9'), findsOneWidget);
        expect(find.text('30'), findsOneWidget);
        expect(find.text('45'), findsOneWidget);
        expect(find.text('AM'), findsOneWidget);
      });

      testWidgets('drops the second wheel when seconds are hidden', (
        tester,
      ) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialTime: DateTime(2024, 1, 1, 9, 30, 45),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.wheelCount, 3);
        expect(find.text('45'), findsNothing);
      });

      testWidgets('pads minutes to two digits but not hours', (tester) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialTime: DateTime(2024, 1, 1, 5, 5),
            onTimeChanged: (_) {},
          ),
        );

        expect(find.text('5'), findsOneWidget);
        expect(find.text('05'), findsOneWidget);
      });

      testWidgets('shares one selection overlay across the wheels', (
        tester,
      ) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 45),
            onTimeChanged: (_) {},
          ),
        );

        expect(
          find.byType(CupertinoPickerDefaultSelectionOverlay),
          findsOneWidget,
        );
      });

      for (final size in PickerSize.values) {
        testWidgets('${size.name} sets the height and row extent', (
          tester,
        ) async {
          await tester.pumpPicker(
            TimePicker(
              size: size,
              showSeconds: true,
              initialTime: DateTime(2024, 1, 1, 9, 30, 45),
              onTimeChanged: (_) {},
            ),
          );

          expect(tester.getSize(find.byType(TimePicker)).height, size.height);
          expect(
            tester
                .widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
                .map((picker) => picker.itemExtent),
            everyElement(size.itemExtent),
          );
        });
      }

      testWidgets('is narrower without the second wheel', (tester) async {
        Future<double> widthOf({required bool showSeconds}) async {
          await tester.pumpPicker(
            TimePicker(
              key: ValueKey(showSeconds),
              size: PickerSize.medium,
              showSeconds: showSeconds,
              initialTime: DateTime(2024, 1, 1, 9, 30, 45),
              onTimeChanged: (_) {},
            ),
          );
          return tester.getSize(find.byType(TimePicker)).width;
        }

        final withSeconds = await widthOf(showSeconds: true);
        final withoutSeconds = await widthOf(showSeconds: false);

        expect(withoutSeconds, lessThan(withSeconds));
      });
    });

    group('initial selection', () {
      testWidgets('positions every wheel on an afternoon time', (tester) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 13, 47, 22),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.wheel(hourWheel).selectedItem, 0);
        expect(tester.wheel(minuteWheel).selectedItem, 47);
        expect(tester.wheel(secondWheel).selectedItem, 22);
        expect(tester.wheel(periodWheelWithSeconds).selectedItem, pm);
      });

      testWidgets('positions every wheel on a morning time', (tester) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 45),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.wheel(hourWheel).selectedItem, 8);
        expect(tester.wheel(minuteWheel).selectedItem, 30);
        expect(tester.wheel(secondWheel).selectedItem, 45);
        expect(tester.wheel(periodWheelWithSeconds).selectedItem, am);
      });

      testWidgets('shows midnight as 12 AM', (tester) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialTime: DateTime(2024),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.wheel(hourWheel).selectedItem, 11);
        expect(tester.wheel(periodWheelWithoutSeconds).selectedItem, am);
      });

      testWidgets('shows noon as 12 PM', (tester) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialTime: DateTime(2024, 1, 1, 12),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.wheel(hourWheel).selectedItem, 11);
        expect(tester.wheel(periodWheelWithoutSeconds).selectedItem, pm);
      });

      testWidgets('falls back to now when no initial time is given', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        final before = DateTime.now();
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: false,
            onTimeChanged: emitted.add,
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

    group('wheel changes', () {
      testWidgets('emits the new hour', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(hourWheel, 2);

        expect(emitted, [DateTime(2024, 1, 1, 3, 30, 15)]);
      });

      testWidgets('emits the new hour on the 24-hour clock in the afternoon', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 21, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(hourWheel, 2);

        expect(emitted, [DateTime(2024, 1, 1, 15, 30, 15)]);
      });

      testWidgets('emits hour 0 for 12 AM', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(hourWheel, 11);

        expect(emitted, [DateTime(2024, 1, 1, 0, 30, 15)]);
      });

      testWidgets('emits hour 12 for 12 PM', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 21, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(hourWheel, 11);

        expect(emitted, [DateTime(2024, 1, 1, 12, 30, 15)]);
      });

      testWidgets('emits the new minute', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(minuteWheel, 59);

        expect(emitted, [DateTime(2024, 1, 1, 9, 59, 15)]);
      });

      testWidgets('emits the new second', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(secondWheel, 0);

        expect(emitted, [DateTime(2024, 1, 1, 9, 30)]);
      });

      testWidgets('switches from AM to PM', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(periodWheelWithSeconds, pm);

        expect(emitted, [DateTime(2024, 1, 1, 21, 30, 15)]);
      });

      testWidgets('switches from PM to AM', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 21, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(periodWheelWithSeconds, am);

        expect(emitted, [DateTime(2024, 1, 1, 9, 30, 15)]);
      });

      testWidgets('switches 12 AM to 12 PM', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 0, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(periodWheelWithSeconds, pm);

        expect(emitted, [DateTime(2024, 1, 1, 12, 30, 15)]);
      });

      testWidgets('accumulates changes across all four wheels', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(2024, 1, 1, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(hourWheel, 10);
        await tester.spinWheel(minuteWheel, 59);
        await tester.spinWheel(secondWheel, 58);
        await tester.spinWheel(periodWheelWithSeconds, pm);

        expect(emitted, [
          DateTime(2024, 1, 1, 11, 30, 15),
          DateTime(2024, 1, 1, 11, 59, 15),
          DateTime(2024, 1, 1, 11, 59, 58),
          DateTime(2024, 1, 1, 23, 59, 58),
        ]);
      });

      testWidgets('preserves the calendar date of the initial time', (
        tester,
      ) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: true,
            initialTime: DateTime(1999, 12, 31, 9, 30, 15),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(periodWheelWithSeconds, pm);

        expect(emitted, [DateTime(1999, 12, 31, 21, 30, 15)]);
      });
    });

    group('hidden seconds', () {
      testWidgets('always emit second 0', (tester) async {
        final emitted = <DateTime>[];
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.medium,
            showSeconds: false,
            initialTime: DateTime(2024, 1, 1, 9, 30, 45),
            onTimeChanged: emitted.add,
          ),
        );

        await tester.spinWheel(minuteWheel, 31);
        await tester.spinWheel(periodWheelWithoutSeconds, pm);

        expect(emitted, [
          DateTime(2024, 1, 1, 9, 31),
          DateTime(2024, 1, 1, 21, 31),
        ]);
      });
    });

    group('text style', () {
      testWidgets('takes the font size from the size preset', (tester) async {
        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.large,
            showSeconds: false,
            initialTime: DateTime(2024, 1, 1, 9, 30),
            onTimeChanged: (_) {},
          ),
        );

        expect(tester.labelStyle('9').fontSize, PickerSize.large.fontSize);
        expect(tester.labelStyle('30').fontSize, PickerSize.large.fontSize);
        expect(tester.labelStyle('AM').fontSize, PickerSize.large.fontSize);
      });

      testWidgets('applies textStyle but never its font size', (tester) async {
        const color = Color(0xFF112233);

        await tester.pumpPicker(
          TimePicker(
            size: PickerSize.large,
            showSeconds: false,
            initialTime: DateTime(2024, 1, 1, 9, 30),
            textStyle: const TextStyle(
              color: color,
              fontSize: 99,
              fontWeight: FontWeight.w700,
            ),
            onTimeChanged: (_) {},
          ),
        );

        final style = tester.labelStyle('AM');

        expect(style.color, color);
        expect(style.fontWeight, FontWeight.w700);
        expect(style.fontSize, PickerSize.large.fontSize);
      });
    });

    group('dark mode', () {
      TimePicker picker() => TimePicker(
        size: PickerSize.medium,
        showSeconds: true,
        initialTime: DateTime(2024, 1, 1, 9, 30, 45),
        onTimeChanged: (_) {},
      );

      testWidgets('uses light labels under a dark theme', (tester) async {
        await tester.pumpPicker(picker(), brightness: Brightness.dark);

        final dark = CupertinoColors.label.darkColor.toARGB32();
        for (final label in ['9', '30', '45', 'AM']) {
          expect(tester.labelColor(label), dark, reason: label);
        }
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

        final dark = CupertinoColors.label.darkColor.toARGB32();
        for (final label in ['9', '30', '45', 'AM']) {
          expect(tester.labelColor(label), dark, reason: label);
        }
      });

      testWidgets('stays readable on a light surface in a dark system', (
        tester,
      ) async {
        await tester.pumpOnSurface(
          picker(),
          textColor: const Color(0xFF000000),
          system: Brightness.dark,
        );

        final light = CupertinoColors.label.color.toARGB32();
        for (final label in ['9', '30', '45', 'AM']) {
          expect(tester.labelColor(label), light, reason: label);
        }
      });
    });
  });
}
