// packages/duration_display/example/lib/src/look_gallery.dart

import 'package:duration_display/duration_display.dart';
import 'package:material_ui/material_ui.dart';

/// Every look of the package, showing the same duration.
class LookGallery extends StatelessWidget {
  /// Creates a gallery that shows [value] with [format].
  const new({required this.value, required this.format, super.key});

  /// The duration to show.
  final CalendarDuration value;

  /// The display flags.
  final DurationFormat format;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 32,
    children: [
      _Example(
        name: 'DurationThumbnail',
        child: Chip(
          label: DurationThumbnail(value: value, format: format),
        ),
      ),
      _Example(
        name: 'DurationThumbnail, up to seven units',
        child: Chip(
          label: DurationThumbnail(value: value, maxUnits: 7, format: format),
        ),
      ),
      _Example(
        name: 'DurationBoard',
        child: DurationBoard(value: value, format: format),
      ),
      _Example(
        name: 'DurationBoard, line style',
        child: DurationBoard(
          value: value,
          style: DurationBoardStyle.line,
          format: format,
        ),
      ),
      _Example(
        name: 'DurationHeadline',
        child: DurationHeadline(value: value, format: format),
      ),
      _Example(
        name: 'DurationSentence',
        child: DurationSentence(value: value, format: format),
      ),
      _Example(
        name: 'DurationRings',
        child: DurationRings(value: value, format: format),
      ),
      _Example(
        name: 'DurationFull',
        child: DurationFull(value: value, format: format),
      ),
      _Example(
        name: 'DurationFull, vertical',
        child: DurationFull(value: value, axis: Axis.vertical, format: format),
      ),
    ],
  );
}

class _Example extends StatelessWidget {
  const new({required this.name, required this.child});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Text(name, style: Theme.of(context).textTheme.labelLarge),
      child,
    ],
  );
}
