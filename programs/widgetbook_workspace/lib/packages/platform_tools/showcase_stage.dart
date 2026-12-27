// programs/widgetbook_workspace/lib/packages/platform_tools/showcase_stage.dart

import 'package:material_ui/material_ui.dart';

const double _maxWidth = 480;
const double _padding = 24;

/// The page shared by every `platform_tools` use case: a centred, scrollable
/// column of [children].
class ShowcaseStage extends StatelessWidget {
  /// Creates a [ShowcaseStage] around [children].
  const ShowcaseStage({required this.children, super.key});

  /// The content, laid out top to bottom.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(_padding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ),
  );
}

/// One row of a showcase: the expression in [label] and the [value] it
/// evaluated to.
class ResultTile extends StatelessWidget {
  /// Creates a [ResultTile] pairing [label] with [value].
  const ResultTile({required this.label, required this.value, super.key});

  /// The expression that was evaluated.
  final String label;

  /// The result of the expression.
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      title: Text(label, style: textTheme.bodySmall),
      subtitle: Text(value, style: textTheme.titleMedium),
    );
  }
}
