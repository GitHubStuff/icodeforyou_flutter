// packages/datetime_keeper/test/fake_time_source.dart

/// A real-time source that tests move by hand.
class FakeTimeSource {
  /// Creates a source that reads [current] until it is moved.
  new(this.current);

  /// The time that [read] returns.
  DateTime current;

  /// How many times [read] has been called.
  int readCount = 0;

  /// Returns [current], as the real clock would.
  DateTime read() {
    readCount++;
    return current;
  }

  /// Lets [duration] of real time pass.
  void advance(Duration duration) => current = current.add(duration);
}
