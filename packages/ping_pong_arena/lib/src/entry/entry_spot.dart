// packages/ping_pong_arena/lib/src/entry/entry_spot.dart
import 'dart:math' show Random;
import 'dart:ui' show Offset, Size;

import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;

/// Finds a random free place for a new ball.
class EntrySpot {
  /// Creates a finder that tries up to [tries] random places.
  ///
  /// Pass a [random] to make the places predictable in tests.
  EntrySpot({this.tries = defaultTries, Random? random})
    : assert(tries >= 1, 'tries must be at least 1'),
      _random = random ?? Random();

  /// How many places are tried unless overridden.
  static const int defaultTries = 25;

  /// How many random places [find] tries before giving up.
  final int tries;

  final Random _random;

  /// Returns a center for a ball of [radius] that lies fully inside
  /// [bounds] and overlaps none of the [others].
  ///
  /// Returns `null` if no such place was found, or if the ball is too big
  /// for [bounds].
  Offset? find({
    required double radius,
    required Size bounds,
    required Iterable<BallState> others,
  }) {
    final freeWidth = bounds.width - 2 * radius;
    final freeHeight = bounds.height - 2 * radius;
    if (freeWidth < 0 || freeHeight < 0) return null;

    for (var attempt = 0; attempt < tries; attempt++) {
      final center = Offset(
        radius + _random.nextDouble() * freeWidth,
        radius + _random.nextDouble() * freeHeight,
      );
      if (_isFree(center, radius, others)) return center;
    }
    return null;
  }

  bool _isFree(Offset center, double radius, Iterable<BallState> others) =>
      others.every(
        (other) => (center - other.center).distance >= radius + other.radius,
      );
}
