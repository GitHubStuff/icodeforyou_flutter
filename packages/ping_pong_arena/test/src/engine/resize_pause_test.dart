// packages/ping_pong_arena/test/src/engine/resize_pause_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/engine/resize_pause.dart' show ResizePause;

void main() {
  group('ResizePause', () {
    const almost = Duration(milliseconds: 249);
    const rest = Duration(milliseconds: 1);
    late ResizePause pause;

    setUp(() => pause = ResizePause());

    test('is not active until the size changes', () {
      expect(pause.isActive, isFalse);
    });

    test('lasts until the size has settled', () {
      pause
        ..restart()
        ..advance(almost);
      expect(pause.isActive, isTrue);

      pause.advance(rest);
      expect(pause.isActive, isFalse);
    });

    test('starts over with every change', () {
      pause
        ..restart()
        ..advance(almost)
        ..restart()
        ..advance(almost);

      expect(pause.isActive, isTrue);
    });
  });
}
