// packages/sincewhen_widgets/test/src/glossary_edits/cubit/glossary_edit_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_widgets/src/glossary_edits/cubit/glossary_edit_state.dart';

void main() {
  group('GlossaryEditInitial', () {
    test('supports value equality', () {
      expect(
        const GlossaryEditInitial(),
        equals(const GlossaryEditInitial()),
      );
    });

    test('props are empty', () {
      expect(const GlossaryEditInitial().props, isEmpty);
    });
  });

  group('GlossaryEditColorRequest', () {
    test('supports value equality', () {
      // Constructed without const on purpose: a const invocation is
      // evaluated at compile time, so the constructor never runs and
      // LCOV reports it as unhit.
      expect(
        // ignore: prefer_const_constructors
        GlossaryEditColorRequest(),
        // ignore: prefer_const_constructors
        equals(GlossaryEditColorRequest()),
      );
    });

    test('props are empty', () {
      expect(const GlossaryEditColorRequest().props, isEmpty);
    });
  });
}
