// packages/ping_pong_arena/lib/src/settings/arena_rules.dart
import 'package:ping_pong_arena/src/entry/entry_spot.dart' show EntrySpot;
import 'package:ping_pong_arena/src/entry/entry_wait.dart' show EntryWait;
import 'package:ping_pong_arena/src/exit/exit_timer.dart' show ExitTimer;

/// How the balls of an arena behave.
///
/// Only holds the settings. Sound and haptics are not among them.
class ArenaRules {
  /// Creates the rules; anything left out uses its default.
  ///
  /// [EntryWait] and [ExitTimer] check the durations they are given.
  const ArenaRules({
    this.maxBalls,
    this.speed = defaultSpeed,
    this.shortestWait = EntryWait.defaultShortest,
    this.longestWait = EntryWait.defaultLongest,
    this.spotTries = EntrySpot.defaultTries,
    this.exitLimit = ExitTimer.defaultLimit,
  }) : assert(maxBalls == null || maxBalls >= 1, 'maxBalls must be at least 1'),
       assert(speed >= 0, 'speed must not be negative'),
       assert(spotTries >= 1, 'spotTries must be at least 1');

  /// The arena's speed unless overridden, in logical pixels per second.
  static const double defaultSpeed = 120;

  /// The most balls on screen at once, or `null` for no maximum.
  ///
  /// A ball that is leaving counts until it is gone.
  final int? maxBalls;

  /// Speed of every ball without its own, in logical pixels per second.
  final double speed;

  /// The shortest random wait before the next ball comes in.
  final Duration shortestWait;

  /// The longest random wait before the next ball comes in.
  final Duration longestWait;

  /// How many random places are tried for a new ball before it has to wait.
  final int spotTries;

  /// How long the arena may go without a ball leaving, while another
  /// waits, before the oldest ball is made to leave.
  final Duration exitLimit;
}
