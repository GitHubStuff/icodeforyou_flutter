// packages/datetime_delta/test/src/datetime_difference_first_unit_test.dart
//
// The expected values were computed by a separate program that counts days from
// leap-year totals, not by the code under test.

import 'package:datetime_delta/datetime_delta.dart' show DateTimeDelta;
import 'package:datetime_delta/src/helpers/datetime_difference.dart'
    show DateTimeDifference;
import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/delta_helpers.dart';

typedef _Case = ({
  DateTime start,
  DateTime end,
  String name,
  DateTimeUnit first,
  Counts expected,
});

void main() {
  DateTimeDelta countedFrom(DateTimeUnit first, DateTime start, DateTime end) =>
      DateTimeDifference.delta(
        startTime: start,
        endTime: end,
        firstDateTimeUnit: first,
        precision: DateTimeUnit.usec,
      );

  void check(List<_Case> cases) {
    for (final (:start, :end, :name, :first, :expected) in cases) {
      test('$name, from ${first.name}', () {
        expect(
          countedFrom(first, start, end),
          fromCounts(expected, isFuture: true),
        );
        // Identical instants have no direction to reverse.
        expect(
          countedFrom(first, end, start),
          fromCounts(expected, isFuture: start == end),
        );
      });
    }
  }

  group('a span with something in every unit', () {
    check([
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .year,
        expected: (2, 2, 4, 21, 45, 42, 500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .month,
        expected: (null, 26, 4, 21, 45, 42, 500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .day,
        expected: (null, null, 794, 21, 45, 42, 500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .hour,
        expected: (null, null, null, 19077, 45, 42, 500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .minute,
        expected: (null, null, null, null, 1144665, 42, 500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .second,
        expected: (null, null, null, null, null, 68679942, 500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .msec,
        expected: (null, null, null, null, null, null, 68679942500, 250),
      ),
      (
        name: '15 Jan 2024 10:30 to 20 Mar 2026 08:15:42.500250',
        start: DateTime.utc(2024, 1, 15, 10, 30),
        end: DateTime.utc(2026, 3, 20, 8, 15, 42, 500, 250),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 68679942500250),
      ),
    ]);
  });

  group('a span with an equal amount in every unit', () {
    check([
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .year,
        expected: (1, 1, 1, 1, 1, 1, 1, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .month,
        expected: (null, 13, 1, 1, 1, 1, 1, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .day,
        expected: (null, null, 398, 1, 1, 1, 1, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .hour,
        expected: (null, null, null, 9553, 1, 1, 1, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .minute,
        expected: (null, null, null, null, 573181, 1, 1, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .second,
        expected: (null, null, null, null, null, 34390861, 1, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .msec,
        expected: (null, null, null, null, null, null, 34390861001, 1),
      ),
      (
        name: '1 Jan 2020 01:01:01.001001 to 2 Feb 2021 02:02:02.002002',
        start: DateTime.utc(2020, 1, 1, 1, 1, 1, 1, 1),
        end: DateTime.utc(2021, 2, 2, 2, 2, 2, 2, 2),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 34390861001001),
      ),
    ]);
  });

  group('one microsecond short of a leap year', () {
    check([
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .year,
        expected: (0, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .month,
        expected: (null, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .day,
        expected: (null, null, 365, 23, 59, 59, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .hour,
        expected: (null, null, null, 8783, 59, 59, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .minute,
        expected: (null, null, null, null, 527039, 59, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .second,
        expected: (null, null, null, null, null, 31622399, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .msec,
        expected: (null, null, null, null, null, null, 31622399999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 31622399999999),
      ),
    ]);
  });

  group('days in a year', () {
    check([
      (
        name: '1 Jan 0 to 1 Jan 1',
        start: DateTime.utc(0),
        end: DateTime.utc(1),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1899 to 1 Jan 1900',
        start: DateTime.utc(1899),
        end: DateTime.utc(1900),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1900 to 1 Jan 1901',
        start: DateTime.utc(1900),
        end: DateTime.utc(1901),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1999 to 1 Jan 2000',
        start: DateTime.utc(1999),
        end: DateTime.utc(2000),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2000 to 1 Jan 2001',
        start: DateTime.utc(2000),
        end: DateTime.utc(2001),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2023 to 1 Jan 2024',
        start: DateTime.utc(2023),
        end: DateTime.utc(2024),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2024 to 1 Jan 2025',
        start: DateTime.utc(2024),
        end: DateTime.utc(2025),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2025 to 1 Jan 2026',
        start: DateTime.utc(2025),
        end: DateTime.utc(2026),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2096 to 1 Jan 2097',
        start: DateTime.utc(2096),
        end: DateTime.utc(2097),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2100 to 1 Jan 2101',
        start: DateTime.utc(2100),
        end: DateTime.utc(2101),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2400 to 1 Jan 2401',
        start: DateTime.utc(2400),
        end: DateTime.utc(2401),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('days in several years', () {
    check([
      (
        name: '1 Jan 1900 to 1 Jan 2000',
        start: DateTime.utc(1900),
        end: DateTime.utc(2000),
        first: .day,
        expected: (null, null, 36524, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2000 to 1 Jan 2100',
        start: DateTime.utc(2000),
        end: DateTime.utc(2100),
        first: .day,
        expected: (null, null, 36525, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2100 to 1 Jan 2200',
        start: DateTime.utc(2100),
        end: DateTime.utc(2200),
        first: .day,
        expected: (null, null, 36524, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1896 to 1 Jan 1904',
        start: DateTime.utc(1896),
        end: DateTime.utc(1904),
        first: .day,
        expected: (null, null, 2921, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2096 to 1 Jan 2104',
        start: DateTime.utc(2096),
        end: DateTime.utc(2104),
        first: .day,
        expected: (null, null, 2921, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2021 to 1 Jan 2025',
        start: DateTime.utc(2021),
        end: DateTime.utc(2025),
        first: .day,
        expected: (null, null, 1461, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2000 to 1 Jan 2400',
        start: DateTime.utc(2000),
        end: DateTime.utc(2400),
        first: .day,
        expected: (null, null, 146097, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1600 to 1 Jan 2000',
        start: DateTime.utc(1600),
        end: DateTime.utc(2000),
        first: .day,
        expected: (null, null, 146097, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1 to 1 Jan 2001',
        start: DateTime.utc(1),
        end: DateTime.utc(2001),
        first: .day,
        expected: (null, null, 730485, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('days across 29 February', () {
    check([
      (
        name: '28 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2, 28),
        end: DateTime.utc(2023, 3),
        first: .day,
        expected: (null, null, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2, 28),
        end: DateTime.utc(2024, 3),
        first: .day,
        expected: (null, null, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2),
        end: DateTime.utc(2023, 3),
        first: .day,
        expected: (null, null, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2),
        end: DateTime.utc(2024, 3),
        first: .day,
        expected: (null, null, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Mar 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 3),
        end: DateTime.utc(2024, 2, 29),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Mar 2023 to 1 Mar 2024',
        start: DateTime.utc(2023, 3),
        end: DateTime.utc(2024, 3),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Feb 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 2, 28),
        first: .day,
        expected: (null, null, 365, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Mar 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 3),
        first: .day,
        expected: (null, null, 366, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2028',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2028, 2, 29),
        first: .day,
        expected: (null, null, 1461, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1896 to 29 Feb 1904',
        start: DateTime.utc(1896, 2, 29),
        end: DateTime.utc(1904, 2, 29),
        first: .day,
        expected: (null, null, 2921, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 12:00 to 28 Feb 2025 11:00',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2025, 2, 28, 11),
        first: .day,
        expected: (null, null, 364, 23, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 1900 to 1 Mar 1900',
        start: DateTime.utc(1900, 1, 31),
        end: DateTime.utc(1900, 3),
        first: .day,
        expected: (null, null, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2000 to 1 Mar 2000',
        start: DateTime.utc(2000, 1, 31),
        end: DateTime.utc(2000, 3),
        first: .day,
        expected: (null, null, 30, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('months across 29 February', () {
    check([
      (
        name: '29 Feb 2024 to 28 Feb 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 2, 28),
        first: .month,
        expected: (null, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Mar 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 3),
        first: .month,
        expected: (null, 12, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Feb 2028',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2028, 2, 28),
        first: .month,
        expected: (null, 47, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2028',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2028, 2, 29),
        first: .month,
        expected: (null, 48, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2000 to 1 Jan 2100',
        start: DateTime.utc(2000),
        end: DateTime.utc(2100),
        first: .month,
        expected: (null, 1200, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 1 Mar 2026',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2026, 3),
        first: .month,
        expected: (null, 24, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2024 to 3 Mar 2026',
        start: DateTime.utc(2024, 12, 31),
        end: DateTime.utc(2026, 3, 3),
        first: .month,
        expected: (null, 14, 0, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('finer units across 29 February', () {
    check([
      (
        name: '1 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2),
        end: DateTime.utc(2023, 3),
        first: .hour,
        expected: (null, null, null, 672, 0, 0, 0, 0),
      ),
      (
        name: '1 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2),
        end: DateTime.utc(2023, 3),
        first: .minute,
        expected: (null, null, null, null, 40320, 0, 0, 0),
      ),
      (
        name: '1 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2),
        end: DateTime.utc(2023, 3),
        first: .second,
        expected: (null, null, null, null, null, 2419200, 0, 0),
      ),
      (
        name: '1 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2),
        end: DateTime.utc(2023, 3),
        first: .msec,
        expected: (null, null, null, null, null, null, 2419200000, 0),
      ),
      (
        name: '1 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2),
        end: DateTime.utc(2023, 3),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 2419200000000),
      ),
      (
        name: '1 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2),
        end: DateTime.utc(2024, 3),
        first: .hour,
        expected: (null, null, null, 696, 0, 0, 0, 0),
      ),
      (
        name: '1 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2),
        end: DateTime.utc(2024, 3),
        first: .minute,
        expected: (null, null, null, null, 41760, 0, 0, 0),
      ),
      (
        name: '1 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2),
        end: DateTime.utc(2024, 3),
        first: .second,
        expected: (null, null, null, null, null, 2505600, 0, 0),
      ),
      (
        name: '1 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2),
        end: DateTime.utc(2024, 3),
        first: .msec,
        expected: (null, null, null, null, null, null, 2505600000, 0),
      ),
      (
        name: '1 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2),
        end: DateTime.utc(2024, 3),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 2505600000000),
      ),
      (
        name: '1 Jan 2024 to 1 Jan 2025',
        start: DateTime.utc(2024),
        end: DateTime.utc(2025),
        first: .hour,
        expected: (null, null, null, 8784, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2024 to 1 Jan 2025',
        start: DateTime.utc(2024),
        end: DateTime.utc(2025),
        first: .minute,
        expected: (null, null, null, null, 527040, 0, 0, 0),
      ),
      (
        name: '1 Jan 2024 to 1 Jan 2025',
        start: DateTime.utc(2024),
        end: DateTime.utc(2025),
        first: .second,
        expected: (null, null, null, null, null, 31622400, 0, 0),
      ),
      (
        name: '1 Jan 2024 to 1 Jan 2025',
        start: DateTime.utc(2024),
        end: DateTime.utc(2025),
        first: .msec,
        expected: (null, null, null, null, null, null, 31622400000, 0),
      ),
      (
        name: '1 Jan 2024 to 1 Jan 2025',
        start: DateTime.utc(2024),
        end: DateTime.utc(2025),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 31622400000000),
      ),
      (
        name: '1 Jan 2025 to 1 Jan 2026',
        start: DateTime.utc(2025),
        end: DateTime.utc(2026),
        first: .hour,
        expected: (null, null, null, 8760, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2025 to 1 Jan 2026',
        start: DateTime.utc(2025),
        end: DateTime.utc(2026),
        first: .minute,
        expected: (null, null, null, null, 525600, 0, 0, 0),
      ),
      (
        name: '1 Jan 2025 to 1 Jan 2026',
        start: DateTime.utc(2025),
        end: DateTime.utc(2026),
        first: .second,
        expected: (null, null, null, null, null, 31536000, 0, 0),
      ),
      (
        name: '1 Jan 2025 to 1 Jan 2026',
        start: DateTime.utc(2025),
        end: DateTime.utc(2026),
        first: .msec,
        expected: (null, null, null, null, null, null, 31536000000, 0),
      ),
      (
        name: '1 Jan 2025 to 1 Jan 2026',
        start: DateTime.utc(2025),
        end: DateTime.utc(2026),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 31536000000000),
      ),
    ]);
  });

  group('the largest counts', () {
    check([
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .year,
        expected: (547581, 4, 24, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .month,
        expected: (null, 6570976, 24, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .day,
        expected: (null, null, 200000000, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .hour,
        expected: (null, null, null, 4800000000, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .minute,
        expected: (null, null, null, null, 288000000000, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .second,
        expected: (null, null, null, null, null, 17280000000000, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        first: .msec,
        expected: (null, null, null, null, null, null, 17280000000000000, 0),
      ),
      (
        name: '1 Jan 1 to 1 Jan 10000',
        start: DateTime.utc(1),
        end: DateTime.utc(10000),
        first: .usec,
        expected: (
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          315537897600000000,
        ),
      ),
    ]);
  });

  group('identical instants', () {
    check([
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .year,
        expected: (0, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .month,
        expected: (null, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .day,
        expected: (null, null, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .hour,
        expected: (null, null, null, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .minute,
        expected: (null, null, null, null, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .second,
        expected: (null, null, null, null, null, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .msec,
        expected: (null, null, null, null, null, null, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29),
        first: .usec,
        expected: (null, null, null, null, null, null, null, 0),
      ),
    ]);
  });

  group('more microseconds than an int holds', () {
    final first = DateTime.utc(-271821, 4, 20);
    final last = DateTime.utc(275760, 9, 13);

    test('throws instead of returning a wrapped count', () {
      expect(
        () => countedFrom(DateTimeUnit.usec, first, last),
        throwsArgumentError,
      );
      expect(
        () => countedFrom(DateTimeUnit.usec, last, first),
        throwsArgumentError,
      );
    });

    test('works up to the last microsecond that fits', () {
      final start = DateTime.utc(-270000);
      const largest = 0x7FFFFFFFFFFFFFFF;
      final end = start.add(const Duration(microseconds: largest));

      expect(countedFrom(DateTimeUnit.usec, start, end).microseconds, largest);
      expect(
        () => countedFrom(
          DateTimeUnit.usec,
          start,
          end.add(const Duration(microseconds: 1)),
        ),
        throwsArgumentError,
      );
    });
  });
}
