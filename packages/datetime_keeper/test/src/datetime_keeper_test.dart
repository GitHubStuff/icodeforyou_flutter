// packages/datetime_keeper/test/datetime_keeper_test.dart

import 'package:test/test.dart';

import '../../lib/datetime_keeper.dart' show DatetimeKeeper;

void main() {
  group('DatetimeKeeper', () {
    late DatetimeKeeper datetimeKeeper;

    setUp(() {
      datetimeKeeper = DatetimeKeeper();
    });

    test('can be instantiated', () {
      expect(datetimeKeeper, isA<DatetimeKeeper>());
    });
  });
}
