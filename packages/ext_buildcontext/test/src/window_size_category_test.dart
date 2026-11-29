// packages/ext_buildcontext/test/src/window_size_category_test.dart
import 'package:ext_buildcontext/src/window_size_category.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The mock is process-wide static state; never let it leak between tests.
  tearDown(WindowSizeCategory.setMock);

  /// Pumps a [MediaQuery] of the given [width] and returns what
  /// [WindowSizeCategory.of] resolves inside it.
  Future<WindowSizeCategory> pumpAndResolve(
    WidgetTester tester, {
    required double width,
  }) async {
    late WindowSizeCategory resolved;

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: Builder(
          builder: (context) {
            resolved = WindowSizeCategory.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    return resolved;
  }

  group('WindowSizeCategory', () {
    group('values', () {
      test('are ordered from narrowest to widest', () {
        expect(WindowSizeCategory.values, [
          WindowSizeCategory.compact,
          WindowSizeCategory.medium,
          WindowSizeCategory.expanded,
          WindowSizeCategory.large,
          WindowSizeCategory.extraLarge,
        ]);
      });

      test('carry their exclusive upper bounds', () {
        expect(WindowSizeCategory.compact.upperBound, 600);
        expect(WindowSizeCategory.medium.upperBound, 840);
        expect(WindowSizeCategory.expanded.upperBound, 1200);
        expect(WindowSizeCategory.large.upperBound, 1600);
        expect(WindowSizeCategory.extraLarge.upperBound, double.infinity);
      });

      test('have strictly increasing upper bounds', () {
        const values = WindowSizeCategory.values;

        for (var i = 1; i < values.length; i++) {
          expect(
            values[i].upperBound,
            greaterThan(values[i - 1].upperBound),
            reason: '${values[i]} must be wider than ${values[i - 1]}',
          );
        }
      });
    });

    group('fromWidth', () {
      const cases = <(double, WindowSizeCategory)>[
        (0, WindowSizeCategory.compact),
        (359.5, WindowSizeCategory.compact),
        (599.99, WindowSizeCategory.compact),
        (600, WindowSizeCategory.medium),
        (839.99, WindowSizeCategory.medium),
        (840, WindowSizeCategory.expanded),
        (1199.99, WindowSizeCategory.expanded),
        (1200, WindowSizeCategory.large),
        (1599.99, WindowSizeCategory.large),
        (1600, WindowSizeCategory.extraLarge),
        (100000, WindowSizeCategory.extraLarge),
        (double.infinity, WindowSizeCategory.extraLarge),
      ];

      for (final (width, expected) in cases) {
        test('resolves $width to $expected', () {
          expect(WindowSizeCategory.fromWidth(width), expected);
        });
      }

      test('throws an ArgumentError for a negative width', () {
        expect(
          () => WindowSizeCategory.fromWidth(-1),
          throwsA(
            isA<ArgumentError>()
                .having((e) => e.invalidValue, 'invalidValue', -1)
                .having((e) => e.name, 'name', 'width')
                .having(
                  (e) => e.message,
                  'message',
                  'must be a non-negative number',
                ),
          ),
        );
      });

      test('throws an ArgumentError for negative infinity', () {
        expect(
          () => WindowSizeCategory.fromWidth(double.negativeInfinity),
          throwsArgumentError,
        );
      });

      test('throws an ArgumentError for a NaN width', () {
        expect(
          () => WindowSizeCategory.fromWidth(double.nan),
          throwsA(
            isA<ArgumentError>()
                .having((e) => e.invalidValue, 'invalidValue', isNaN)
                .having((e) => e.name, 'name', 'width'),
          ),
        );
      });
    });

    group('setMock', () {
      test('overrides the class resolved by fromWidth', () {
        WindowSizeCategory.setMock(newMock: WindowSizeCategory.large);

        expect(WindowSizeCategory.fromWidth(0), WindowSizeCategory.large);
        expect(WindowSizeCategory.fromWidth(700), WindowSizeCategory.large);
        expect(
          WindowSizeCategory.fromWidth(double.infinity),
          WindowSizeCategory.large,
        );
      });

      test('can be replaced by a later mock', () {
        WindowSizeCategory.setMock(newMock: WindowSizeCategory.large);
        WindowSizeCategory.setMock(newMock: WindowSizeCategory.compact);

        expect(WindowSizeCategory.fromWidth(2000), WindowSizeCategory.compact);
      });

      test('is cleared when called without a mock', () {
        WindowSizeCategory.setMock(newMock: WindowSizeCategory.large);
        WindowSizeCategory.setMock();

        expect(WindowSizeCategory.fromWidth(0), WindowSizeCategory.compact);
      });

      test('does not bypass width validation', () {
        WindowSizeCategory.setMock(newMock: WindowSizeCategory.large);

        expect(() => WindowSizeCategory.fromWidth(-1), throwsArgumentError);
        expect(
          () => WindowSizeCategory.fromWidth(double.nan),
          throwsArgumentError,
        );
      });
    });

    group('of', () {
      const cases = <(double, WindowSizeCategory)>[
        (400, WindowSizeCategory.compact),
        (700, WindowSizeCategory.medium),
        (1000, WindowSizeCategory.expanded),
        (1400, WindowSizeCategory.large),
        (1920, WindowSizeCategory.extraLarge),
      ];

      for (final (width, expected) in cases) {
        testWidgets('resolves a $width dp wide window to $expected', (
          tester,
        ) async {
          expect(await pumpAndResolve(tester, width: width), expected);
        });
      }

      testWidgets('honours the mock', (tester) async {
        WindowSizeCategory.setMock(newMock: WindowSizeCategory.extraLarge);

        expect(
          await pumpAndResolve(tester, width: 400),
          WindowSizeCategory.extraLarge,
        );
      });
    });
  });
}
