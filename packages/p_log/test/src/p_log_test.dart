// packages/p_log/test/src/p_log_test.dart

import 'package:test/test.dart';

import '../../lib/p_log.dart' show PLog;

void main() {
  group('PLog', () {
    late PLog pLog;

    setUp(() {
      pLog = PLog();
    });

    test('can be instantiated', () {
      expect(pLog, isA<PLog>());
    });
  });
}
