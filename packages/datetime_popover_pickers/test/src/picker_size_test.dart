// packages/datetime_popover_pickers/test/src/picker_size_test.dart
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PickerSize', () {
    test('declares the presets in ascending order', () {
      expect(PickerSize.values, [
        PickerSize.extraSmall,
        PickerSize.small,
        PickerSize.medium,
        PickerSize.large,
        PickerSize.extraLarge,
        PickerSize.huge,
      ]);
    });

    test('font sizes follow the documented scale', () {
      expect(PickerSize.values.map((size) => size.fontSize), [
        18,
        22,
        24,
        28,
        32,
        40,
      ]);
    });

    test('item extents follow the documented scale', () {
      expect(PickerSize.values.map((size) => size.itemExtent), [
        28,
        34,
        36,
        42,
        48,
        60,
      ]);
    });

    test('column paddings follow the documented scale', () {
      expect(PickerSize.values.map((size) => size.columnPadding), [
        5,
        6,
        7,
        8,
        10,
        12,
      ]);
    });

    for (final size in PickerSize.values) {
      group(size.name, () {
        test('shows four rows', () {
          expect(size.visibleRows, 4);
        });

        test('item extent exceeds the font size', () {
          expect(size.itemExtent, greaterThan(size.fontSize));
        });

        test('group spacing is twice the column padding', () {
          expect(size.groupSpacing, size.columnPadding * 2);
        });

        test('height is item extent times visible rows', () {
          expect(size.height, size.itemExtent * size.visibleRows);
        });

        test('columnWidthFor pads the label on both sides', () {
          expect(size.columnWidthFor(50), 50 + size.columnPadding * 2);
        });

        test('columnWidthFor an empty label is just the padding', () {
          expect(size.columnWidthFor(0), size.columnPadding * 2);
        });

        test('textStyle carries only the font size', () {
          expect(size.textStyle.fontSize, size.fontSize);
          expect(size.textStyle.color, isNull);
          expect(size.textStyle.fontFamily, isNull);
          expect(size.textStyle.fontWeight, isNull);
        });
      });
    }
  });
}
