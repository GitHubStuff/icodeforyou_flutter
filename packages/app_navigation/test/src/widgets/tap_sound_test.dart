// packages/app_navigation/test/src/widgets/tap_sound_test.dart

import 'package:app_navigation/app_navigation.dart'
    show MoreNavButton, NavButtonProperties, NavSlot;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

enum _Items implements NavButtonProperties {
  more(NavSlot.more, 'More'),
  profile(NavSlot.overflow, 'Profile');

  new(this.slot, this.caption);

  @override
  final NavSlot slot;

  @override
  final String caption;

  @override
  IconData? get iconData => null;

  @override
  HapticIntensity get haptic => HapticIntensity.primary;

  @override
  Widget Function() get viewBuilder => SizedBox.shrink;
}

void main() {
  tearDown(HapticIntensity.resetPrimaryTarget);

  /// Opens the popover, picks its row, and returns every platform call
  /// that made a sound or a haptic. Tests run as Android, which has a
  /// tap sound.
  Future<List<String>> tapMoreThenProfile(WidgetTester tester) async {
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemSound.play' ||
          call.method == 'HapticFeedback.vibrate') {
        calls.add(call.method);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: MoreNavButton<_Items>(
            item: _Items.more,
            size: const Size(80, 60),
            overflow: const [_Items.profile],
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    return calls;
  }

  testWidgets('a button and a popover row sound along with the haptic', (
    tester,
  ) async {
    expect(await tapMoreThenProfile(tester), [
      'SystemSound.play',
      'HapticFeedback.vibrate',
      'SystemSound.play',
      'HapticFeedback.vibrate',
    ]);
  });

  testWidgets('both are silent when primary is none', (tester) async {
    HapticIntensity.primaryTarget = HapticIntensity.none;

    expect(await tapMoreThenProfile(tester), isEmpty);
  });
}
