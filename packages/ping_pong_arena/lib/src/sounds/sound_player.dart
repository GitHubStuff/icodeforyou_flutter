// packages/ping_pong_arena/lib/src/sounds/sound_player.dart
import 'package:flutter/foundation.dart'
    show ErrorDescription, FlutterError, FlutterErrorDetails;
import 'package:ping_pong_arena/src/settings/arena_feedback.dart'
    show ArenaFeedback;
import 'package:ping_pong_arena/src/sounds/arena_sound.dart' show ArenaSound;

/// Plays the sounds of an arena whose switch is on.
class SoundPlayer {
  /// Creates a player that follows these [ArenaFeedback] settings.
  const SoundPlayer(this._feedback);

  final ArenaFeedback _feedback;

  /// Plays the arena's sound for two balls hitting each other.
  void playCollide() {
    if (_feedback.collideSoundOn) _play(_feedback.collideSound);
  }

  /// Plays [exitSound], the own sound of a ball that starts to leave.
  void playExit(ArenaSound? exitSound) {
    if (_feedback.exitSoundOn) _play(exitSound);
  }

  /// Reports an error in the app's sound, so that it cannot stop the balls.
  void _play(ArenaSound? sound) {
    try {
      sound?.play();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'ping_pong_arena',
          context: ErrorDescription('while playing a sound'),
        ),
      );
    }
  }
}
