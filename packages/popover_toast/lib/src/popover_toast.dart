// packages/popover_toast/lib/src/popover_toast.dart

import 'dart:async';

import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

/// A transient popover presented over a translucent barrier.
///
/// Present it with [show], the only way to create one: the popover owns
/// the route it is shown on, so it cannot be placed in a widget tree
/// directly. The returned future completes with the value the [child] pops
/// with, or with `null` when [duration] elapses or the user taps the
/// barrier while [barrierDismissible] is `true`.
///
/// The [child] is fully interactive: taps on it never dismiss the popover,
/// only taps on the barrier around it do. When [barrierDismissible] is
/// `false` the system back button and back gesture are blocked as well, so
/// nothing but [duration] (or the [child] itself) can dismiss it.
///
/// [duration] always ends the popover. If another route covers it when
/// the deadline passes (a second popover, or a dialog or menu opened by
/// the [child]), it is removed from underneath and the covering route is
/// left in place.
class PopoverToast<T> extends StatefulWidget {
  const PopoverToast._({
    required this.child,
    required this.duration,
    required this.barrierDismissible,
    required this.alignment,
    required this.barrierColor,
  });

  /// How long the popover stays visible when not dismissed earlier.
  static const Duration defaultDuration = Duration(milliseconds: 750);

  /// Dark barrier that lets a little of the screen behind show through.
  static const Color defaultBarrierColor = Colors.black87;

  static const Duration _transitionDuration = Duration(milliseconds: 150);

  /// The widget displayed on top of the barrier.
  final Widget child;

  /// How long the popover stays visible.
  final Duration duration;

  /// When `true` a tap on the barrier, or the system back action,
  /// dismisses the popover immediately.
  final bool barrierDismissible;

  /// Where [child] sits within the barrier; `Alignment.center` by default.
  ///
  /// A [FractionalOffset] is accepted too, for 0…1 offsets from the
  /// top-left corner.
  final Alignment alignment;

  /// The color painted over the screen behind [child].
  final Color barrierColor;

  /// Presents a [PopoverToast] above the current route.
  ///
  /// Completes with the value [child] pops with, or `null` when dismissed
  /// by [duration], a barrier tap, or the system back action.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    Duration duration = defaultDuration,
    bool barrierDismissible = true,
    Alignment alignment = Alignment.center,
    Color barrierColor = defaultBarrierColor,
    HapticIntensity haptic = HapticIntensity.primary,
  }) {
    haptic.trigger();

    return showGeneralDialog<T>(
      context: context,
      barrierColor: Colors.transparent,
      transitionDuration: _transitionDuration,
      pageBuilder: (_, _, _) => PopoverToast<T>._(
        duration: duration,
        barrierDismissible: barrierDismissible,
        alignment: alignment,
        barrierColor: barrierColor,
        child: child,
      ),
    );
  }

  @override
  State<PopoverToast<T>> createState() => _PopoverToastState<T>();
}

class _PopoverToastState<T> extends State<PopoverToast<T>> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Dismisses this popover unless it has already been dismissed.
  ///
  /// The route stays in the tree for the exit transition after it is
  /// popped, so a timer or tap landing in that window must do nothing or
  /// it would take the route underneath with it.
  ///
  /// When this popover is the top-most route it is popped, which plays the
  /// exit transition. When another route covers it, it is removed from
  /// underneath instead, leaving the covering route untouched. Both paths
  /// complete the future returned by [PopoverToast.show] with `null`.
  void _dismiss() {
    // The private constructor guarantees this widget is built by [show],
    // so it always sits inside a route.
    final route = ModalRoute.of(context)!;
    if (!route.isActive) {
      return;
    }

    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.barrierDismissible,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.barrierDismissible ? _dismiss : null,
            child: ColoredBox(color: widget.barrierColor),
          ),
          Material(
            type: MaterialType.transparency,
            child: Align(
              alignment: widget.alignment,
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
