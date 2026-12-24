// packages/boundary_timer/lib/src/boundary_timer.dart
import 'dart:async';

import 'package:ext_datetime/ext_datetime.dart' show DateTimeUnit, ExtDateTime;

/// A self-correcting, boundary-aligned repeating timer.
///
/// Unlike [Timer.periodic], which fires every `interval` from an arbitrary
/// start, [BoundaryTimer] re-targets the next [DateTimeUnit] boundary on every
/// cycle. Each tick lands on the top of the next second/minute/hour/day, and
/// because the delay is recomputed from the current clock every time, slop in
/// one cycle never accumulates into the next.
///
/// A tick whose work overruns its window does not pile up: the next boundary is
/// only scheduled once the previous tick completes, so the timer skips rather
/// than queuing late callbacks.
///
/// Exactly one [Timer] is outstanding at a time, and [stop] cancels it
/// immediately — no dangling waits survive a stop. Stop it two ways:
/// * externally, by calling [stop];
/// * internally, by returning `false` from the `onTick` callback.
///
/// Every [start] begins a new run. A tick that is still in flight when its
/// run is stopped belongs to that finished run: whatever it returns or throws
/// afterwards can neither reschedule nor stop a run started in the meantime.
class BoundaryTimer {
  /// Creates a timer that fires on every [unit] boundary.
  ///
  /// [_onTick] runs on each boundary; returning `false` stops the timer. It may
  /// be synchronous or asynchronous. [_now] supplies the current time and is
  /// injectable so the timer can be driven by a fake clock in tests. [_onError]
  /// receives any error thrown by [_onTick]; the timer stops when a
  /// tick throws.
  BoundaryTimer({
    required this.unit,
    required this._onTick,
    DateTime Function()? now,
    this._onError,
  }) : _now = now ?? DateTime.now;

  /// The boundary the timer aligns each tick to.
  final DateTimeUnit unit;

  final FutureOr<bool> Function() _onTick;
  final DateTime Function() _now;
  final void Function(Object error, StackTrace stackTrace)? _onError;

  Timer? _timer;
  bool _running = false;

  /// Identifies the current run. Incremented by every [start] so a tick can
  /// tell whether the run that scheduled it is still the live one.
  int _run = 0;

  /// Whether the timer is currently scheduling ticks.
  bool get isActive => _running;

  /// Starts the timer. Has no effect if it is already active.
  void start() {
    if (_running) return;
    _running = true;
    _run++;
    _schedule();
  }

  /// Stops the timer, cancelling any pending wait. Safe to call when idle.
  void stop() {
    if (!_running) return;
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  void _schedule() {
    final run = _run;
    _timer = Timer(
      Duration(microseconds: _now().next(unit)),
      () => unawaited(_onBoundary(run)),
    );
  }

  /// Whether [run] is still the live run: it has not been stopped, and no
  /// later [start] has superseded it.
  bool _isLive(int run) => _running && run == _run;

  /// Runs one tick on behalf of [run].
  ///
  /// Only ever invoked by a live [Timer], and [stop] cancels that timer, so
  /// [run] is always live on entry. It can stop being live while [_onTick]
  /// executes — [stop] may be called, possibly followed by a new [start] —
  /// in which case the outcome of this tick is discarded: it must not
  /// schedule a second [Timer] alongside the new run's, nor stop that run.
  /// An error is still reported to [_onError] either way.
  Future<void> _onBoundary(int run) async {
    final bool shouldContinue;
    try {
      shouldContinue = await _onTick();
    } on Object catch (error, stackTrace) {
      if (_isLive(run)) _running = false;
      _onError?.call(error, stackTrace);
      return;
    }
    if (!_isLive(run)) return;
    if (!shouldContinue) {
      _running = false;
      return;
    }
    _schedule();
  }
}
