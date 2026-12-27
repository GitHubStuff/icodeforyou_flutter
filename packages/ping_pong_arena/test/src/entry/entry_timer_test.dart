// packages/ping_pong_arena/test/src/entry/entry_timer_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/entry/entry_timer.dart' show EntryTimer;
import 'package:ping_pong_arena/src/entry/entry_wait.dart' show EntryWait;

void main() {
  group('EntryTimer', () {
    const second = Duration(seconds: 1);
    late EntryTimer timer;

    setUp(
      () => timer = EntryTimer(EntryWait(shortest: second, longest: second)),
    );

    test('is up from the beginning', () {
      expect(timer.isUp, isTrue);
    });

    test('is up again once the whole wait has passed', () {
      timer
        ..restart()
        ..advance(const Duration(milliseconds: 999));
      expect(timer.isUp, isFalse);

      timer.advance(const Duration(milliseconds: 1));
      expect(timer.isUp, isTrue);
    });

    test('time that passed before a wait does not shorten it', () {
      timer
        ..advance(second * 10)
        ..restart();

      expect(timer.isUp, isFalse);
    });

    test('clear ends the wait', () {
      timer
        ..restart()
        ..clear();

      expect(timer.isUp, isTrue);
    });
  });
}
