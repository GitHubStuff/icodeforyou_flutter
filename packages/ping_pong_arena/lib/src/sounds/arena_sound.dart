// packages/ping_pong_arena/lib/src/sounds/arena_sound.dart

/// A sound that the arena can play.
///
/// The app implements it with the audio package of its choice, so the
/// arena never handles a sound file or its path.
abstract interface class ArenaSound {
  /// Starts the sound and returns without waiting for it to end.
  ///
  /// It may be called again while the sound is still playing, so it
  /// decides whether sounds overlap.
  void play();
}
