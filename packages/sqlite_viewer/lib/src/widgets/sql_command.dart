// packages/sqlite_viewer/lib/src/widgets/sql_command.dart

import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/src/utils/query_validator.dart';

/// The text style of the button's label.
const TextStyle _style = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
);

/// The text style of the query being edited.
const TextStyle _editorStyle = TextStyle(
  fontFamily: 'monospace',
  fontSize: 14,
);

const double _editorWidth = 480;
const int _editorMinLines = 3;
const int _editorMaxLines = 8;

/// {@template sql_command}
/// A button that is the entry point for entering SQL commands against the
/// database being viewed.
///
/// Renders an [ElevatedButton] labelled `'Enter SQL commands'`. Pressing it
/// opens a dialog with a query editor. The editor validates the text with
/// [QueryValidator] as it is typed, so only a read-only query can be run.
///
/// When the user presses Run, the dialog closes and [onExecute] receives
/// the trimmed query. Cancelling the dialog calls nothing.
///
/// The widget knows nothing about how a query is executed:
///
/// ```dart
/// SqlCommand(
///   onExecute: (sql) => cubit.executeQuery(sql),
/// )
/// ```
/// {@endtemplate}
class SqlCommand extends StatelessWidget {
  /// {@macro sql_command}
  const new({
    required this.onExecute,
    this.initialQuery,
    super.key,
  });

  /// Called with the validated, trimmed query when the user presses Run.
  final ValueChanged<String> onExecute;

  /// The query the editor starts with, typically the one last executed.
  ///
  /// The editor starts empty when this is `null`.
  final String? initialQuery;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _editAndExecute(context),
      child: _child(),
    );
  }

  /// Opens the editor and hands the query to [onExecute] if one was run.
  Future<void> _editAndExecute(BuildContext context) async {
    final query = await showDialog<String>(
      context: context,
      // The nearest navigator is the one that has this widget's theme and
      // localizations; the root may belong to a host such as Widgetbook.
      useRootNavigator: false,
      builder: (_) => _SqlEditorDialog(initialQuery: initialQuery ?? ''),
    );
    if (query != null) onExecute(query);
  }

  /// Builds the button's label.
  Widget _child() {
    return const Text(
      'Enter SQL commands',
      style: _style,
    );
  }
}

/// A dialog for writing one read-only query.
///
/// Pops with the trimmed query when the user presses Run, and with `null`
/// when the dialog is cancelled or dismissed.
class _SqlEditorDialog extends StatefulWidget {
  const new({required this.initialQuery});

  final String initialQuery;

  @override
  State<_SqlEditorDialog> createState() => _SqlEditorDialogState();
}

class _SqlEditorDialogState extends State<_SqlEditorDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Why [query] cannot be run, or `null` when it can.
  String? _problemWith(String query) => QueryValidator.validate(query).match(
    (failure) => failure.message,
    (_) => null,
  );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final query = value.text.trim();
        // An empty editor is not an error yet; it just cannot be run.
        final problem = query.isEmpty ? null : _problemWith(query);
        final canRun = query.isNotEmpty && problem == null;

        return AlertDialog(
          title: const Text('Run a query'),
          // Keeps the editor reachable when the keyboard is up.
          scrollable: true,
          content: SizedBox(
            width: _editorWidth,
            child: TextField(
              controller: _controller,
              autofocus: true,
              minLines: _editorMinLines,
              maxLines: _editorMaxLines,
              style: _editorStyle,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: 'SELECT * FROM table_name',
                border: const OutlineInputBorder(),
                errorText: problem,
                errorMaxLines: 2,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: canRun ? () => Navigator.of(context).pop(query) : null,
              child: const Text('Run'),
            ),
          ],
        );
      },
    );
  }
}
