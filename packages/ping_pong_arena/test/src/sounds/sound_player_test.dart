// packages/ping_pong_arena/test/src/sounds/sound_player_test.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/settings/arena_feedback.dart'
    show ArenaFeedback;
import 'package:ping_pong_arena/src/sounds/arena_sound.dart' show ArenaSound;
import 'package:ping_pong_arena/src/sounds/sound_player.dart' show SoundPlayer;

void main() {
  late List<String> played;
  late ArenaSound tick;
  late ArenaSound pop;

  setUp(() {
    played = [];
    tick = _Sound(() => played.add('tick'));
    pop = _Sound(() => played.add('pop'));
  });

  group('SoundPlayer', () {
    test('plays the collide and the exit sound', () {
      SoundPlayer(ArenaFeedback(collideSound: tick))
        ..playCollide()
        ..playExit(pop)
        ..playCollide();

      expect(played, ['tick', 'pop', 'tick']);
    });

    test('plays nothing where there is no sound', () {
      const SoundPlayer(ArenaFeedback())
        ..playCollide()
        ..playExit(null);

      expect(played, isEmpty);
    });

    test('the collide switch silences only the collide sound', () {
      SoundPlayer(ArenaFeedback(collideSound: tick, collideSoundOn: false))
        ..playCollide()
        ..playExit(pop);

      expect(played, ['pop']);
    });

    test('the exit switch silences only the exit sounds', () {
      SoundPlayer(ArenaFeedback(collideSound: tick, exitSoundOn: false))
        ..playCollide()
        ..playExit(pop);

      expect(played, ['tick']);
    });

    test('reports an error in a sound instead of throwing it', () {
      final errors = <Object>[];
      final original = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      addTearDown(() => FlutterError.onError = original);
      final broken = StateError('no player');

      const SoundPlayer(ArenaFeedback()).playExit(_Sound(() => throw broken));

      expect(errors, [broken]);
    });
  });
}

class _Sound implements ArenaSound {
  const _Sound(this._onPlay);

  final VoidCallback _onPlay;

  @override
  void play() => _onPlay();
}
