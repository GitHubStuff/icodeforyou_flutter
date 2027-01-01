// programs/widgetbook_workspace/lib/packages/custom_errors/custom_errors.usecase.dart

import 'package:custom_errors/custom_errors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart';

/// Anchor widget for the `custom_errors` use cases.
///
/// Errors are not widgets, so this showcase gives Widgetbook a [Type] to
/// hang the use cases on and a shared layout to present them in.
class CustomErrorsShowcase extends StatelessWidget {
  /// Creates a showcase that stacks [children] in a centred column.
  const new({required this.children, super.key});

  /// The tiles describing a single error.
  final List<Widget> children;

  static const double _maxWidth = 480;
  static const double _padding = 24;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows what [NotInitializedError] reports for the knob's `message`.
@UseCase(name: 'NotInitializedError', type: CustomErrorsShowcase)
Widget notInitializedErrorUseCase(BuildContext context) {
  final message = _messageKnob(context, initialValue: '_isHidden');
  final error = NotInitializedError(message);

  return CustomErrorsShowcase(
    children: _errorTiles(
      throwWhen: 'Something is used before it has been initialized.',
      source: "throw NotInitializedError('$message');",
      error: error,
      message: error.message,
    ),
  );
}

/// Shows what [AlreadyInitializedError] reports for the knob's `message`.
@UseCase(name: 'AlreadyInitializedError', type: CustomErrorsShowcase)
Widget alreadyInitializedErrorUseCase(BuildContext context) {
  final message = _messageKnob(
    context,
    initialValue: 'ThemeModeRegistry',
  );
  final error = AlreadyInitializedError(message);

  return CustomErrorsShowcase(
    children: _errorTiles(
      throwWhen: 'Something is initialized a second time.',
      source: "throw AlreadyInitializedError('$message');",
      error: error,
      message: error.message,
    ),
  );
}

/// Shows what [PluginError] reports for the knob's `message`.
@UseCase(name: 'PluginError', type: CustomErrorsShowcase)
Widget pluginErrorUseCase(BuildContext context) {
  final message = _messageKnob(
    context,
    initialValue: 'status_bar_ios.setHidden',
  );
  final error = PluginError(message);

  return CustomErrorsShowcase(
    children: _errorTiles(
      throwWhen: 'A plugin call fails and cannot be recovered from.',
      source: "throw PluginError('$message');",
      error: error,
      message: error.message,
    ),
  );
}

@UseCase(name: 'ThemeStorageException', type: CustomErrorsShowcase)
Widget themeStorageExceptionUseCase(BuildContext context) {
  final message = _messageKnob(context, initialValue: 'Saving the theme');
  final exception = ThemeStorageException(message);

  return CustomErrorsShowcase(
    children: _errorTiles(
      throwWhen: 'The theme cannot be read from or written to storage.',
      source: "throw ThemeStorageException('$message');",
      error: exception,
      message: exception.message,
    ),
  );
}

String _messageKnob(BuildContext context, {required String initialValue}) {
  return context.knobs.string(
    label: 'message',
    initialValue: initialValue,
  );
}

List<Widget> _errorTiles({
  required String throwWhen,
  required String source,
  required Object error,
  required String message,
}) {
  return [
    _ResultTile(label: 'Throw it when', value: throwWhen),
    _ResultTile(label: 'Usage', value: source, isCode: true),
    _ResultTile(label: 'runtimeType', value: '${error.runtimeType}'),
    _ResultTile(label: 'message', value: message),
    _ResultTile(label: 'toString()', value: '$error', isCode: true),
  ];
}

class _ResultTile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.isCode = false,
  });

  final String label;
  final String value;
  final bool isCode;

  static const double _gap = 4;
  static const double _spacing = 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = isCode
        ? theme.textTheme.bodyLarge?.copyWith(fontFamily: 'monospace')
        : theme.textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.only(bottom: _spacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: _gap),
          SelectableText(value, style: valueStyle),
        ],
      ),
    );
  }
}
