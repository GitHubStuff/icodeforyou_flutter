// packages/contextual_reveal/lib/src/widgets/reveal_page.dart

part of '../contextual_reveal.dart';

/// The page that hosts content presented as
/// [ContextualRevealPresentation.page].
///
/// Wraps [child] in a [Scaffold] whose [AppBar] carries only a leading
/// back control, and insets [child] with a [SafeArea] so it clears
/// system intrusions such as notches and the home indicator.
///
/// The leading control is [backButton] when one is supplied, otherwise
/// the platform's default [BackButton]. The [AppBar] never implies a
/// leading widget of its own, so the control shown is always one of
/// those two.
class _RevealPage extends StatelessWidget {
  /// Creates the page that hosts [child].
  ///
  /// Pass `null` for [backButton] to use the platform's default
  /// [BackButton].
  const _RevealPage({required this.backButton, required this.child});

  /// The leading widget of the [AppBar]; `null` selects the platform's
  /// default [BackButton].
  final Widget? backButton;

  /// The revealed content, shown as the body of the page.
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: backButton ?? const BackButton(),
      automaticallyImplyLeading: false,
    ),
    body: SafeArea(child: child),
  );
}
