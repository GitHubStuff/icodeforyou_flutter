// packages/ice_chip/test/src/ice_chip_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ice_chip/ice_chip.dart' show IceChip;

void main() {
  const lightBackground = Color(0xFFFFFFFF);
  const darkBackground = Color(0xFF000000);
  const borderWidth = 3.0;

  Future<void> pumpChip(
    WidgetTester tester,
    IceChip chip, {
    Brightness brightness = Brightness.light,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(body: Center(child: chip)),
      ),
    );
  }

  FilterChip filterChip(WidgetTester tester) =>
      tester.widget<FilterChip>(find.byType(FilterChip));

  group('IceChip', () {
    testWidgets('renders the supplied child as the label', (tester) async {
      const childKey = ValueKey<String>('child');

      await pumpChip(
        tester,
        IceChip(
          const Icon(Icons.ac_unit, key: childKey),
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () {},
        ),
      );

      expect(find.byKey(childKey), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('exposes child and leaves it null for text', (tester) async {
      const child = Icon(Icons.ac_unit);

      final withChild = IceChip(
        child,
        backgroundColor: lightBackground,
        showBorder: true,
        onPress: () {},
      );
      final withText = IceChip.text(
        'vanilla',
        backgroundColor: lightBackground,
        showBorder: true,
        onPress: () {},
      );

      expect(withChild.child, same(child));
      expect(withText.child, isNull);
    });

    testWidgets('fires onPress once per tap', (tester) async {
      var presses = 0;

      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () => presses++,
        ),
      );

      await tester.tap(find.byType(FilterChip));
      await tester.pump();

      expect(presses, 1);
    });

    testWidgets('pins the chip to a single unselected state', (tester) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () {},
        ),
      );

      final chip = filterChip(tester);

      expect(chip.selected, isFalse);
      expect(chip.showCheckmark, isFalse);
      expect(chip.shape, const StadiumBorder());
      expect(chip.backgroundColor, lightBackground);
      expect(chip.selectedColor, lightBackground);
    });
  });

  group('IceChip.text', () {
    testWidgets('upper-cases the label', (tester) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () {},
        ),
      );

      expect(find.text('VANILLA'), findsOneWidget);
      expect(find.text('vanilla'), findsNothing);
    });

    testWidgets('uses black text on a light background', (tester) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () {},
        ),
      );

      final text = tester.widget<Text>(find.text('VANILLA'));

      expect(text.style?.color, Colors.black);
    });

    testWidgets('uses white text on a dark background', (tester) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: darkBackground,
          showBorder: true,
          onPress: () {},
        ),
      );

      final text = tester.widget<Text>(find.text('VANILLA'));

      expect(text.style?.color, Colors.white);
    });

    test('asserts when the label is empty', () {
      expect(
        () => IceChip.text(
          '',
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () {},
        ),
        throwsAssertionError,
      );
    });
  });

  group('IceChip border', () {
    testWidgets('is black in a light theme', (tester) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: lightBackground,
          showBorder: true,
          onPress: () {},
        ),
      );

      final side = filterChip(tester).side;

      expect(side?.color, Colors.black);
      expect(side?.width, borderWidth);
    });

    testWidgets('is white in a dark theme', (tester) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: darkBackground,
          showBorder: true,
          onPress: () {},
        ),
        brightness: Brightness.dark,
      );

      final side = filterChip(tester).side;

      expect(side?.color, Colors.white);
      expect(side?.width, borderWidth);
    });

    testWidgets('is transparent but keeps its width when hidden', (
      tester,
    ) async {
      await pumpChip(
        tester,
        IceChip.text(
          'vanilla',
          backgroundColor: lightBackground,
          showBorder: false,
          onPress: () {},
        ),
      );

      final side = filterChip(tester).side;

      expect(side?.color, Colors.transparent);
      expect(side?.width, borderWidth);
    });
  });
}
