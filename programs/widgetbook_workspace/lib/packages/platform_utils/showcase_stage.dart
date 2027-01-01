// programs/widgetbook_workspace/lib/packages/platform_utils/showcase_stage.dart

import 'package:material_ui/material_ui.dart';

/// Backdrop shared by the `platform_utils` use cases.
class ShowcaseStage extends StatelessWidget {
  /// Creates a stage that shows [results] in order, name first.
  const new({required this.results, super.key});

  /// The results to show, each under the expression that gave it.
  final Map<String, String> results;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(key: expression, value: result)
                  in results.entries)
                ListTile(title: Text(expression), subtitle: Text(result)),
            ],
          ),
        ),
      ),
    ),
  );
}
