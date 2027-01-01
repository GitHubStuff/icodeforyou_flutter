// packages/haptic_widget/test/src/haptic_label_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_widget/haptic_widget.dart' show HapticLabel;
import 'package:material_ui/material_ui.dart';

/// Each label with the icon and icon size it must show.
const _labels = <(HapticLabel, IconData, double)>[
  (HapticLabel.light('Light'), Icons.circle, 8),
  (HapticLabel.medium('Medium'), Icons.circle, 14),
  (HapticLabel.heavy('Heavy'), Icons.circle, 22),
  (HapticLabel.selection('Tick'), Icons.touch_app, 24),
  (HapticLabel.vibrate('Buzz'), Icons.vibration, 24),
  (HapticLabel.success('Success'), Icons.check_circle_outline, 24),
  (HapticLabel.warning('Warning'), Icons.warning_amber, 24),
  (HapticLabel.error('Error'), Icons.error_outline, 24),
  (HapticLabel.none('Off'), Icons.block, 24),
];

void main() {
  Future<void> pumpLabels(WidgetTester tester, List<Widget> labels) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 200, child: Column(children: labels)),
          ),
        ),
      ),
    );
  }

  group('HapticLabel', () {
    for (final (label, icon, size) in _labels) {
      testWidgets('shows the icon and text for ${label.text}', (tester) async {
        await pumpLabels(tester, [label]);

        final shown = tester.widget<Icon>(find.byType(Icon));
        expect(shown.icon, icon);
        expect(shown.size, size);
        expect(find.text(label.text), findsOneWidget);
      });
    }

    testWidgets('starts every text at the same offset', (tester) async {
      await pumpLabels(tester, [for (final (label, _, _) in _labels) label]);

      final offsets = {
        for (final (label, _, _) in _labels)
          tester.getTopLeft(find.text(label.text)).dx,
      };
      expect(offsets, hasLength(1));
    });

    testWidgets('wraps text that is wider than the row', (tester) async {
      const short = HapticLabel.light('Light');
      const long = HapticLabel.heavy('A label far too long to fit on one line');
      await pumpLabels(tester, [short, long]);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.text(long.text)).height,
        greaterThan(tester.getSize(find.text(short.text)).height),
      );
    });
  });
}
