// packages/ping_pong_arena/test/src/entry/entry_spot_test.dart

import 'dart:math' show Random;
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/entry/entry_spot.dart' show EntrySpot;

/// Returns the given values from [nextDouble], over and over, and counts
/// the calls.
class _ScriptedRandom extends Fake implements Random {
  _ScriptedRandom(this._values);

  final List<double> _values;
  int calls = 0;

  @override
  double nextDouble() => _values[calls++ % _values.length];
}

BallState _ballAt(Offset center, {double radius = 10}) => BallState(
  id: 907,
  radius: radius,
  speed: 50,
  center: center,
  velocity: Offset.zero,
);

void main() {
  const bounds = Size(100, 60);

  group('EntrySpot', () {
    test('tries 25 places by default', () {
      expect(EntrySpot().tries, 25);
    });

    test('rejects fewer than one try', () {
      expect(() => EntrySpot(tries: 0), throwsAssertionError);
    });

    test('places the center within the free area', () {
      final spot = EntrySpot(random: _ScriptedRandom([0.5, 0.25]));

      expect(
        spot.find(radius: 10, bounds: bounds, others: []),
        const Offset(50, 20),
      );
    });

    test('fits a ball that exactly fills the arena', () {
      expect(
        EntrySpot().find(radius: 10, bounds: const Size(20, 20), others: []),
        const Offset(10, 10),
      );
    });

    test('returns null without trying when the ball is too wide', () {
      final random = _ScriptedRandom([0.5]);

      expect(
        EntrySpot(random: random)
            .find(radius: 10, bounds: const Size(15, 100), others: []),
        isNull,
      );
      expect(random.calls, 0);
    });

    test('returns null without trying when the ball is too tall', () {
      final random = _ScriptedRandom([0.5]);

      expect(
        EntrySpot(random: random)
            .find(radius: 10, bounds: const Size(100, 15), others: []),
        isNull,
      );
      expect(random.calls, 0);
    });

    test('tries again when a place is taken', () {
      final random = _ScriptedRandom([0.5, 0.5, 0, 0]);

      expect(
        EntrySpot(random: random).find(
          radius: 10,
          bounds: bounds,
          others: [_ballAt(const Offset(50, 30))],
        ),
        const Offset(10, 10),
      );
      expect(random.calls, 4);
    });

    test('checks every other ball', () {
      final random = _ScriptedRandom([0, 0, 0.5, 0.5, 1, 1]);

      expect(
        EntrySpot(random: random).find(
          radius: 10,
          bounds: bounds,
          others: [
            _ballAt(const Offset(10, 10)),
            _ballAt(const Offset(50, 30)),
          ],
        ),
        const Offset(90, 50),
      );
    });

    test('allows a place that only touches another ball', () {
      final spot = EntrySpot(tries: 1, random: _ScriptedRandom([0.5, 0.5]));

      expect(
        spot.find(
          radius: 10,
          bounds: bounds,
          others: [_ballAt(const Offset(75, 30), radius: 15)],
        ),
        const Offset(50, 30),
      );
    });

    test('returns null once every try is used up', () {
      final random = _ScriptedRandom([0.5]);

      expect(
        EntrySpot(tries: 3, random: random).find(
          radius: 10,
          bounds: bounds,
          others: [_ballAt(const Offset(50, 30))],
        ),
        isNull,
      );
      expect(random.calls, 6);
    });
  });
}
