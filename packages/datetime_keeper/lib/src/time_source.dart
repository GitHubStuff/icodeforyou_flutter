// packages/datetime_keeper/lib/src/time_source.dart

/// Returns the current real time.
///
/// Tests can pass their own function to control time without waiting.
typedef TimeSource = DateTime Function();
