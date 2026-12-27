// programs/widgetbook_workspace/lib/packages/json_converts/converter_stage.dart

import 'package:material_ui/material_ui.dart';

/// Backdrop shared by the `json_converts` use cases.
class ConverterStage extends StatelessWidget {
  /// Creates a stage that shows [children] below [title] and [hint].
  const ConverterStage({
    required this.title,
    required this.hint,
    required this.children,
    super.key,
  });

  /// The name of the member on display.
  final String title;

  /// What the use case shows.
  final String hint;

  /// The results to show.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(title, style: textTheme.titleLarge),
                Text(hint, style: textTheme.bodyMedium),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A [label] and its [value] on one row, with an optional [leading] widget.
class ResultTile extends StatelessWidget {
  /// Creates a row that shows [label] and [value].
  const ResultTile({
    required this.label,
    required this.value,
    this.leading,
    super.key,
  });

  /// What went into the conversion, or the name of the result.
  final String label;

  /// The result.
  final String value;

  /// Shown before [label], for example a color swatch.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      spacing: 16,
      children: [
        ?leading,
        Text(label, style: textTheme.labelLarge),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodyMedium,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
