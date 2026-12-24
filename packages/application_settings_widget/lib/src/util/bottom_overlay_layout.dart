// packages/application_settings_widget/lib/src/util/bottom_overlay_layout.dart
import 'package:flutter/widgets.dart';

/// Builds the body that sits behind an overlay of the given `overlayHeight`.
typedef OverlaidBodyBuilder = Widget Function(
  BuildContext context,
  double overlayHeight,
);

/// Fills the available space with a body and floats an overlay over its bottom
/// edge.
///
/// The overlay chooses its own height. That height is handed to [bodyBuilder]
/// in the same layout pass, so the body can reserve matching space without a
/// frame of delay.
///
/// Must be given a bounded width and height.
class BottomOverlayLayout extends StatelessWidget {
  /// Floats [overlay] over the bottom of the body made by [bodyBuilder].
  const BottomOverlayLayout({
    required this.overlay,
    required this.bodyBuilder,
    super.key,
  });

  /// The full-width widget that floats over the bottom edge.
  final Widget overlay;

  /// Builds the body from the measured height of [overlay].
  final OverlaidBodyBuilder bodyBuilder;

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _BottomOverlayDelegate(),
      children: [
        LayoutId(
          id: _Slot.body,
          child: LayoutBuilder(builder: _buildBody),
        ),
        LayoutId(id: _Slot.overlay, child: overlay),
      ],
    );
  }

  Widget _buildBody(BuildContext context, BoxConstraints constraints) {
    final bodyConstraints = constraints as _BodyConstraints;
    return bodyBuilder(context, bodyConstraints.overlayHeight);
  }
}

/// The children of a [BottomOverlayLayout]; the overlay paints last, on top.
enum _Slot { body, overlay }

/// Measures the overlay first, then lays out the body with that height.
class _BottomOverlayDelegate extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final overlaySize = layoutChild(
      _Slot.overlay,
      BoxConstraints.loose(size).tighten(width: size.width),
    );
    positionChild(
      _Slot.overlay,
      Offset(0, size.height - overlaySize.height),
    );

    layoutChild(
      _Slot.body,
      _BodyConstraints(size: size, overlayHeight: overlaySize.height),
    );
    positionChild(_Slot.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_BottomOverlayDelegate oldDelegate) => false;
}

/// Tight constraints that also carry the overlay's height to the body.
///
/// Equality includes [overlayHeight], so the body rebuilds when only the
/// overlay's height changes.
class _BodyConstraints extends BoxConstraints {
  _BodyConstraints({required Size size, required this.overlayHeight})
    : super.tight(size);

  final double overlayHeight;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _BodyConstraints &&
      other.overlayHeight == overlayHeight;

  @override
  int get hashCode => Object.hash(super.hashCode, overlayHeight);
}
