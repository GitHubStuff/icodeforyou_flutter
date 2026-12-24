// packages/contextual_reveal/test/src/contextual_reveal_presentation_test.dart
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualRevealPresentation;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContextualRevealPresentation', () {
    test('offers the four surfaces in declaration order', () {
      expect(ContextualRevealPresentation.values, [
        ContextualRevealPresentation.popover,
        ContextualRevealPresentation.dialog,
        ContextualRevealPresentation.bottomSheet,
        ContextualRevealPresentation.page,
      ]);
    });
  });
}
