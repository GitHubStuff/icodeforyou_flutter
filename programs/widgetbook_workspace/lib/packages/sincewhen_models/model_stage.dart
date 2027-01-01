// programs/widgetbook_workspace/lib/packages/sincewhen_models/model_stage.dart

import 'package:material_ui/material_ui.dart';

/// Backdrop shared by the `sincewhen_models` use cases: an original model
/// beside the copy that a use case made of it.
class ModelStage extends StatelessWidget {
  /// Creates a stage that compares [original] with [copy].
  const new({
    required this.original,
    required this.copy,
    this.header,
    super.key,
  });

  /// The model before `copyWith`.
  final Object original;

  /// The model after `copyWith`.
  final Object copy;

  /// Shown above the models.
  final Widget? header;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              ?header,
              _ModelCard(title: 'Original', model: original),
              _ModelCard(title: 'copyWith', model: copy),
              Text('original == copy: ${original == copy}'),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A [model] as text, under its [title].
class _ModelCard extends StatelessWidget {
  const new({required this.title, required this.model});

  final String title;
  final Object model;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(title: Text(title), subtitle: Text('$model')),
  );
}
