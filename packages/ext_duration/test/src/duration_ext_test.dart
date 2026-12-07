// packages/extensions/test/duration/duration_ext_test.dart

import 'package:ext_duration/ext_duration.dart' show DurationExt;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DurationExt', () {
    test('animate is the 200ms minimum animation duration', () {
      expect(DurationExt.animate, const Duration(milliseconds: 200));
    });
  });
}
