// packages/ping_pong_arena/test/src/balls/ball_queue_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_queue.dart';

void main() {
  group('BallQueue', () {
    late BallQueue queue;

    setUp(() => queue = BallQueue());

    test('starts empty', () {
      expect(queue.ids, isEmpty);
    });

    test('keeps ids in the order they were added, not by value', () {
      queue
        ..add(907)
        ..add(12)
        ..add(455);

      expect(queue.ids.toList(), [907, 12, 455]);
    });

    test('refuses an id that already waits and keeps its place', () {
      queue
        ..add(907)
        ..add(12);

      expect(queue.add(907), isFalse);
      expect(queue.ids.toList(), [907, 12]);
    });

    test('first puts an id at the front and keeps the order of the rest', () {
      queue
        ..add(907)
        ..add(12);

      expect(queue.add(455, first: true), isTrue);
      expect(queue.ids.toList(), [455, 907, 12]);
    });

    test('the last id added as first goes before earlier ones', () {
      queue
        ..add(907, first: true)
        ..add(12, first: true);

      expect(queue.ids.toList(), [12, 907]);
    });

    test('first does not move an id that already waits', () {
      queue
        ..add(907)
        ..add(12);

      expect(queue.add(12, first: true), isFalse);
      expect(queue.ids.toList(), [907, 12]);
    });

    test('ids already handed out show an id added as first', () {
      queue.add(907);
      final ids = queue.ids;
      queue.add(12, first: true);

      expect(ids.toList(), [12, 907]);
    });

    test('removes an id from anywhere and keeps the order of the rest', () {
      queue
        ..add(907)
        ..add(12)
        ..add(455);

      expect(queue.remove(12), isTrue);
      expect(queue.ids.toList(), [907, 455]);
    });

    test('ignores removing an id that is not waiting', () {
      queue.add(907);

      expect(queue.remove(12), isFalse);
      expect(queue.ids.toList(), [907]);
    });

    test('an id that left and is added again joins the back', () {
      queue
        ..add(907)
        ..add(12)
        ..remove(907);

      expect(queue.add(907), isTrue);
      expect(queue.ids.toList(), [12, 907]);
    });

    test('clear empties the queue', () {
      queue
        ..add(907)
        ..add(12)
        ..clear();

      expect(queue.ids, isEmpty);
    });

    test('ids cannot be changed from outside', () {
      queue.add(907);

      expect(() => queue.ids.add(12), throwsUnsupportedError);
      expect(() => queue.ids.remove(907), throwsUnsupportedError);
    });
  });
}
