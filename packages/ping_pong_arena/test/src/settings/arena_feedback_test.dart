// packages/ping_pong_arena/test/src/settings/arena_feedback_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/settings/arena_feedback.dart'
    show ArenaFeedback;
import 'package:ping_pong_arena/src/sounds/arena_sound.dart' show ArenaSound;

void main() {
  group('ArenaFeedback', () {
    test('has everything on and no collision sound by default', () {
      // Not const, so that the constructor runs and is covered.
      // ignore: prefer_const_constructors
      final feedback = ArenaFeedback();

      expect(feedback.hapticsOn, isTrue);
      expect(feedback.collideSound, isNull);
      expect(feedback.collideSoundOn, isTrue);
      expect(feedback.exitSoundOn, isTrue);
    });

    test('keeps the values it is given', () {
      const feedback = ArenaFeedback(
        hapticsOn: false,
        collideSound: _Sound.tick,
        collideSoundOn: false,
        exitSoundOn: false,
      );

      expect(feedback.hapticsOn, isFalse);
      expect(feedback.collideSound, _Sound.tick);
      expect(feedback.collideSoundOn, isFalse);
      expect(feedback.exitSoundOn, isFalse);
    });
  });
}

/// An app's sounds, listed in an enum.
enum _Sound implements ArenaSound {
  tick;

  @override
  void play() {}
}
