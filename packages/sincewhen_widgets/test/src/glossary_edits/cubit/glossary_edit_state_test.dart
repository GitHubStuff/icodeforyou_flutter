// packages/sincewhen_widgets/test/src/glossary_edits/cubit/glossary_edit_state_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show GlossaryItem;
import 'package:sincewhen_widgets/src/glossary_edits/cubit/glossary_edit_state.dart';

void main() {
  const item = GlossaryItem(
    id: 0,
    createdTimestamp: 1700000000000000,
    tag: 'WORK',
    colorArgb: 0xFF336699,
    descr: 'Work related items',
  );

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

  group('GlossaryEditSaving', () {
    test('is a GlossaryEditState', () {
      // Constructed without const so the constructor runs for LCOV.
      // ignore: prefer_const_constructors
      expect(GlossaryEditSaving(), isA<GlossaryEditState>());
    });

    test('supports value equality', () {
      expect(
        // ignore: prefer_const_constructors
        GlossaryEditSaving(),
        // ignore: prefer_const_constructors
        equals(GlossaryEditSaving()),
      );
    });

    test('props are empty', () {
      expect(const GlossaryEditSaving().props, isEmpty);
    });

    test('differs from the other payload-free states', () {
      expect(
        const GlossaryEditSaving(),
        isNot(const GlossaryEditInitial()),
      );
      expect(
        const GlossaryEditSaving(),
        isNot(const GlossaryEditColorRequest()),
      );
    });
  });

  group('GlossaryEditSaveFailure', () {
    test('is a GlossaryEditState', () {
      // ignore: prefer_const_constructors
      expect(GlossaryEditSaveFailure(item), isA<GlossaryEditState>());
    });

    test('exposes the rejected item', () {
      // ignore: prefer_const_constructors
      final state = GlossaryEditSaveFailure(item);

      expect(state.glossaryItem, item);
      expect(state.props, [item]);
    });

    test('supports value equality', () {
      expect(
        // ignore: prefer_const_constructors
        GlossaryEditSaveFailure(item),
        // ignore: prefer_const_constructors
        equals(GlossaryEditSaveFailure(item)),
      );
    });

    test('differs when the rejected item differs', () {
      expect(
        // ignore: prefer_const_constructors
        GlossaryEditSaveFailure(item),
        isNot(GlossaryEditSaveFailure(item.copyWith(tag: 'HOME'))),
      );
    });
  });
}
