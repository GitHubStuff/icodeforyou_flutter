// packages/datetime_delta/test/src/datetime_difference_calendar_test.dart
//
// The expected values were computed by a separate program that counts days from
// leap-year totals, not by the code under test.

import 'package:flutter_test/flutter_test.dart';

import '../helpers/delta_helpers.dart';

typedef _Case = ({DateTime start, DateTime end, String name, Counts expected});

void main() {
  void check(List<_Case> cases) {
    for (final (:start, :end, :name, :expected) in cases) {
      test('$name, forwards', () {
        expect(full(start, end), fromCounts(expected, isFuture: true));
      });

      test('$name, backwards', () {
        expect(full(end, start), fromCounts(expected, isFuture: false));
      });
    }
  }

  group('29 February exists only in leap years', () {
    check([
      (
        name: '28 Feb -400 to 1 Mar -400',
        start: DateTime.utc(-400, 2, 28),
        end: DateTime.utc(-400, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb -100 to 1 Mar -100',
        start: DateTime.utc(-100, 2, 28),
        end: DateTime.utc(-100, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb -4 to 1 Mar -4',
        start: DateTime.utc(-4, 2, 28),
        end: DateTime.utc(-4, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb -1 to 1 Mar -1',
        start: DateTime.utc(-1, 2, 28),
        end: DateTime.utc(-1, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 0 to 1 Mar 0',
        start: DateTime.utc(0, 2, 28),
        end: DateTime.utc(0, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1 to 1 Mar 1',
        start: DateTime.utc(1, 2, 28),
        end: DateTime.utc(1, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 4 to 1 Mar 4',
        start: DateTime.utc(4, 2, 28),
        end: DateTime.utc(4, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 100 to 1 Mar 100',
        start: DateTime.utc(100, 2, 28),
        end: DateTime.utc(100, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 400 to 1 Mar 400',
        start: DateTime.utc(400, 2, 28),
        end: DateTime.utc(400, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1600 to 1 Mar 1600',
        start: DateTime.utc(1600, 2, 28),
        end: DateTime.utc(1600, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1700 to 1 Mar 1700',
        start: DateTime.utc(1700, 2, 28),
        end: DateTime.utc(1700, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1800 to 1 Mar 1800',
        start: DateTime.utc(1800, 2, 28),
        end: DateTime.utc(1800, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1896 to 1 Mar 1896',
        start: DateTime.utc(1896, 2, 28),
        end: DateTime.utc(1896, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1900 to 1 Mar 1900',
        start: DateTime.utc(1900, 2, 28),
        end: DateTime.utc(1900, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1904 to 1 Mar 1904',
        start: DateTime.utc(1904, 2, 28),
        end: DateTime.utc(1904, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2000 to 1 Mar 2000',
        start: DateTime.utc(2000, 2, 28),
        end: DateTime.utc(2000, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 2, 28),
        end: DateTime.utc(2023, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2, 28),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2025 to 1 Mar 2025',
        start: DateTime.utc(2025, 2, 28),
        end: DateTime.utc(2025, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2026 to 1 Mar 2026',
        start: DateTime.utc(2026, 2, 28),
        end: DateTime.utc(2026, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2027 to 1 Mar 2027',
        start: DateTime.utc(2027, 2, 28),
        end: DateTime.utc(2027, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2028 to 1 Mar 2028',
        start: DateTime.utc(2028, 2, 28),
        end: DateTime.utc(2028, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2096 to 1 Mar 2096',
        start: DateTime.utc(2096, 2, 28),
        end: DateTime.utc(2096, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2100 to 1 Mar 2100',
        start: DateTime.utc(2100, 2, 28),
        end: DateTime.utc(2100, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2104 to 1 Mar 2104',
        start: DateTime.utc(2104, 2, 28),
        end: DateTime.utc(2104, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2200 to 1 Mar 2200',
        start: DateTime.utc(2200, 2, 28),
        end: DateTime.utc(2200, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2300 to 1 Mar 2300',
        start: DateTime.utc(2300, 2, 28),
        end: DateTime.utc(2300, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2400 to 1 Mar 2400',
        start: DateTime.utc(2400, 2, 28),
        end: DateTime.utc(2400, 3),
        expected: (0, 0, 2, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('starting on 29 February', () {
    check([
      (
        name: '29 Feb 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Mar 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 3, 28),
        expected: (0, 0, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Mar 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 3, 29),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 31 Mar 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 3, 31),
        expected: (0, 1, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Apr 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 4, 28),
        expected: (0, 1, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Apr 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 4, 29),
        expected: (0, 2, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 31 Dec 2024',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 12, 31),
        expected: (0, 10, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Jan 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025),
        expected: (0, 10, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Jan 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 1, 28),
        expected: (0, 10, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Jan 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 1, 29),
        expected: (0, 11, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 27 Feb 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 2, 27),
        expected: (0, 11, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Feb 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 2, 28),
        expected: (0, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Mar 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 3),
        expected: (1, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 2 Mar 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 3, 2),
        expected: (1, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Mar 2025',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2025, 3, 29),
        expected: (1, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Feb 2026',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2026, 2, 28),
        expected: (1, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Mar 2026',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2026, 3),
        expected: (2, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Feb 2027',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2027, 2, 28),
        expected: (2, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Mar 2027',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2027, 3),
        expected: (3, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 28 Feb 2028',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2028, 2, 28),
        expected: (3, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2028',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2028, 2, 29),
        expected: (4, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 to 1 Mar 2028',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2028, 3),
        expected: (4, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1896 to 28 Feb 1900',
        start: DateTime.utc(1896, 2, 29),
        end: DateTime.utc(1900, 2, 28),
        expected: (3, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1896 to 1 Mar 1900',
        start: DateTime.utc(1896, 2, 29),
        end: DateTime.utc(1900, 3),
        expected: (4, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1896 to 28 Feb 1904',
        start: DateTime.utc(1896, 2, 29),
        end: DateTime.utc(1904, 2, 28),
        expected: (7, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1896 to 29 Feb 1904',
        start: DateTime.utc(1896, 2, 29),
        end: DateTime.utc(1904, 2, 29),
        expected: (8, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1996 to 28 Feb 2000',
        start: DateTime.utc(1996, 2, 29),
        end: DateTime.utc(2000, 2, 28),
        expected: (3, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 1996 to 29 Feb 2000',
        start: DateTime.utc(1996, 2, 29),
        end: DateTime.utc(2000, 2, 29),
        expected: (4, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2000 to 28 Feb 2100',
        start: DateTime.utc(2000, 2, 29),
        end: DateTime.utc(2100, 2, 28),
        expected: (99, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2000 to 1 Mar 2100',
        start: DateTime.utc(2000, 2, 29),
        end: DateTime.utc(2100, 3),
        expected: (100, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2096 to 29 Feb 2104',
        start: DateTime.utc(2096, 2, 29),
        end: DateTime.utc(2104, 2, 29),
        expected: (8, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2000 to 29 Feb 2400',
        start: DateTime.utc(2000, 2, 29),
        end: DateTime.utc(2400, 2, 29),
        expected: (400, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 0 to 29 Feb 4',
        start: DateTime.utc(0, 2, 29),
        end: DateTime.utc(4, 2, 29),
        expected: (4, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb -4 to 29 Feb 0',
        start: DateTime.utc(-4, 2, 29),
        end: DateTime.utc(0, 2, 29),
        expected: (4, 0, 0, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('ending on or around 29 February', () {
    check([
      (
        name: '28 Feb 2023 to 28 Feb 2024',
        start: DateTime.utc(2023, 2, 28),
        end: DateTime.utc(2024, 2, 28),
        expected: (1, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 2, 28),
        end: DateTime.utc(2024, 2, 29),
        expected: (1, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2023 to 1 Mar 2024',
        start: DateTime.utc(2023, 2, 28),
        end: DateTime.utc(2024, 3),
        expected: (1, 0, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Mar 2023 to 28 Feb 2024',
        start: DateTime.utc(2023, 3),
        end: DateTime.utc(2024, 2, 28),
        expected: (0, 11, 27, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Mar 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 3),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 11, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Mar 2023 to 1 Mar 2024',
        start: DateTime.utc(2023, 3),
        end: DateTime.utc(2024, 3),
        expected: (1, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Aug 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 8, 29),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 6, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Aug 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 8, 30),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 5, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 8, 31),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 5, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 2023 to 1 Mar 2024',
        start: DateTime.utc(2023, 8, 31),
        end: DateTime.utc(2024, 3),
        expected: (0, 5, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 2023 to 2 Mar 2024',
        start: DateTime.utc(2023, 8, 31),
        end: DateTime.utc(2024, 3, 2),
        expected: (0, 6, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Dec 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 12, 29),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 2, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Dec 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 12, 30),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 1, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2023 to 29 Feb 2024',
        start: DateTime.utc(2023, 12, 31),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 1, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2023 to 1 Mar 2024',
        start: DateTime.utc(2023, 12, 31),
        end: DateTime.utc(2024, 3),
        expected: (0, 1, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2023 to 2 Mar 2024',
        start: DateTime.utc(2023, 12, 31),
        end: DateTime.utc(2024, 3, 2),
        expected: (0, 2, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 2000 to 29 Feb 2000',
        start: DateTime.utc(2000),
        end: DateTime.utc(2000, 2, 29),
        expected: (0, 1, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 1999 to 29 Feb 2000',
        start: DateTime.utc(1999, 2, 28),
        end: DateTime.utc(2000, 2, 29),
        expected: (1, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 28),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('time of day around 29 February', () {
    check([
      (
        name: '28 Feb 2024 23:59:59.999999 to 29 Feb 2024',
        start: DateTime.utc(2024, 2, 28, 23, 59, 59, 999, 999),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 0, 0, 0, 0, 0, 0, 1),
      ),
      (
        name: '29 Feb 2024 23:59:59.999999 to 1 Mar 2024',
        start: DateTime.utc(2024, 2, 29, 23, 59, 59, 999, 999),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 0, 0, 0, 0, 0, 1),
      ),
      (
        name: '28 Feb 2023 23:59:59.999999 to 1 Mar 2023',
        start: DateTime.utc(2023, 2, 28, 23, 59, 59, 999, 999),
        end: DateTime.utc(2023, 3),
        expected: (0, 0, 0, 0, 0, 0, 0, 1),
      ),
      (
        name: '28 Feb 2024 23:59:59.999999 to 1 Mar 2024',
        start: DateTime.utc(2024, 2, 28, 23, 59, 59, 999, 999),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 1, 0, 0, 0, 0, 1),
      ),
      (
        name: '29 Feb 2024 to 29 Feb 2024 23:59:59.999999',
        start: DateTime.utc(2024, 2, 29),
        end: DateTime.utc(2024, 2, 29, 23, 59, 59, 999, 999),
        expected: (0, 0, 0, 23, 59, 59, 999, 999),
      ),
      (
        name: '29 Feb 2024 12:00 to 28 Feb 2025 12:00',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2025, 2, 28, 12),
        expected: (0, 11, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 12:00 to 1 Mar 2025 11:59:59.999999',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2025, 3, 1, 11, 59, 59, 999, 999),
        expected: (0, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '29 Feb 2024 12:00 to 1 Mar 2025 12:00',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2025, 3, 1, 12),
        expected: (1, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 2024 12:00 to 1 Mar 2025 12:00:00.000001',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2025, 3, 1, 12, 0, 0, 0, 1),
        expected: (1, 0, 0, 0, 0, 0, 0, 1),
      ),
      (
        name: '29 Feb 2024 12:00 to 29 Feb 2028 11:59:59.999999',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2028, 2, 29, 11, 59, 59, 999, 999),
        expected: (3, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '29 Feb 2024 12:00 to 29 Feb 2028 12:00',
        start: DateTime.utc(2024, 2, 29, 12),
        end: DateTime.utc(2028, 2, 29, 12),
        expected: (4, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2023 12:00 to 28 Feb 2024 11:59:59.999999',
        start: DateTime.utc(2023, 2, 28, 12),
        end: DateTime.utc(2024, 2, 28, 11, 59, 59, 999, 999),
        expected: (0, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '28 Feb 2023 12:00 to 29 Feb 2024 11:00',
        start: DateTime.utc(2023, 2, 28, 12),
        end: DateTime.utc(2024, 2, 29, 11),
        expected: (1, 0, 0, 23, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 23:00 to 1 Mar 2024',
        start: DateTime.utc(2024, 1, 31, 23),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 29, 1, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 23:00 to 1 Mar 2023',
        start: DateTime.utc(2023, 1, 31, 23),
        end: DateTime.utc(2023, 3),
        expected: (0, 0, 28, 1, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 23:00 to 1 Mar 2024',
        start: DateTime.utc(2024, 1, 30, 23),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 30, 1, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 23:00 to 1 Mar 2023',
        start: DateTime.utc(2023, 1, 29, 23),
        end: DateTime.utc(2023, 3),
        expected: (0, 0, 30, 1, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 1900 23:59:59.999999 to 1 Mar 1900',
        start: DateTime.utc(1900, 1, 31, 23, 59, 59, 999, 999),
        end: DateTime.utc(1900, 3),
        expected: (0, 0, 28, 0, 0, 0, 0, 1),
      ),
      (
        name: '31 Jan 2000 23:59:59.999999 to 1 Mar 2000',
        start: DateTime.utc(2000, 1, 31, 23, 59, 59, 999, 999),
        end: DateTime.utc(2000, 3),
        expected: (0, 0, 29, 0, 0, 0, 0, 1),
      ),
      (
        name: '31 Jan 2100 23:59:59.999999 to 1 Mar 2100',
        start: DateTime.utc(2100, 1, 31, 23, 59, 59, 999, 999),
        end: DateTime.utc(2100, 3),
        expected: (0, 0, 28, 0, 0, 0, 0, 1),
      ),
    ]);
  });

  group('29, 30 and 31 January into February and March, common year', () {
    check([
      (
        name: '28 Jan 2023 to 27 Feb 2023',
        start: DateTime.utc(2023, 1, 28),
        end: DateTime.utc(2023, 2, 27),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2023 to 28 Feb 2023',
        start: DateTime.utc(2023, 1, 28),
        end: DateTime.utc(2023, 2, 28),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 1, 28),
        end: DateTime.utc(2023, 3),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2023 to 2 Mar 2023',
        start: DateTime.utc(2023, 1, 28),
        end: DateTime.utc(2023, 3, 2),
        expected: (0, 1, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2023 to 3 Mar 2023',
        start: DateTime.utc(2023, 1, 28),
        end: DateTime.utc(2023, 3, 3),
        expected: (0, 1, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2023 to 31 Mar 2023',
        start: DateTime.utc(2023, 1, 28),
        end: DateTime.utc(2023, 3, 31),
        expected: (0, 2, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 to 27 Feb 2023',
        start: DateTime.utc(2023, 1, 29),
        end: DateTime.utc(2023, 2, 27),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 to 28 Feb 2023',
        start: DateTime.utc(2023, 1, 29),
        end: DateTime.utc(2023, 2, 28),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 1, 29),
        end: DateTime.utc(2023, 3),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 to 2 Mar 2023',
        start: DateTime.utc(2023, 1, 29),
        end: DateTime.utc(2023, 3, 2),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 to 3 Mar 2023',
        start: DateTime.utc(2023, 1, 29),
        end: DateTime.utc(2023, 3, 3),
        expected: (0, 1, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2023 to 31 Mar 2023',
        start: DateTime.utc(2023, 1, 29),
        end: DateTime.utc(2023, 3, 31),
        expected: (0, 2, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2023 to 27 Feb 2023',
        start: DateTime.utc(2023, 1, 30),
        end: DateTime.utc(2023, 2, 27),
        expected: (0, 0, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2023 to 28 Feb 2023',
        start: DateTime.utc(2023, 1, 30),
        end: DateTime.utc(2023, 2, 28),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 1, 30),
        end: DateTime.utc(2023, 3),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2023 to 2 Mar 2023',
        start: DateTime.utc(2023, 1, 30),
        end: DateTime.utc(2023, 3, 2),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2023 to 3 Mar 2023',
        start: DateTime.utc(2023, 1, 30),
        end: DateTime.utc(2023, 3, 3),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2023 to 31 Mar 2023',
        start: DateTime.utc(2023, 1, 30),
        end: DateTime.utc(2023, 3, 31),
        expected: (0, 2, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 to 27 Feb 2023',
        start: DateTime.utc(2023, 1, 31),
        end: DateTime.utc(2023, 2, 27),
        expected: (0, 0, 27, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 to 28 Feb 2023',
        start: DateTime.utc(2023, 1, 31),
        end: DateTime.utc(2023, 2, 28),
        expected: (0, 0, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 to 1 Mar 2023',
        start: DateTime.utc(2023, 1, 31),
        end: DateTime.utc(2023, 3),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 to 2 Mar 2023',
        start: DateTime.utc(2023, 1, 31),
        end: DateTime.utc(2023, 3, 2),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 to 3 Mar 2023',
        start: DateTime.utc(2023, 1, 31),
        end: DateTime.utc(2023, 3, 3),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2023 to 31 Mar 2023',
        start: DateTime.utc(2023, 1, 31),
        end: DateTime.utc(2023, 3, 31),
        expected: (0, 2, 0, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('29, 30 and 31 January into February and March, leap year', () {
    check([
      (
        name: '28 Jan 2024 to 27 Feb 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 2, 27),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2024 to 28 Feb 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 2, 28),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 3),
        expected: (0, 1, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2024 to 2 Mar 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 3, 2),
        expected: (0, 1, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2024 to 3 Mar 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 3, 3),
        expected: (0, 1, 4, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Jan 2024 to 31 Mar 2024',
        start: DateTime.utc(2024, 1, 28),
        end: DateTime.utc(2024, 3, 31),
        expected: (0, 2, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 27 Feb 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 2, 27),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 28 Feb 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 2, 28),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 3),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 2 Mar 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 3, 2),
        expected: (0, 1, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 3 Mar 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 3, 3),
        expected: (0, 1, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Jan 2024 to 31 Mar 2024',
        start: DateTime.utc(2024, 1, 29),
        end: DateTime.utc(2024, 3, 31),
        expected: (0, 2, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 27 Feb 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 2, 27),
        expected: (0, 0, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 28 Feb 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 2, 28),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 3),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 2 Mar 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 3, 2),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 3 Mar 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 3, 3),
        expected: (0, 1, 2, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2024 to 31 Mar 2024',
        start: DateTime.utc(2024, 1, 30),
        end: DateTime.utc(2024, 3, 31),
        expected: (0, 2, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 27 Feb 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 2, 27),
        expected: (0, 0, 27, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 28 Feb 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 2, 28),
        expected: (0, 0, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 29 Feb 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 2, 29),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 1 Mar 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 3),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 2 Mar 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 3, 2),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 3 Mar 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 3, 3),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2024 to 31 Mar 2024',
        start: DateTime.utc(2024, 1, 31),
        end: DateTime.utc(2024, 3, 31),
        expected: (0, 2, 0, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('month ends', () {
    check([
      (
        name: '31 Jan 2025 to 1 Feb 2025',
        start: DateTime.utc(2025, 1, 31),
        end: DateTime.utc(2025, 2),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2025 to 28 Feb 2025',
        start: DateTime.utc(2025, 1, 31),
        end: DateTime.utc(2025, 2, 28),
        expected: (0, 0, 28, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb 2025 to 31 Mar 2025',
        start: DateTime.utc(2025, 2, 28),
        end: DateTime.utc(2025, 3, 31),
        expected: (0, 1, 3, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Mar 2025 to 1 Apr 2025',
        start: DateTime.utc(2025, 3, 31),
        end: DateTime.utc(2025, 4),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Mar 2025 to 30 Apr 2025',
        start: DateTime.utc(2025, 3, 31),
        end: DateTime.utc(2025, 4, 30),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Apr 2025 to 1 May 2025',
        start: DateTime.utc(2025, 4, 30),
        end: DateTime.utc(2025, 5),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Apr 2025 to 31 May 2025',
        start: DateTime.utc(2025, 4, 30),
        end: DateTime.utc(2025, 5, 31),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 May 2025 to 1 Jun 2025',
        start: DateTime.utc(2025, 5, 31),
        end: DateTime.utc(2025, 6),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 May 2025 to 30 Jun 2025',
        start: DateTime.utc(2025, 5, 31),
        end: DateTime.utc(2025, 6, 30),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jun 2025 to 1 Jul 2025',
        start: DateTime.utc(2025, 6, 30),
        end: DateTime.utc(2025, 7),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Jun 2025 to 31 Jul 2025',
        start: DateTime.utc(2025, 6, 30),
        end: DateTime.utc(2025, 7, 31),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jul 2025 to 1 Aug 2025',
        start: DateTime.utc(2025, 7, 31),
        end: DateTime.utc(2025, 8),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jul 2025 to 31 Aug 2025',
        start: DateTime.utc(2025, 7, 31),
        end: DateTime.utc(2025, 8, 31),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 2025 to 1 Sep 2025',
        start: DateTime.utc(2025, 8, 31),
        end: DateTime.utc(2025, 9),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 2025 to 30 Sep 2025',
        start: DateTime.utc(2025, 8, 31),
        end: DateTime.utc(2025, 9, 30),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Sep 2025 to 1 Oct 2025',
        start: DateTime.utc(2025, 9, 30),
        end: DateTime.utc(2025, 10),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Sep 2025 to 31 Oct 2025',
        start: DateTime.utc(2025, 9, 30),
        end: DateTime.utc(2025, 10, 31),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Oct 2025 to 1 Nov 2025',
        start: DateTime.utc(2025, 10, 31),
        end: DateTime.utc(2025, 11),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Oct 2025 to 30 Nov 2025',
        start: DateTime.utc(2025, 10, 31),
        end: DateTime.utc(2025, 11, 30),
        expected: (0, 0, 30, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Nov 2025 to 1 Dec 2025',
        start: DateTime.utc(2025, 11, 30),
        end: DateTime.utc(2025, 12),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Nov 2025 to 31 Dec 2025',
        start: DateTime.utc(2025, 11, 30),
        end: DateTime.utc(2025, 12, 31),
        expected: (0, 1, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2025 to 1 Jan 2026',
        start: DateTime.utc(2025, 12, 31),
        end: DateTime.utc(2026),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2025 to 31 Jan 2026',
        start: DateTime.utc(2025, 12, 31),
        end: DateTime.utc(2026, 1, 31),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Mar 2025 to 1 May 2025',
        start: DateTime.utc(2025, 3, 31),
        end: DateTime.utc(2025, 5),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 May 2025 to 1 Jul 2025',
        start: DateTime.utc(2025, 5, 31),
        end: DateTime.utc(2025, 7),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 2025 to 1 Oct 2025',
        start: DateTime.utc(2025, 8, 31),
        end: DateTime.utc(2025, 10),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Oct 2025 to 1 Dec 2025',
        start: DateTime.utc(2025, 10, 31),
        end: DateTime.utc(2025, 12),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Mar 2025 23:00 to 1 May 2025',
        start: DateTime.utc(2025, 3, 31, 23),
        end: DateTime.utc(2025, 5),
        expected: (0, 0, 30, 1, 0, 0, 0, 0),
      ),
      (
        name: '30 Jan 2025 to 30 Dec 2025',
        start: DateTime.utc(2025, 1, 30),
        end: DateTime.utc(2025, 12, 30),
        expected: (0, 11, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 2025 to 31 Dec 2025',
        start: DateTime.utc(2025, 1, 31),
        end: DateTime.utc(2025, 12, 31),
        expected: (0, 11, 0, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('year boundaries', () {
    check([
      (
        name: '1 Dec 2025 to 1 Jan 2026',
        start: DateTime.utc(2025, 12),
        end: DateTime.utc(2026),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2025 23:59:59.999999 to 1 Jan 2026',
        start: DateTime.utc(2025, 12, 31, 23, 59, 59, 999, 999),
        end: DateTime.utc(2026),
        expected: (0, 0, 0, 0, 0, 0, 0, 1),
      ),
      (
        name: '1 Jan 2025 to 31 Dec 2025 23:59:59.999999',
        start: DateTime.utc(2025),
        end: DateTime.utc(2025, 12, 31, 23, 59, 59, 999, 999),
        expected: (0, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '1 Jan 2024 to 31 Dec 2024 23:59:59.999999',
        start: DateTime.utc(2024),
        end: DateTime.utc(2024, 12, 31, 23, 59, 59, 999, 999),
        expected: (0, 11, 30, 23, 59, 59, 999, 999),
      ),
      (
        name: '31 Dec 1999 to 1 Jan 2000',
        start: DateTime.utc(1999, 12, 31),
        end: DateTime.utc(2000),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 1899 to 1 Mar 1900',
        start: DateTime.utc(1899, 12, 31),
        end: DateTime.utc(1900, 3),
        expected: (0, 1, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2023 to 1 Jan 2025',
        start: DateTime.utc(2023, 12, 31),
        end: DateTime.utc(2025),
        expected: (1, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2024 to 30 Dec 2025',
        start: DateTime.utc(2024, 12, 31),
        end: DateTime.utc(2025, 12, 30),
        expected: (0, 11, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 2024 to 31 Dec 2025',
        start: DateTime.utc(2024, 12, 31),
        end: DateTime.utc(2025, 12, 31),
        expected: (1, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec -1 to 1 Jan 0',
        start: DateTime.utc(-1, 12, 31),
        end: DateTime.utc(0),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 0 to 1 Jan 1',
        start: DateTime.utc(0, 12, 31),
        end: DateTime.utc(1),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '28 Feb -1 to 28 Feb 1',
        start: DateTime.utc(-1, 2, 28),
        end: DateTime.utc(1, 2, 28),
        expected: (2, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Dec 1969 23:59:59.999999 to 1 Jan 1970',
        start: DateTime.utc(1969, 12, 31, 23, 59, 59, 999, 999),
        end: DateTime.utc(1970),
        expected: (0, 0, 0, 0, 0, 0, 0, 1),
      ),
      (
        name: '31 Dec 1969 23:59:59.999999 to 1 Jan 1970 00:00:00.000001',
        start: DateTime.utc(1969, 12, 31, 23, 59, 59, 999, 999),
        end: DateTime.utc(1970, 1, 1, 0, 0, 0, 0, 1),
        expected: (0, 0, 0, 0, 0, 0, 0, 2),
      ),
      (
        name: '4 Oct 1582 to 15 Oct 1582',
        start: DateTime.utc(1582, 10, 4),
        end: DateTime.utc(1582, 10, 15),
        expected: (0, 0, 11, 0, 0, 0, 0, 0),
      ),
      (
        name: '1 Jan 1 to 1 Jan 2001',
        start: DateTime.utc(1),
        end: DateTime.utc(2001),
        expected: (2000, 0, 0, 0, 0, 0, 0, 0),
      ),
    ]);
  });

  group('the limits of DateTime', () {
    check([
      (
        name: '20 Apr -271821 to 21 Apr -271821',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(-271821, 4, 21),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 1 May -271821',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(-271821, 5),
        expected: (0, 0, 11, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 19 May -271821',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(-271821, 5, 19),
        expected: (0, 0, 29, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 20 May -271821',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(-271821, 5, 20),
        expected: (0, 1, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '30 Apr -271821 23:00 to 1 May -271821',
        start: DateTime.utc(-271821, 4, 30, 23),
        end: DateTime.utc(-271821, 5),
        expected: (0, 0, 0, 1, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 20 Apr -271820',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(-271820, 4, 20),
        expected: (1, 0, 0, 0, 0, 0, 0, 0),
      ),
      (
        name: '12 Sep 275760 to 13 Sep 275760',
        start: DateTime.utc(275760, 9, 12),
        end: DateTime.utc(275760, 9, 13),
        expected: (0, 0, 1, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Aug 275760 to 13 Sep 275760',
        start: DateTime.utc(275760, 8, 31),
        end: DateTime.utc(275760, 9, 13),
        expected: (0, 0, 13, 0, 0, 0, 0, 0),
      ),
      (
        name: '31 Jan 275760 to 13 Sep 275760',
        start: DateTime.utc(275760, 1, 31),
        end: DateTime.utc(275760, 9, 13),
        expected: (0, 7, 13, 0, 0, 0, 0, 0),
      ),
      (
        name: '29 Feb 275760 to 13 Sep 275760',
        start: DateTime.utc(275760, 2, 29),
        end: DateTime.utc(275760, 9, 13),
        expected: (0, 6, 15, 0, 0, 0, 0, 0),
      ),
      (
        name: '20 Apr -271821 to 13 Sep 275760',
        start: DateTime.utc(-271821, 4, 20),
        end: DateTime.utc(275760, 9, 13),
        expected: (547581, 4, 24, 0, 0, 0, 0, 0),
      ),
    ]);
  });
}
