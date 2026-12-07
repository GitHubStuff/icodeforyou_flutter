// packages/contextual_reveal/lib/contextual_reveal.dart

/// A widget that reveals contextual content when its child is tapped,
/// long-pressed or double-tapped.
///
/// The library exposes three types:
///
/// * `ContextualReveal`, the widget itself.
/// * `ContextualRevealPresentation`, which selects how double-tap
///   content is presented.
/// * `ContextualRevealTheme`, which styles the revealed content.
library;

export 'src/contextual_reveal.dart' show ContextualReveal;
export 'src/contextual_reveal_presentation.dart' show ContextualRevealPresentation;
export 'src/contextual_reveal_theme.dart' show ContextualRevealTheme;
