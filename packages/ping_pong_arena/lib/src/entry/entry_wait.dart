// packages/ping_pong_arena/lib/src/entry/entry_wait.dart
import 'dart:math' show Random;

/// Picks the random wait before the next ball comes in.
///
/// It only picks the length; it does not do the waiting.
class EntryWait {
  /// Creates waits between [shortest] and [longest].
  ///
  /// Equal limits give the same wait every time. Pass a [random] to make
  /// the waits predictable in tests.
  EntryWait({
    this.shortest = defaultShortest,
    this.longest = defaultLongest,
    Random? random,
  }) : assert(shortest >= Duration.zero, 'shortest must not be negative'),
       assert(longest >= shortest, 'longest must not be below shortest'),
       _random = random ?? Random();

  /// The shortest wait unless overridden.
  static const Duration defaultShortest = Duration(milliseconds: 500);

  /// The longest wait unless overridden.
  static const Duration defaultLongest = Duration(milliseconds: 1500);

  /// The shortest wait [next] can return.
  final Duration shortest;

  /// The longest wait [next] can return.
  final Duration longest;

  final Random _random;

  /// Returns a new random wait.
  Duration next() => shortest + (longest - shortest) * _random.nextDouble();
}
