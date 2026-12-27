// packages/ping_pong_arena/test/src/settings/arena_rules_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/settings/arena_rules.dart' show ArenaRules;

void main() {
  group('ArenaRules', () {
    test('has the agreed defaults', () {
      const rules = ArenaRules();

      expect(rules.maxBalls, isNull);
      expect(rules.speed, 120);
      expect(rules.shortestWait, const Duration(milliseconds: 500));
      expect(rules.longestWait, const Duration(milliseconds: 1500));
      expect(rules.spotTries, 25);
      expect(rules.exitLimit, const Duration(minutes: 5));
    });

    test('keeps the values it is given', () {
      const rules = ArenaRules(
        maxBalls: 8,
        speed: 60,
        shortestWait: Duration(seconds: 1),
        longestWait: Duration(seconds: 2),
        spotTries: 10,
        exitLimit: Duration(minutes: 1),
      );

      expect(rules.maxBalls, 8);
      expect(rules.speed, 60);
      expect(rules.shortestWait, const Duration(seconds: 1));
      expect(rules.longestWait, const Duration(seconds: 2));
      expect(rules.spotTries, 10);
      expect(rules.exitLimit, const Duration(minutes: 1));
    });

    test('accepts the lowest values allowed', () {
      // Not const, so that the constructor runs and is covered.
      final lowest = [1, 0].first;
      final rules = ArenaRules(maxBalls: lowest, speed: 0, spotTries: lowest);

      expect(rules.maxBalls, 1);
      expect(rules.speed, 0);
      expect(rules.spotTries, 1);
    });

    test('rejects a maximum below one ball', () {
      expect(() => ArenaRules(maxBalls: 0), throwsAssertionError);
    });

    test('rejects a negative speed', () {
      expect(() => ArenaRules(speed: -1), throwsAssertionError);
    });

    test('rejects fewer than one try', () {
      expect(() => ArenaRules(spotTries: 0), throwsAssertionError);
    });
  });
}
