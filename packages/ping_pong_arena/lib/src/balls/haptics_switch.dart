// packages/ping_pong_arena/lib/src/balls/haptics_switch.dart
import 'package:flutter/widgets.dart';

/// Tells the balls below it whether they may fire their haptic.
///
/// A ball asks at the moment it is tapped, so turning the switch rebuilds
/// no ball.
class HapticsSwitch extends InheritedWidget {
  /// Creates a switch for the balls in [child].
  const HapticsSwitch({required this.isOn, required super.child, super.key});

  /// Whether the balls may fire their haptic.
  final bool isOn;

  /// Whether a ball at [context] may fire its haptic.
  ///
  /// It may if there is no switch above it.
  static bool isOnAt(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HapticsSwitch>()?.isOn ?? true;

  @override
  bool updateShouldNotify(HapticsSwitch oldWidget) => false;
}
