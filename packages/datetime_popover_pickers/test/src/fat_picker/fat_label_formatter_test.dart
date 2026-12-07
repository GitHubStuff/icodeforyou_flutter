// packages/datetime_popover_pickers/test/src/fat_picker/fat_label_formatter_test.dart
import 'package:datetime_popover_pickers/src/fat_picker/fat_label_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Built through a function so each formatter is constructed at runtime
  // and the constructor is recorded by coverage.
  FatLabelFormatter formatter({required bool showSeconds}) =>
      FatLabelFormatter(showSeconds: showSeconds);

  group('FatLabelFormatter', () {
    test('exposes showSeconds', () {
      expect(formatter(showSeconds: true).showSeconds, isTrue);
      expect(formatter(showSeconds: false).showSeconds, isFalse);
    });

    group('with seconds', () {
      final withSeconds = formatter(showSeconds: true);

      test('formats a morning date-time', () {
        expect(
          withSeconds.format(DateTime(2024, 12, 21, 1, 47, 22)),
          '21 Dec 2024 1:47:22 AM',
        );
      });

      test('formats an afternoon date-time on the 12-hour clock', () {
        expect(
          withSeconds.format(DateTime(2024, 1, 5, 13, 5, 9)),
          '5 Jan 2024 1:05:09 PM',
        );
      });

      test('formats midnight as 12 AM', () {
        expect(
          withSeconds.format(DateTime(2024, 12, 21)),
          '21 Dec 2024 12:00:00 AM',
        );
      });

      test('formats noon as 12 PM', () {
        expect(
          withSeconds.format(DateTime(2024, 12, 21, 12)),
          '21 Dec 2024 12:00:00 PM',
        );
      });
    });

    group('without seconds', () {
      final withoutSeconds = formatter(showSeconds: false);

      test('formats a morning date-time', () {
        expect(
          withoutSeconds.format(DateTime(2024, 12, 21, 1, 47, 22)),
          '21 Dec 2024 1:47 AM',
        );
      });

      test('formats an afternoon date-time on the 12-hour clock', () {
        expect(
          withoutSeconds.format(DateTime(2024, 1, 5, 13, 5, 9)),
          '5 Jan 2024 1:05 PM',
        );
      });

      test('formats midnight as 12 AM', () {
        expect(
          withoutSeconds.format(DateTime(2024, 12, 21)),
          '21 Dec 2024 12:00 AM',
        );
      });

      test('formats noon as 12 PM', () {
        expect(
          withoutSeconds.format(DateTime(2024, 12, 21, 12)),
          '21 Dec 2024 12:00 PM',
        );
      });
    });
  });
}
