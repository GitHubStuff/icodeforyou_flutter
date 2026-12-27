// packages/contextual_reveal/lib/src/contextual_reveal_theme.dart
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// {@template contextual_reveal_theme}
/// The colours, spacing and timings a `ContextualReveal` uses for the
/// content it reveals.
///
/// Register one as a [ThemeExtension] to style every `ContextualReveal`
/// below a [Theme]:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: const [ContextualRevealTheme.light()],
///   ),
///   darkTheme: ThemeData(
///     brightness: Brightness.dark,
///     extensions: const [ContextualRevealTheme.dark()],
///   ),
/// );
/// ```
///
/// When no extension is registered, [ContextualRevealTheme.of] supplies
/// [ContextualRevealTheme.light] or [ContextualRevealTheme.dark] to
/// match the brightness of the ambient [Theme].
/// {@endtemplate}
class ContextualRevealTheme extends ThemeExtension<ContextualRevealTheme> {
  /// {@macro contextual_reveal_theme}
  ///
  /// Every value except [pageBackButton] is required. Start from
  /// [ContextualRevealTheme.light] or [ContextualRevealTheme.dark] and
  /// call [copyWith] to change only some of them.
  const ContextualRevealTheme({
    required this.barrierColor,
    required this.surfaceColor,
    required this.popoverGap,
    required this.fadeInDuration,
    required this.fadeOutDuration,
    required this.tapDwellDuration,
    this.pageBackButton,
  });

  /// The default theme for a light [Theme].
  ///
  /// Uses a translucent white barrier, a transparent surface and the
  /// platform's default back button.
  const ContextualRevealTheme.light()
    : this(
        barrierColor: _lightBarrierColor,
        surfaceColor: _defaultSurfaceColor,
        popoverGap: _defaultPopoverGap,
        fadeInDuration: _defaultFadeInDuration,
        fadeOutDuration: _defaultFadeOutDuration,
        tapDwellDuration: _defaultTapDwellDuration,
      );

  /// The default theme for a dark [Theme].
  ///
  /// Uses a translucent black barrier, a transparent surface and the
  /// platform's default back button.
  const ContextualRevealTheme.dark()
    : this(
        barrierColor: _darkBarrierColor,
        surfaceColor: _defaultSurfaceColor,
        popoverGap: _defaultPopoverGap,
        fadeInDuration: _defaultFadeInDuration,
        fadeOutDuration: _defaultFadeOutDuration,
        tapDwellDuration: _defaultTapDwellDuration,
      );

  /// The barrier colour of [ContextualRevealTheme.light].
  static const _lightBarrierColor = Color.fromARGB(175, 255, 255, 255);

  /// The barrier colour of [ContextualRevealTheme.dark].
  static const _darkBarrierColor = Color.fromARGB(175, 0, 0, 0);

  /// The surface colour of both default themes: fully transparent.
  static const _defaultSurfaceColor = Color(0x00000000);

  /// The popover gap of both default themes, in logical pixels.
  static const _defaultPopoverGap = 8.0;

  /// The fade-in duration of both default themes.
  static const _defaultFadeInDuration = Duration(milliseconds: 200);

  /// The fade-out duration of both default themes.
  static const _defaultFadeOutDuration = Duration(milliseconds: 250);

  /// The tap dwell duration of both default themes.
  static const _defaultTapDwellDuration = Duration(milliseconds: 750);

  /// The colour of the barrier behind content presented as a dialog.
  final Color barrierColor;

  /// The background colour of the popover and of the bottom sheet.
  final Color surfaceColor;

  /// The gap, in logical pixels, between the anchor and the popover.
  final double popoverGap;

  /// How long the popover takes to fade in.
  final Duration fadeInDuration;

  /// How long the popover takes to fade out.
  final Duration fadeOutDuration;

  /// How long tap content stays on screen, measured from the tap to the
  /// start of its fade-out.
  ///
  /// The fade-in runs inside this time, so the content is fully opaque
  /// for [tapDwellDuration] less [fadeInDuration].
  final Duration tapDwellDuration;

  /// The back control of the page that hosts content presented as a
  /// page.
  ///
  /// When `null`, the platform's default [BackButton] is used.
  final Widget? pageBackButton;

  /// The [ContextualRevealTheme] that applies at [context].
  ///
  /// Returns the extension registered on the nearest [Theme]. When none
  /// is registered, returns [ContextualRevealTheme.dark] for a dark
  /// [Theme] and [ContextualRevealTheme.light] otherwise.
  static ContextualRevealTheme of(BuildContext context) {
    final theme = Theme.of(context);
    final registered = theme.extension<ContextualRevealTheme>();
    if (registered != null) return registered;
    return theme.brightness == Brightness.dark
        ? const ContextualRevealTheme.dark()
        : const ContextualRevealTheme.light();
  }

  /// A copy of this theme with the given values replaced.
  ///
  /// An argument that is omitted or `null` keeps this theme's value, so
  /// a copy cannot clear [pageBackButton]. To return to the platform's
  /// default back button, construct a new [ContextualRevealTheme].
  @override
  ContextualRevealTheme copyWith({
    Color? barrierColor,
    Color? surfaceColor,
    double? popoverGap,
    Duration? fadeInDuration,
    Duration? fadeOutDuration,
    Duration? tapDwellDuration,
    Widget? pageBackButton,
  }) => ContextualRevealTheme(
    barrierColor: barrierColor ?? this.barrierColor,
    surfaceColor: surfaceColor ?? this.surfaceColor,
    popoverGap: popoverGap ?? this.popoverGap,
    fadeInDuration: fadeInDuration ?? this.fadeInDuration,
    fadeOutDuration: fadeOutDuration ?? this.fadeOutDuration,
    tapDwellDuration: tapDwellDuration ?? this.tapDwellDuration,
    pageBackButton: pageBackButton ?? this.pageBackButton,
  );

  /// The theme that lies the fraction [t] of the way from this theme to
  /// [other].
  ///
  /// Colours and [popoverGap] are interpolated. Durations and
  /// [pageBackButton] cannot be, so they are taken from this theme while
  /// [t] is below one half and from [other] after that. Returns this
  /// theme unchanged when [other] is `null`.
  @override
  ContextualRevealTheme lerp(ContextualRevealTheme? other, double t) {
    if (other == null) return this;
    final nearer = t < 0.5 ? this : other;
    return ContextualRevealTheme(
      barrierColor: Color.lerp(barrierColor, other.barrierColor, t)!,
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t)!,
      popoverGap: lerpDouble(popoverGap, other.popoverGap, t)!,
      fadeInDuration: nearer.fadeInDuration,
      fadeOutDuration: nearer.fadeOutDuration,
      tapDwellDuration: nearer.tapDwellDuration,
      pageBackButton: nearer.pageBackButton,
    );
  }
}
