// packages/contextual_reveal/lib/src/widgets/dismissible_content.dart

part of '../contextual_reveal.dart';

/// Revealed content with a close control above its trailing edge.
///
/// Every interactive presentation that has no dismiss control of its
/// own wraps its content in this widget: the popover, the dialog and
/// the bottom sheet. The widget only reports the tap through
/// [onDismiss]. How the content leaves the screen is the caller's
/// concern.
class _DismissibleContent extends StatelessWidget {
  /// Creates revealed content that can be dismissed by its close
  /// control.
  const _DismissibleContent({required this.onDismiss, required this.child});

  /// Called when the close control is tapped.
  final VoidCallback onDismiss;

  /// The revealed content, shown below the close control.
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .end,
    children: [
      GestureDetector(onTap: onDismiss, child: const Icon(Icons.close)),
      child,
    ],
  );
}
