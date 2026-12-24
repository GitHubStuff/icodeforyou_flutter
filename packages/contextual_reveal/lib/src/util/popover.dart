// packages/contextual_reveal/lib/src/util/popover.dart

part of '../contextual_reveal.dart';

/// The popover that shows revealed content beside the anchor.
///
/// Owns a single [OverlayEntry] and places it above the anchor when the
/// content fits there, otherwise below it. All placement is measured in
/// the coordinates of the [Overlay] that holds the entry, which need not
/// fill the window. The popover has two modes:
///
/// * Passive, started by [showPassive]: the content only displays.
///   Nothing outside it is blocked.
/// * Interactive, started by [showInteractive]: a full-screen barrier
///   sits behind the content and reports taps that land outside it.
///
/// One instance serves its owner for the owner's whole life. Change
/// what it displays through [content] and how it looks through [theme]
/// instead of creating another, because replacing an instance whose
/// entry is on screen would orphan that entry.
class _Popover {
  /// Creates a hidden popover that will display [_content] beside the
  /// widget identified by [anchorKey].
  _Popover({
    required this._content,
    required this._theme,
    required this.anchorKey,
    required this.opacity,
  });

  /// Identifies the widget the popover is placed beside.
  final GlobalKey anchorKey;

  /// Drives the opacity of the content, from hidden at 0 to opaque at 1.
  final Animation<double> opacity;

  /// Identifies the rendered content so its size can be measured.
  final GlobalKey _contentKey = GlobalKey();

  /// The content the popover displays.
  Widget _content;

  /// The theme that supplies the gap and the surface colour.
  ContextualRevealTheme _theme;

  /// Whether the popover is in interactive mode.
  bool _interactive = false;

  /// Called when the barrier is tapped; `null` in passive mode.
  VoidCallback? _onBarrierTap;

  /// The entry on screen, or `null` while the popover is hidden.
  OverlayEntry? _entry;

  /// Whether the popover is on screen.
  bool get isVisible => _entry != null;

  /// Replaces the displayed content, including content that is already
  /// on screen.
  // Write-only setter; the owner already holds the content widget.
  // ignore: avoid_setters_without_getters
  set content(Widget value) {
    _content = value;
    _entry?.markNeedsBuild();
  }

  /// Restyles the popover, including one that is already on screen.
  ///
  /// The owner learns about a new theme while the tree is being built,
  /// when an overlay entry may not be marked dirty, so a visible entry
  /// is rebuilt right after the current frame.
  // Write-only setter; the owner already holds the theme.
  // ignore: avoid_setters_without_getters
  set theme(ContextualRevealTheme value) {
    if (identical(value, _theme)) return;
    _theme = value;
    if (_entry == null) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _entry?.markNeedsBuild(),
    );
  }

  /// Shows the popover in passive mode.
  ///
  /// A popover that is already on screen stays where it is and switches
  /// to passive mode.
  void showPassive(BuildContext context) {
    _interactive = false;
    _onBarrierTap = null;
    _show(context);
  }

  /// Shows the popover in interactive mode.
  ///
  /// [onBarrierTap] is called for every tap that lands outside the
  /// content. A popover that is already on screen stays where it is and
  /// switches to interactive mode.
  void showInteractive(
    BuildContext context, {
    required VoidCallback onBarrierTap,
  }) {
    _interactive = true;
    _onBarrierTap = onBarrierTap;
    _show(context);
  }

  /// Takes the popover off screen.
  ///
  /// Does nothing when the popover is already hidden.
  void hide() {
    _entry?.remove();
    _entry = null;
  }

  /// Inserts the entry into the [Overlay] nearest to [context].
  ///
  /// The content cannot be measured until it has been laid out once, so
  /// the first frame places it as if it had no size and the entry is
  /// rebuilt right after that frame to place it properly.
  void _show(BuildContext context) {
    if (_entry != null) return; // coverage:ignore-line
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    final anchorBox = _boxOf(anchorKey);
    if (anchorBox == null) return; // coverage:ignore-line
    final anchorOrigin = anchorBox.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );
    _entry = _buildEntry(anchorOrigin & anchorBox.size, overlayBox.size);
    overlay.insert(_entry!);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _entry?.markNeedsBuild(),
    );
  }

  /// The render box of the widget identified by [key], or `null` when
  /// that widget is not in the tree.
  RenderBox? _boxOf(GlobalKey key) =>
      key.currentContext?.findRenderObject() as RenderBox?;

  /// The top-left corner of the content, in the overlay's coordinates.
  ///
  /// The content sits above [anchorRect] when it fits there with the
  /// theme's gap, otherwise below it. Its left edge follows the anchor's
  /// left edge, pulled back as far as needed to keep the content inside
  /// [overlaySize].
  Offset _contentOffset(Rect anchorRect, Size overlaySize) {
    final contentSize = _boxOf(_contentKey)?.size ?? Size.zero;
    final gap = _theme.popoverGap;
    final fitsAbove = anchorRect.top - gap >= contentSize.height;
    final top = fitsAbove
        ? anchorRect.top - contentSize.height - gap
        : anchorRect.bottom + gap;
    final left = anchorRect.left.clamp(
      0.0,
      (overlaySize.width - contentSize.width).clamp(0.0, double.infinity),
    );
    return Offset(left, top);
  }

  /// Builds the entry that draws the barrier and the content.
  ///
  /// [anchorRect] and [overlaySize] are captured when the popover is
  /// shown. The content, the theme and the mode are read on every
  /// build, so changing them only needs the entry marked for rebuild.
  OverlayEntry _buildEntry(Rect anchorRect, Size overlaySize) => OverlayEntry(
    builder: (_) {
      final offset = _contentOffset(anchorRect, overlaySize);
      return Stack(
        children: [
          if (_interactive)
            Positioned.fill(
              child: GestureDetector(behavior: .opaque, onTap: _onBarrierTap),
            ),
          Positioned(
            top: offset.dy,
            left: offset.dx,
            child: FadeTransition(
              opacity: opacity,
              child: GestureDetector(
                behavior: .opaque,
                // In interactive mode a tap on the content is claimed
                // here so it never counts as a tap on the barrier.
                onTap: _interactive ? () {} : null,
                child: Material(
                  key: _contentKey,
                  color: _theme.surfaceColor,
                  child: _content,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
