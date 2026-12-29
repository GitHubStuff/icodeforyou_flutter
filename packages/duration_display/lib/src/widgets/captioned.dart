// packages/duration_display/lib/src/widgets/captioned.dart

import 'package:flutter/widgets.dart';

/// Centers [child] above its [caption].
class Captioned extends StatelessWidget {
  /// Creates a captioned [child].
  const new({
    required this.caption,
    required this.captionStyle,
    required this.child,
    this.gap = 4,
    super.key,
  });

  /// The text below the child.
  final String caption;

  /// The style of the [caption].
  final TextStyle captionStyle;

  /// The space between the child and its caption.
  final double gap;

  /// What the caption is about.
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: gap,
    children: [
      child,
      Text(caption, style: captionStyle, maxLines: 1, softWrap: false),
    ],
  );
}
