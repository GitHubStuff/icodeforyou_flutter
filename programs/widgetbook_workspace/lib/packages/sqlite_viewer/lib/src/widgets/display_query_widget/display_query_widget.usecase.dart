// programs/widgetbook_workspace/lib/packages/sqlite_viewer/lib/src/widgets/display_query_widget/display_query_widget.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart'
    show DisplayQueryWidget, DisplayQueryWidgetState, TextHandling;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sqlite_viewer/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/sqlite_viewer/sample_database.dart'
    show SampleRow, sampleColumns, sampleRows;

const double _gridHeight = 220;

/// Text too long for its column.
const List<SampleRow> _longRows = [
  {'id': 1, 'note': 'A note that goes on for longer than its column is wide'},
];

/// [DisplayQueryWidget] with knobs for how it shows its rows.
@widgetbook.UseCase(name: 'Interactive', type: DisplayQueryWidget)
Widget buildDisplayQueryWidgetInteractive(BuildContext context) => Material(
  child: _SampleGrid(
    rows: context.knobs.boolean(label: 'Has rows', initialValue: true)
        ? sampleRows
        : const [],
    showRowNumbers: context.knobs.boolean(label: 'showRowNumbers'),
    nullValueDisplay: context.knobs.string(
      label: 'nullValueDisplay',
      initialValue: 'NULL',
    ),
  ),
);

/// The same long text in each [TextHandling].
@widgetbook.UseCase(name: 'Gallery', type: TextHandling)
Widget buildTextHandlingGallery(BuildContext context) => ClassStage(
  children: [
    for (final textHandling in TextHandling.values) ...[
      Text(textHandling.name),
      SizedBox(
        height: _gridHeight,
        child: _SampleGrid(
          columns: const ['id', 'note'],
          rows: _longRows,
          textHandling: textHandling,
          maxColumnWidth: 160,
        ),
      ),
    ],
  ],
);

/// [DisplayQueryWidgetState] reached from outside through a [GlobalKey].
@widgetbook.UseCase(name: 'Global Key', type: DisplayQueryWidgetState)
Widget buildDisplayQueryWidgetStateGlobalKey(BuildContext context) =>
    const _StateDemo();

class _StateDemo extends StatefulWidget {
  const new();

  @override
  State<_StateDemo> createState() => _StateDemoState();
}

class _StateDemoState extends State<_StateDemo> {
  final GlobalKey<DisplayQueryWidgetState> _gridKey = GlobalKey();

  Map<String, Object?> _facts = const {};

  void _inspect() {
    final state = _gridKey.currentState;
    if (state == null) return;
    setState(
      () => _facts = {
        'mounted': state.mounted,
        'widget.columns': state.widget.columns.join(', '),
        'widget.rows': state.widget.rows.length,
        'context.size': state.context.size,
      },
    );
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      SizedBox(
        height: _gridHeight,
        child: _SampleGrid(gridKey: _gridKey),
      ),
      FilledButton(onPressed: _inspect, child: const Text('Inspect')),
      FactCard(title: 'DisplayQueryWidgetState', facts: _facts),
    ],
  );
}

/// A grid in the colors of the theme.
class _SampleGrid extends StatelessWidget {
  const new({
    this.columns = sampleColumns,
    this.rows = sampleRows,
    this.textHandling = TextHandling.trunc,
    this.showRowNumbers = false,
    this.nullValueDisplay = 'NULL',
    this.maxColumnWidth = 300,
    this.gridKey,
  });

  final List<String> columns;
  final List<SampleRow> rows;
  final TextHandling textHandling;
  final bool showRowNumbers;
  final String nullValueDisplay;
  final double maxColumnWidth;
  final GlobalKey<DisplayQueryWidgetState>? gridKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rowStyle = theme.textTheme.bodyMedium ?? const TextStyle();

    return DisplayQueryWidget(
      key: gridKey,
      columns: columns,
      rows: rows,
      evenRowStyle: rowStyle,
      oddRowStyle: rowStyle,
      oddRowColor: theme.colorScheme.surfaceContainerLow,
      headerBackgroundColor: theme.colorScheme.surfaceContainerHighest,
      textHandling: textHandling,
      showRowNumbers: showRowNumbers,
      nullValueDisplay: nullValueDisplay,
      maxColumnWidth: maxColumnWidth,
    );
  }
}
