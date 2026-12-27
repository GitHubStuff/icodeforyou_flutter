// packages/ping_pong_arena/lib/src/settings/arena_feedback.dart
import 'package:ping_pong_arena/src/sounds/arena_sound.dart' show ArenaSound;

/// The sound and haptic settings of an arena.
///
/// Only holds the settings; it plays nothing itself. How the balls move
/// does not depend on any of them.
class ArenaFeedback {
  /// Creates the settings; anything left out uses its default.
  const ArenaFeedback({
    this.hapticsOn = true,
    this.collideSound,
    this.collideSoundOn = true,
    this.exitSoundOn = true,
  });

  /// Whether tapping a ball may fire its haptic.
  final bool hapticsOn;

  /// The sound for two balls hitting each other, or `null` for none.
  ///
  /// Hitting a wall is always silent.
  final ArenaSound? collideSound;

  /// Whether [collideSound] may play.
  final bool collideSoundOn;

  /// Whether a ball's own exit sound may play.
  final bool exitSoundOn;
}
