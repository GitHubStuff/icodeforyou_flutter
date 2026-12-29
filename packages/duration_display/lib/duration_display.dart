// packages/duration_display/lib/duration_display.dart

/// Shows a calendar-aware duration, from years down to seconds.
library;

export 'src/format/duration_format.dart' show DurationFormat;
export 'src/format/duration_labels.dart' show DurationLabels;
export 'src/format/visible_duration.dart' show DurationPart, VisibleDuration;
export 'src/live/duration_ticker.dart'
    show DurationTicker, DurationWidgetBuilder;
export 'src/model/calendar_duration.dart' show CalendarDuration;
export 'src/model/duration_unit.dart' show DurationUnit;
export 'src/theme/duration_display_theme.dart' show DurationDisplayTheme;
export 'src/widgets/duration_board.dart' show DurationBoard, DurationBoardStyle;
export 'src/widgets/duration_full.dart' show DurationFull;
export 'src/widgets/duration_headline.dart' show DurationHeadline;
export 'src/widgets/duration_look.dart' show DurationLook;
export 'src/widgets/duration_rings.dart' show DurationRings;
export 'src/widgets/duration_sentence.dart' show DurationSentence;
export 'src/widgets/duration_thumbnail.dart' show DurationThumbnail;
