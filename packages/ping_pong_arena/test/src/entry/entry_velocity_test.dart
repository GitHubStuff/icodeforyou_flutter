// packages/ping_pong_arena/test/src/entry/entry_velocity_test.dart

import 'dart:math' show Random;

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/entry/entry_velocity.dart'
    show EntryVelocity;

/// Always returns the same value from [nextDouble].
class _FixedRandom extends Fake implements Random {
  _FixedRandom(this._value);

  final double _value;

  @override
  double nextDouble() => _value;
}

void main() {
  group('EntryVelocity', () {
    test('turns the random value into a direction on the full circle', () {
      const directions = [
        (0.0, Offset(50, 0)),
        (0.25, Offset(0, 50)),
        (0.5, Offset(-50, 0)),
        (0.75, Offset(0, -50)),
      ];

      for (final (value, expected) in directions) {
        final velocity = EntryVelocity(random: _FixedRandom(value))
            .next(speed: 50);

        expect(velocity.dx, closeTo(expected.dx, 1e-9));
        expect(velocity.dy, closeTo(expected.dy, 1e-9));
      }
    });

    test('keeps the speed and varies the direction', () {
      final velocity = EntryVelocity(random: Random(1));
      final picks = [for (var i = 0; i < 1000; i++) velocity.next(speed: 120)];

      for (final pick in picks) {
        expect(pick.distance, closeTo(120, 1e-9));
      }
      // Every quarter of the circle comes up.
      expect({
        for (final pick in picks) (pick.dx > 0, pick.dy > 0),
      }, hasLength(4));
    });

    test('a speed of zero stands still', () {
      expect(EntryVelocity().next(speed: 0).distance, 0);
    });

    test('rejects a negative speed', () {
      expect(() => EntryVelocity().next(speed: -1), throwsAssertionError);
    });
  });
}
