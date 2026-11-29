// packages/custom_widgets/test/src/anchored/anchored_test.dart

import 'package:custom_widgets/src/anchored/anchored.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const anchorKey = Key('anchor');
  const childKey = Key('child');
  const anchorExtent = 100.0;
  const childExtent = 20.0;
  const freeSpace = anchorExtent - childExtent;

  /// Pumps an [Anchored] whose anchor is a 100x100 box and whose child is a
  /// 20x20 box.
  ///
  /// Arguments arrive as runtime values so the `const` constructor is
  /// invoked at runtime and records an LCOV hit.
  Future<void> pumpAnchored(
    WidgetTester tester, {
    required Alignment alignment,
    Offset? offset,
  }) async {
    const anchor = SizedBox(
      key: anchorKey,
      width: anchorExtent,
      height: anchorExtent,
    );
    const child = SizedBox(
      key: childKey,
      width: childExtent,
      height: childExtent,
    );

    final anchored = offset == null
        ? Anchored(alignment: alignment, toAnchor: anchor, child: child)
        : Anchored(
            alignment: alignment,
            toAnchor: anchor,
            offset: offset,
            child: child,
          );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: anchored),
      ),
    );
  }

  /// The child's top-left corner relative to the anchor's top-left corner.
  Offset childOffsetInAnchor(WidgetTester tester) {
    return tester.getTopLeft(find.byKey(childKey)) -
        tester.getTopLeft(find.byKey(anchorKey));
  }

  Finder findStack() {
    return find.descendant(
      of: find.byType(Anchored),
      matching: find.byType(Stack),
    );
  }

  group('Anchored', () {
    test('offset defaults to Offset.zero', () {
      final alignment = Alignment.lerp(
        Alignment.center,
        Alignment.center,
        0,
      )!;
      final anchored = Anchored(
        alignment: alignment,
        toAnchor: const SizedBox(),
        child: const SizedBox(),
      );

      expect(anchored.offset, Offset.zero);
    });

    testWidgets('exposes the values it was constructed with', (tester) async {
      const offset = Offset(3, 4);

      await pumpAnchored(
        tester,
        alignment: Alignment.bottomLeft,
        offset: offset,
      );

      final anchored = tester.widget<Anchored>(find.byType(Anchored));

      expect(anchored.alignment, Alignment.bottomLeft);
      expect(anchored.offset, offset);
      expect(anchored.toAnchor.key, anchorKey);
      expect(anchored.child.key, childKey);
    });

    testWidgets('renders both the anchor and the child', (tester) async {
      await pumpAnchored(tester, alignment: Alignment.center);

      expect(find.byKey(anchorKey), findsOneWidget);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('sizes itself to the anchor', (tester) async {
      await pumpAnchored(tester, alignment: Alignment.center);

      expect(
        tester.getSize(find.byType(Anchored)),
        const Size(anchorExtent, anchorExtent),
      );
      expect(
        tester.getSize(findStack()),
        const Size(anchorExtent, anchorExtent),
      );
    });

    testWidgets('does not clip the child to the anchor', (tester) async {
      await pumpAnchored(tester, alignment: Alignment.center);

      expect(tester.widget<Stack>(findStack()).clipBehavior, Clip.none);
    });

    testWidgets('keeps the child at its own size', (tester) async {
      await pumpAnchored(tester, alignment: Alignment.center);

      expect(
        tester.getSize(find.byKey(childKey)),
        const Size(childExtent, childExtent),
      );
    });

    group('alignment', () {
      const alignments = <Alignment>[
        Alignment.topLeft,
        Alignment.topCenter,
        Alignment.topRight,
        Alignment.centerLeft,
        Alignment.center,
        Alignment.centerRight,
        Alignment.bottomLeft,
        Alignment.bottomCenter,
        Alignment.bottomRight,
      ];

      for (final alignment in alignments) {
        testWidgets('positions the child at $alignment', (tester) async {
          await pumpAnchored(tester, alignment: alignment);

          final expected = Offset(
            (alignment.x + 1) / 2 * freeSpace,
            (alignment.y + 1) / 2 * freeSpace,
          );

          expect(childOffsetInAnchor(tester), expected);
        });
      }
    });

    group('offset', () {
      testWidgets('leaves the aligned position alone when omitted', (
        tester,
      ) async {
        await pumpAnchored(tester, alignment: Alignment.center);

        expect(
          childOffsetInAnchor(tester),
          const Offset(freeSpace / 2, freeSpace / 2),
        );
      });

      testWidgets('nudges the child after alignment', (tester) async {
        await pumpAnchored(
          tester,
          alignment: Alignment.center,
          offset: const Offset(0, -8),
        );

        expect(
          childOffsetInAnchor(tester),
          const Offset(freeSpace / 2, freeSpace / 2 - 8),
        );
      });

      testWidgets('lets the child overhang the anchor', (tester) async {
        await pumpAnchored(
          tester,
          alignment: Alignment.topRight,
          offset: const Offset(10, -10),
        );

        final anchorRect = tester.getRect(find.byKey(anchorKey));
        final childRect = tester.getRect(find.byKey(childKey));

        expect(childOffsetInAnchor(tester), const Offset(freeSpace + 10, -10));
        expect(childRect.right, greaterThan(anchorRect.right));
        expect(childRect.top, lessThan(anchorRect.top));
      });

      testWidgets('repositions the child when rebuilt with a new offset', (
        tester,
      ) async {
        await pumpAnchored(tester, alignment: Alignment.topLeft);
        expect(childOffsetInAnchor(tester), Offset.zero);

        await pumpAnchored(
          tester,
          alignment: Alignment.topLeft,
          offset: const Offset(5, 7),
        );
        expect(childOffsetInAnchor(tester), const Offset(5, 7));
      });
    });
  });
}
