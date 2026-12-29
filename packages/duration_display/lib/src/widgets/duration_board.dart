// packages/duration_display/lib/src/widgets/duration_board.dart

import 'package:duration_display/src/format/duration_labels.dart';
import 'package:duration_display/src/format/visible_duration.dart';
import 'package:duration_display/src/model/duration_unit.dart';
import 'package:duration_display/src/theme/duration_display_theme.dart';
import 'package:duration_display/src/widgets/captioned.dart';
import 'package:duration_display/src/widgets/duration_look.dart';
import 'package:flutter/widgets.dart';

/// How a [DurationBoard] shows its numbers.
enum DurationBoardStyle {
  /// Each number on its own tile, above a small caption.
  tiles,

  /// Everything on one line, such as `27y 3mo 06:30:15`.
  line,
}

/// A duration on a small timer board, with the time as a clock.
///
/// The clock always shows its hours, minutes and seconds, unless the display
/// flags leave them out. The board shrinks when there is not enough room.
class DurationBoard extends DurationLook {
  /// Creates a timer board.
  const new({
    required super.value,
    this.style = DurationBoardStyle.tiles,
    super.format,
    super.labels,
    super.key,
  });

  /// How the numbers are shown.
  final DurationBoardStyle style;

  @override
  VisibleDuration resolve() =>
      format.apply(value, alwaysShowFrom: DurationUnit.hour);

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) {
    final theme = DurationDisplayTheme.of(context);
    final calendar = <_BoardNumber>[];
    final clock = <_BoardNumber>[];
    for (final part in visible.parts) {
      final isCalendar = part.unit.isLargerThan(DurationUnit.hour);
      final digits = '${part.value}'.padLeft(isCalendar ? 1 : 2, '0');
      (isCalendar ? calendar : clock).add((
        unit: part.unit,
        text: '${visible.signOf(part)}$digits',
      ));
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.boardColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: switch (style) {
          DurationBoardStyle.tiles => _Tiles(calendar, clock, labels, theme),
          DurationBoardStyle.line => _Line(calendar, clock, labels, theme),
        },
      ),
    );
  }
}

/// A number as it shows on the board, with its sign and zeros.
typedef _BoardNumber = ({DurationUnit unit, String text});

class _Tiles extends StatelessWidget {
  const new(this.calendar, this.clock, this.labels, this.theme);

  final List<_BoardNumber> calendar;
  final List<_BoardNumber> clock;
  final DurationLabels labels;
  final DurationDisplayTheme theme;

  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(
    horizontal: 7,
    vertical: 3,
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 9, 12, 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        if (calendar.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: calendar.map(_tile).toList(),
          ),
        if (clock.isNotEmpty)
          Row(
            // A clock reads from left to right in every language.
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              for (final number in clock) ...[
                if (number != clock.first) _colon(),
                _tile(number),
              ],
            ],
          ),
      ],
    ),
  );

  Widget _tile(_BoardNumber number) => Captioned(
    caption: labels.abbreviation(number.unit),
    captionStyle: theme.boardCaptionStyle,
    gap: 3,
    child: Container(
      constraints: const BoxConstraints(minWidth: 38),
      padding: _tilePadding,
      decoration: BoxDecoration(
        color: theme.tileColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        number.text,
        textAlign: TextAlign.center,
        style: theme.boardNumberStyle,
      ),
    ),
  );

  Widget _colon() => Padding(
    padding: EdgeInsets.symmetric(vertical: _tilePadding.top),
    child: Text(
      ':',
      style: theme.boardNumberStyle.copyWith(
        color: theme.boardCaptionStyle.color,
      ),
    ),
  );
}

class _Line extends StatelessWidget {
  const new(this.calendar, this.clock, this.labels, this.theme);

  final List<_BoardNumber> calendar;
  final List<_BoardNumber> clock;
  final DurationLabels labels;
  final DurationDisplayTheme theme;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        for (final number in calendar)
          Text.rich(
            TextSpan(
              text: number.text,
              style: theme.boardNumberStyle,
              children: [
                TextSpan(
                  text: labels.symbol(number.unit),
                  style: theme.boardSymbolStyle,
                ),
              ],
            ),
          ),
        if (clock.isNotEmpty)
          Text(
            clock.map((number) => number.text).join(':'),
            style: theme.boardNumberStyle,
          ),
      ],
    ),
  );
}
