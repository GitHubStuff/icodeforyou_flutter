// packages/ping_pong_arena/lib/src/entry/entry_velocity.dart
import 'dart:math' show Random, pi;
import 'dart:ui' show Offset;

/// Sends a new ball off in a random direction at its own speed.
class EntryVelocity {
  /// Creates a picker of random directions.
  ///
  /// Pass a [random] to make the directions predictable in tests.
  EntryVelocity({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Returns a velocity of [speed] in a new random direction.
  ///
  /// Every direction is equally likely. A [speed] of zero gives a ball that
  /// stands still.
  Offset next({required double speed}) {
    assert(speed >= 0, 'speed must not be negative');
    return Offset.fromDirection(_random.nextDouble() * 2 * pi, speed);
  }
}
