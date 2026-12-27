// packages/ping_pong_arena/test/src/balls/haptics_switch_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/haptics_switch.dart'
    show HapticsSwitch;

void main() {
  group('HapticsSwitch', () {
    testWidgets('is on where there is no switch', (tester) async {
      await tester.pumpWidget(const SizedBox());

      expect(HapticsSwitch.isOnAt(tester.element(find.byType(SizedBox))), true);
    });

    testWidgets('can be turned without a rebuild below it', (tester) async {
      var builds = 0;
      late BuildContext below;
      final child = Builder(
        builder: (context) {
          builds++;
          below = context;
          HapticsSwitch.isOnAt(context);
          return const SizedBox();
        },
      );

      await tester.pumpWidget(HapticsSwitch(isOn: true, child: child));
      expect(HapticsSwitch.isOnAt(below), isTrue);

      await tester.pumpWidget(HapticsSwitch(isOn: false, child: child));
      expect(HapticsSwitch.isOnAt(below), isFalse);
      expect(builds, 1);
    });
  });
}
