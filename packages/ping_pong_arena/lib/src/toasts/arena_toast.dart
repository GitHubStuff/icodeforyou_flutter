// packages/ping_pong_arena/lib/src/toasts/arena_toast.dart
import 'dart:async' show Timer;

import 'package:flutter/widgets.dart';

/// Shows a short [message] near the bottom of the arena, then hides it.
///
/// It needs no Scaffold and never blocks a tap. Remove it from the tree to
/// hide it at once.
class ArenaToast extends StatefulWidget {
  /// Creates a toast that shows [message] after [delay].
  const ArenaToast({required this.message, super.key});

  /// How long the toast waits, in case its reason is gone by then.
  static const Duration delay = Duration(seconds: 1);

  /// How long the toast stays.
  static const Duration visibleTime = Duration(seconds: 3);

  /// How long the toast takes to fade in or out.
  static const Duration fadeTime = Duration(milliseconds: 200);

  /// The text to show.
  final String message;

  @override
  State<ArenaToast> createState() => _ArenaToastState();
}

class _ArenaToastState extends State<ArenaToast> {
  late Timer _timer;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(ArenaToast.delay, _show);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _show() {
    setState(() => _isVisible = true);
    _timer = Timer(ArenaToast.visibleTime, _hide);
  }

  void _hide() => setState(() => _isVisible = false);

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: ArenaToast.fadeTime,
        child: _isVisible
            ? _ToastBox(message: widget.message)
            : const SizedBox.shrink(),
      ),
    ),
  );
}

class _ToastBox extends StatelessWidget {
  const _ToastBox({required this.message});

  static const Color _background = Color(0xE6323232);
  static const Color _foreground = Color(0xFFFFFFFF);

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _foreground,
          fontSize: 14,
          decoration: TextDecoration.none,
        ),
      ),
    ),
  );
}
