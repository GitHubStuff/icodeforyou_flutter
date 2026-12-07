// packages/contextual_reveal/lib/src/contextual_reveal_presentation.dart

/// How a `ContextualReveal` presents its double-tap content.
///
/// Tap and long-press content always appear in a passive popover beside
/// the anchor. Only double-tap content is interactive, so only it has a
/// choice of surface.
enum ContextualRevealPresentation {
  /// An interactive popover beside the anchor.
  ///
  /// Dismissed by its close control or by a tap anywhere outside it.
  popover,

  /// A dialog centred over a barrier.
  ///
  /// Dismissed by its close control or by a tap on the barrier.
  dialog,

  /// A modal bottom sheet.
  ///
  /// Dismissed by its close control, by a tap on the scrim or by
  /// dragging the sheet down.
  bottomSheet,

  /// A full page pushed onto the nearest `Navigator`.
  ///
  /// Dismissed by the page's back control.
  page,
}
