// packages/sincewhen_screens/test/src/glossary_edits/cubit/glossary_edit_state_test.dart

// The states are built without `const` on purpose. A `const` instance is
// canonicalized at compile time, so its constructor never runs and LCOV
// reports the constructor line as missed. It would also make the equality
// tests compare an object with itself.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/widgets.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:sincewhen_widgets/src/glossary_edits/cubit/glossary_edit_state.dart';

void main() {
  const red = Color(0xFFFF0000);
  const green = Color(0xFF00FF00);
  const colorArgb = 0xFFFF0000;
  const otherColorArgb = 0xFF00FF00;
  const timestamp = 1700000000000000;
  const otherTimestamp = 1700000000000001;

  group('GlossaryEditInitial', () {
    test('is a GlossaryEditState', () {
      expect(GlossaryEditInitial(), isA<GlossaryEditState>());
    });

    test('supports value equality', () {
      expect(GlossaryEditInitial(), equals(GlossaryEditInitial()));
      expect(
        GlossaryEditInitial().hashCode,
        GlossaryEditInitial().hashCode,
      );
    });

    test('props are empty', () {
      expect(GlossaryEditInitial().props, isEmpty);
    });

    test('differs from the other states', () {
      expect(GlossaryEditInitial(), isNot(GlossaryEditColorRequest()));
    });
  });

  group('GlossaryEditColorRequest', () {
    test('is a GlossaryEditState', () {
      expect(GlossaryEditColorRequest(), isA<GlossaryEditState>());
    });

    test('supports value equality', () {
      expect(
        GlossaryEditColorRequest(),
        equals(GlossaryEditColorRequest()),
      );
      expect(
        GlossaryEditColorRequest().hashCode,
        GlossaryEditColorRequest().hashCode,
      );
    });

    test('props are empty', () {
      expect(GlossaryEditColorRequest().props, isEmpty);
    });

    test('differs from the other states', () {
      expect(GlossaryEditColorRequest(), isNot(GlossaryEditInitial()));
    });
  });

  group('GlossaryEditColorList', () {
    test('is a GlossaryEditState', () {
      expect(GlossaryEditColorList(const [red]), isA<GlossaryEditState>());
    });

    test('keeps the color list it is given', () {
      final colorList = [red, green];

      expect(GlossaryEditColorList(colorList).colorList, same(colorList));
    });

    test('props hold the color list', () {
      final colorList = [red, green];

      expect(GlossaryEditColorList(colorList).props, [colorList]);
    });

    test('supports value equality', () {
      expect(
        GlossaryEditColorList(const [red, green]),
        equals(GlossaryEditColorList(const [red, green])),
      );
      expect(
        GlossaryEditColorList(const [red, green]).hashCode,
        GlossaryEditColorList(const [red, green]).hashCode,
      );
    });

    test('differs when the colors differ', () {
      expect(
        GlossaryEditColorList(const [red, green]),
        isNot(GlossaryEditColorList(const [red])),
      );
    });

    test('differs when the color order differs', () {
      expect(
        GlossaryEditColorList(const [red, green]),
        isNot(GlossaryEditColorList(const [green, red])),
      );
    });
  });

  group('GlossaryEditPopover', () {
    test('is a GlossaryEditState', () {
      expect(
        GlossaryEditPopover(colorArgb, timestamp),
        isA<GlossaryEditState>(),
      );
    });

    test('keeps the color and timestamp it is given', () {
      final state = GlossaryEditPopover(colorArgb, timestamp);

      expect(state.colorArgb, colorArgb);
      expect(state.timestamp, timestamp);
    });

    test('props hold the color then the timestamp', () {
      expect(
        GlossaryEditPopover(colorArgb, timestamp).props,
        [colorArgb, timestamp],
      );
    });

    test('supports value equality', () {
      expect(
        GlossaryEditPopover(colorArgb, timestamp),
        equals(GlossaryEditPopover(colorArgb, timestamp)),
      );
      expect(
        GlossaryEditPopover(colorArgb, timestamp).hashCode,
        GlossaryEditPopover(colorArgb, timestamp).hashCode,
      );
    });

    test('differs when the color differs', () {
      expect(
        GlossaryEditPopover(colorArgb, timestamp),
        isNot(GlossaryEditPopover(otherColorArgb, timestamp)),
      );
    });

    test('differs when the timestamp differs', () {
      expect(
        GlossaryEditPopover(colorArgb, timestamp),
        isNot(GlossaryEditPopover(colorArgb, otherTimestamp)),
      );
    });
  });
}
