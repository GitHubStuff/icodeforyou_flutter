// packages/ping_pong_arena/lib/src/engine/arena_clock.dart
import 'package:flutter/scheduler.dart' show Ticker, TickerProvider;

/// Reports on every frame how much time has passed since the last one.
///
/// It pauses by itself while the app or the arena cannot be seen.
class ArenaClock {
  /// Creates a clock that stands still until [start].
  ArenaClock(TickerProvider vsync, this._onStep) {
    _ticker = vsync.createTicker(_tick);
  }

  /// The most time a single step can take.
  ///
  /// After a hiccup or a pause the balls carry on from where they were,
  /// instead of jumping ahead.
  static const Duration longestStep = Duration(milliseconds: 50);

  final void Function(Duration elapsed) _onStep;
  late final Ticker _ticker;

  Duration _last = Duration.zero;

  /// Lets the time pass. Does nothing if it already does.
  void start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  /// Stands still until [start].
  void stop() => _ticker.stop();

  /// Releases the clock. It cannot be used after this.
  void dispose() => _ticker.dispose();

  void _tick(Duration now) {
    final elapsed = now - _last;
    _last = now;
    _onStep(elapsed < longestStep ? elapsed : longestStep);
  }
}
