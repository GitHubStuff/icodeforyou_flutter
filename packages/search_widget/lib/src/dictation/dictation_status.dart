// packages/search_widget/lib/src/dictation/dictation_status.dart

/// The state of dictation into a search field.
enum DictationStatus {
  /// Not dictating.
  idle,

  /// Waiting for permission or for the microphone to open.
  starting,

  /// The microphone is open.
  listening,

  /// The device cannot dictate, or permission was denied.
  unavailable;

  /// Whether a session is in progress.
  bool get isActive => this == starting || this == listening;
}
