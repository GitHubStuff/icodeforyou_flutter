// packages/animated_checkbox/test/src/animated_checkbox_coverage_test.dart

import 'package:animated_checkbox/animated_checkbox.dart' show AnimatedCheckbox;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget host(AnimatedCheckbox checkbox) => MaterialApp(
    home: Scaffold(body: Center(child: checkbox)),
  );

  group('AnimatedCheckbox', () {
    testWidgets('draws in and reports completion with draw == true', (
      tester,
    ) async {
      bool? completedWith;

      await tester.pumpWidget(
        host(
          AnimatedCheckbox(
            draw: true,
            onAnimationComplete: (draw) => completedWith = draw,
          ),
        ),
      );

      expect(find.byType(AnimatedCheckbox), findsOneWidget);

      await tester.pumpAndSettle();

      expect(completedWith, isTrue);
    });

    testWidgets('dissolves out and reports completion with draw == false', (
      tester,
    ) async {
      bool? completedWith;

      await tester.pumpWidget(
        host(
          AnimatedCheckbox(
            draw: true,
            onAnimationComplete: (draw) => completedWith = draw,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Toggle draw -> didUpdateWidget reinitialises and runs the dissolve.
      await tester.pumpWidget(
        host(
          AnimatedCheckbox(
            draw: false,
            onAnimationComplete: (draw) => completedWith = draw,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(completedWith, isFalse);
    });
  });
}
