// programs/widgetbook_workspace/lib/packages/duration_display/duration_look.usecase.dart

import 'package:duration_display/duration_display.dart'
    show
        CalendarDuration,
        DurationBoard,
        DurationBoardStyle,
        DurationDisplayTheme,
        DurationFull,
        DurationLook,
        DurationTicker,
        VisibleDuration;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/duration_display/class_stage.dart'
    show ClassStage;

const CalendarDuration _sample = CalendarDuration(
  days: 3,
  hours: 4,
  minutes: 5,
  seconds: 6,
);

/// A [DurationLook] of one's own: one chip for each part.
@widgetbook.UseCase(name: 'Custom', type: DurationLook)
Widget buildDurationLookCustom(BuildContext context) =>
    const ClassStage(children: [_ChipLook(value: _sample)]);

/// A [DurationBoard] in each [DurationBoardStyle].
@widgetbook.UseCase(name: 'Gallery', type: DurationBoardStyle)
Widget buildDurationBoardStyleGallery(BuildContext context) => ClassStage(
  children: [
    for (final style in DurationBoardStyle.values) ...[
      Text(style.name),
      DurationBoard(value: _sample, style: style),
    ],
  ],
);

/// The theme that follows from the app's colors, and one that replaces it.
@widgetbook.UseCase(name: 'Extension', type: DurationDisplayTheme)
Widget buildDurationDisplayThemeExtension(BuildContext context) {
  final theme = Theme.of(context);
  final boardColor = context.knobs.color(
    label: 'boardColor',
    initialValue: Colors.indigo,
  );
  final tileColor = context.knobs.color(
    label: 'tileColor',
    initialValue: Colors.deepOrange,
  );
  final custom = DurationDisplayTheme.from(theme)
      .copyWith(boardColor: boardColor, tileColor: tileColor);

  return ClassStage(
    children: [
      const Text('DurationDisplayTheme.from'),
      const DurationBoard(value: _sample),
      const Text('Registered as a theme extension'),
      Theme(
        data: theme.copyWith(extensions: [custom]),
        child: const DurationBoard(value: _sample),
      ),
    ],
  );
}

/// A count up or down from ten seconds, rebuilt whenever a second passes.
@widgetbook.UseCase(name: 'Count', type: DurationTicker)
Widget buildDurationTickerCount(BuildContext context) => ClassStage(
  children: [
    DurationTicker(
      value: const CalendarDuration(seconds: 10),
      countDown: context.knobs.boolean(label: 'countDown', initialValue: true),
      builder: (context, value) => DurationFull(value: value),
    ),
  ],
);

/// Shows every part as a [Chip].
final class _ChipLook extends DurationLook {
  const new({required super.value});

  @override
  Widget buildLook(BuildContext context, VisibleDuration visible) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final part in visible.parts)
        Chip(label: Text('${visible.signOf(part)}${labels.quantity(part)}')),
    ],
  );
}
