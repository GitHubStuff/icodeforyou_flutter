// packages/duration_display/lib/src/theme/duration_display_theme.dart

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The colors, text styles and spacing of the duration widgets.
///
/// Without one in the app's theme, the widgets use
/// [DurationDisplayTheme.from]. To change a part of it:
///
/// ```dart
/// theme.copyWith(
///   extensions: [
///     DurationDisplayTheme.from(theme).copyWith(boardColor: Colors.black),
///   ],
/// );
/// ```
@immutable
class DurationDisplayTheme extends ThemeExtension<DurationDisplayTheme> {
  /// Creates a theme from every one of its parts.
  const new({
    required this.numberStyle,
    required this.captionStyle,
    required this.headlineStyle,
    required this.headlineUnitStyle,
    required this.boardNumberStyle,
    required this.boardCaptionStyle,
    required this.boardSymbolStyle,
    required this.boardColor,
    required this.tileColor,
    required this.ringNumberStyle,
    required this.ringColor,
    required this.ringTrackColor,
    required this.spacing,
  });

  /// Creates the default look, based on the colors and text of [theme].
  factory from(ThemeData theme) {
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final onBoard = colors.onInverseSurface;
    final onBoardMuted = Color.lerp(onBoard, colors.inverseSurface, 0.2)!;

    TextStyle number(TextStyle? base, Color color) =>
        (base ?? const TextStyle()).copyWith(
          color: color,
          fontWeight: FontWeight.w500,
          fontFeatures: tabularFigures,
        );
    TextStyle words(TextStyle? base, Color color) =>
        (base ?? const TextStyle()).copyWith(color: color);

    return DurationDisplayTheme(
      numberStyle: number(text.displayMedium, colors.onSurface),
      captionStyle: words(text.bodyLarge, colors.onSurfaceVariant),
      headlineStyle: number(text.displayLarge, colors.onSurface),
      headlineUnitStyle: words(text.headlineSmall, colors.onSurface),
      boardNumberStyle: number(text.titleLarge, onBoard),
      boardCaptionStyle: words(text.labelSmall, onBoardMuted),
      boardSymbolStyle: words(text.bodyMedium, onBoardMuted),
      boardColor: colors.inverseSurface,
      tileColor: Color.lerp(colors.inverseSurface, onBoard, 0.15)!,
      ringNumberStyle: number(text.headlineSmall, colors.onSurface),
      ringColor: colors.primary,
      ringTrackColor: colors.primaryContainer,
      spacing: 24,
    );
  }

  /// The theme for [context]: the app's own if it has one, or the default.
  factory of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<DurationDisplayTheme>() ??
        DurationDisplayTheme.from(theme);
  }

  /// Gives every digit the same width, so that changing numbers do not jump.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// The numbers of the full-size look.
  final TextStyle numberStyle;

  /// The captions of the full-size look and rings, and the small text of the
  /// headline.
  final TextStyle captionStyle;

  /// The big number of the headline.
  final TextStyle headlineStyle;

  /// The unit next to the big number of the headline.
  final TextStyle headlineUnitStyle;

  /// The numbers on the timer board.
  final TextStyle boardNumberStyle;

  /// The captions and colons on the tiles of the timer board.
  final TextStyle boardCaptionStyle;

  /// The unit symbols on the timer board with a single line.
  final TextStyle boardSymbolStyle;

  /// The background of the timer board.
  final Color boardColor;

  /// The background of each tile on the timer board.
  final Color tileColor;

  /// The numbers inside the rings.
  final TextStyle ringNumberStyle;

  /// The filled part of a ring.
  final Color ringColor;

  /// The empty part of a ring.
  final Color ringTrackColor;

  /// The space between units in the full-size look and the rings.
  final double spacing;

  @override
  DurationDisplayTheme copyWith({
    TextStyle? numberStyle,
    TextStyle? captionStyle,
    TextStyle? headlineStyle,
    TextStyle? headlineUnitStyle,
    TextStyle? boardNumberStyle,
    TextStyle? boardCaptionStyle,
    TextStyle? boardSymbolStyle,
    Color? boardColor,
    Color? tileColor,
    TextStyle? ringNumberStyle,
    Color? ringColor,
    Color? ringTrackColor,
    double? spacing,
  }) => DurationDisplayTheme(
    numberStyle: numberStyle ?? this.numberStyle,
    captionStyle: captionStyle ?? this.captionStyle,
    headlineStyle: headlineStyle ?? this.headlineStyle,
    headlineUnitStyle: headlineUnitStyle ?? this.headlineUnitStyle,
    boardNumberStyle: boardNumberStyle ?? this.boardNumberStyle,
    boardCaptionStyle: boardCaptionStyle ?? this.boardCaptionStyle,
    boardSymbolStyle: boardSymbolStyle ?? this.boardSymbolStyle,
    boardColor: boardColor ?? this.boardColor,
    tileColor: tileColor ?? this.tileColor,
    ringNumberStyle: ringNumberStyle ?? this.ringNumberStyle,
    ringColor: ringColor ?? this.ringColor,
    ringTrackColor: ringTrackColor ?? this.ringTrackColor,
    spacing: spacing ?? this.spacing,
  );

  @override
  DurationDisplayTheme lerp(DurationDisplayTheme? other, double t) {
    if (other == null) return this;

    TextStyle style(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    Color color(Color a, Color b) => Color.lerp(a, b, t)!;

    return DurationDisplayTheme(
      numberStyle: style(numberStyle, other.numberStyle),
      captionStyle: style(captionStyle, other.captionStyle),
      headlineStyle: style(headlineStyle, other.headlineStyle),
      headlineUnitStyle: style(headlineUnitStyle, other.headlineUnitStyle),
      boardNumberStyle: style(boardNumberStyle, other.boardNumberStyle),
      boardCaptionStyle: style(boardCaptionStyle, other.boardCaptionStyle),
      boardSymbolStyle: style(boardSymbolStyle, other.boardSymbolStyle),
      boardColor: color(boardColor, other.boardColor),
      tileColor: color(tileColor, other.tileColor),
      ringNumberStyle: style(ringNumberStyle, other.ringNumberStyle),
      ringColor: color(ringColor, other.ringColor),
      ringTrackColor: color(ringTrackColor, other.ringTrackColor),
      spacing: lerpDouble(spacing, other.spacing, t)!,
    );
  }
}
