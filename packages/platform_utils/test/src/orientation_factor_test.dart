// packages/platform_utils/test/src/orientation_factor_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_utils/platform_utils.dart' show OrientationFactor;

void main() {
  const portraitSize = Size(400, 800);
  const landscapeSize = Size(800, 400);
  const squareSize = Size(600, 600);

  /// Pumps a [MediaQuery] reporting [size] and returns what
  /// [OrientationFactor.of] resolves beneath it.
  Future<Orientation> pumpAndResolve(WidgetTester tester, Size size) async {
    late Orientation resolved;

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: size),
        child: Builder(
          builder: (context) {
            resolved = OrientationFactor.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    return resolved;
  }

  group('OrientationFactor', () {
    // The override is static and outlives a test case; always clear it.
    tearDown(OrientationFactor.setOrientation);

    group('from', () {
      test('resolves portrait when the window is taller than it is wide', () {
        expect(
          OrientationFactor.from(portraitSize),
          equals(Orientation.portrait),
        );
      });

      test('resolves landscape when the window is wider than it is tall', () {
        expect(
          OrientationFactor.from(landscapeSize),
          equals(Orientation.landscape),
        );
      });

      test('resolves portrait for a square window', () {
        expect(
          OrientationFactor.from(squareSize),
          equals(Orientation.portrait),
        );
      });

      test('resolves landscape when width exceeds height by a fraction', () {
        expect(
          OrientationFactor.from(const Size(600.5, 600)),
          equals(Orientation.landscape),
        );
      });

      test('resolves portrait for an empty window', () {
        expect(
          OrientationFactor.from(Size.zero),
          equals(Orientation.portrait),
        );
      });

      test('matches MediaQueryData.orientation for the same size', () {
        const sizes = <Size>[portraitSize, landscapeSize, squareSize];

        for (final size in sizes) {
          expect(
            OrientationFactor.from(size),
            equals(MediaQueryData(size: size).orientation),
            reason: '$size must agree with the framework definition',
          );
        }
      });
    });

    group('setOrientation', () {
      test('landscape override wins over portrait geometry', () {
        OrientationFactor.setOrientation(to: Orientation.landscape);

        expect(
          OrientationFactor.from(portraitSize),
          equals(Orientation.landscape),
        );
      });

      test('portrait override wins over landscape geometry', () {
        OrientationFactor.setOrientation(to: Orientation.portrait);

        expect(
          OrientationFactor.from(landscapeSize),
          equals(Orientation.portrait),
        );
      });

      test('a later override replaces an earlier one', () {
        OrientationFactor.setOrientation(to: Orientation.landscape);
        OrientationFactor.setOrientation(to: Orientation.portrait);

        expect(
          OrientationFactor.from(landscapeSize),
          equals(Orientation.portrait),
        );
      });

      test('calling with no argument clears the override', () {
        OrientationFactor.setOrientation(to: Orientation.landscape);
        OrientationFactor.setOrientation();

        expect(
          OrientationFactor.from(portraitSize),
          equals(Orientation.portrait),
        );
      });

      test('passing null clears the override', () {
        OrientationFactor.setOrientation(to: Orientation.portrait);
        // Explicit null is the behaviour under test.
        // ignore: avoid_redundant_argument_values
        OrientationFactor.setOrientation(to: null);

        expect(
          OrientationFactor.from(landscapeSize),
          equals(Orientation.landscape),
        );
      });
    });

    group('of', () {
      testWidgets('resolves portrait from the ambient MediaQuery', (
        tester,
      ) async {
        expect(
          await pumpAndResolve(tester, portraitSize),
          equals(Orientation.portrait),
        );
      });

      testWidgets('resolves landscape from the ambient MediaQuery', (
        tester,
      ) async {
        expect(
          await pumpAndResolve(tester, landscapeSize),
          equals(Orientation.landscape),
        );
      });

      testWidgets('resolves again when the MediaQuery size changes', (
        tester,
      ) async {
        expect(
          await pumpAndResolve(tester, portraitSize),
          equals(Orientation.portrait),
        );
        expect(
          await pumpAndResolve(tester, landscapeSize),
          equals(Orientation.landscape),
        );
      });

      testWidgets('honors the override over the ambient MediaQuery', (
        tester,
      ) async {
        OrientationFactor.setOrientation(to: Orientation.landscape);

        expect(
          await pumpAndResolve(tester, portraitSize),
          equals(Orientation.landscape),
        );
      });
    });
  });
}
