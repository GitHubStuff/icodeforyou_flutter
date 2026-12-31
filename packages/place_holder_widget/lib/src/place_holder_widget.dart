// packages/place_holder_widget/lib/src/place_holder_widget.dart

import 'package:ext_widget/ext_widget.dart' show ExtWidget;
import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart' show Gap;
import 'package:place_holder_widget/gen/assets.gen.dart';

/// A widget that displays a centered placeholder image.
///
/// This widget renders [Assets.placeholder512x512] centered within its parent
/// container. The image is scaled using [BoxFit.contain] and decoded at a
/// constrained resolution of 256×256 pixels to reduce in-memory footprint. It
/// is drawn at up to 256×256 logical pixels, and smaller where space is short.
///
/// Typically used as a visual fallback while content is loading or when an
/// image asset is unavailable or just a placeholder widget.
class PlaceholderWidget extends StatelessWidget {
  /// Creates a [PlaceholderWidget].
  const new({super.key, this.header, this.body});

  /// Optional header, shown above [body] or the placeholder image.
  final Widget? header;

  /// Shown instead of the bundled "under construction" image.
  ///
  /// Below a [header] it gets at most the height that the header leaves.
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return Center(child: _column()).withSymmetricPadding(horizontal: 8);
  }

  Widget _column() => (header == null)
      ? _asset()
      : Column(
          // Together with the loose Flexible below, this lets the column sit in
          // a parent of unbounded height, such as a scroll view.
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            header ?? const Text('PLACEHOLDER'),
            const Gap(8),
            Flexible(child: _asset()),
          ],
        );

  Widget _asset() =>
      body ??
      Assets.placeholder512x512.image(
        // Constrains in-memory decode size (in physical pixels)
        cacheWidth: 256,
        cacheHeight: 256,
        fit: BoxFit.contain,
      );
}
