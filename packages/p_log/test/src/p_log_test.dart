// packages/p_log/test/src/p_log_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:p_log/src/p_log.dart' show PLog;

typedef _Log = void Function(String message, {String tag});

void main() {
  group('PLog', () {
    test('can be instantiated', () {
      expect(PLog(), isA<PLog>());
    });

    const levels = <String, _Log>{'d': PLog.d, 'e': PLog.e, 't': PLog.t};

    for (final MapEntry(key: name, value: log) in levels.entries) {
      group(name, () {
        test('logs with its default tag', () {
          expect(() => log('message'), returnsNormally);
        });

        test('logs an empty message', () {
          expect(() => log(''), returnsNormally);
        });

        // Tags are cut or padded to three characters.
        for (final tag in ['', 'A', 'ABC', 'ABCDEF']) {
          test('accepts the tag "$tag"', () {
            expect(() => log('message', tag: tag), returnsNormally);
          });
        }
      });
    }

    const demos = <String, void Function()>{
      'demo': PLog.demo,
      'demoColor': PLog.demoColor,
      'demoProperties': PLog.demoProperties,
    };

    for (final MapEntry(key: name, value: demo) in demos.entries) {
      test('$name runs without an error', () {
        expect(demo, returnsNormally);
      });
    }
  });
}
