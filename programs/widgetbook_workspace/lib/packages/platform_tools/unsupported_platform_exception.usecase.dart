// programs/widgetbook_workspace/lib/packages/platform_tools/unsupported_platform_exception.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:platform_tools/platform_tools.dart'
    show OSPlatform, UnsupportedPlatformException;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;
import 'package:widgetbook_workspace/packages/platform_tools/showcase_stage.dart';

/// Anchors the [UnsupportedPlatformException] use cases in the Widgetbook
/// navigation tree.
class UnsupportedPlatformExceptionShowcase extends StatelessWidget {
  /// Creates an [UnsupportedPlatformExceptionShowcase] around [children].
  const UnsupportedPlatformExceptionShowcase({
    required this.children,
    super.key,
  });

  /// The results to display.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ShowcaseStage(children: children);
}

/// [UnsupportedPlatformException.platform] read from a caught exception.
@UseCase(name: 'platform', type: UnsupportedPlatformExceptionShowcase)
Widget platformUseCase(BuildContext context) {
  final platform = _platformKnob(context, label: 'platform');

  return UnsupportedPlatformExceptionShowcase(
    children: [
      ResultTile(
        label: 'on UnsupportedPlatformException catch (e) => e.platform',
        value: _throwAndCatch(platform).platform.name,
      ),
    ],
  );
}

/// [UnsupportedPlatformException.toString] for the selected platform.
@UseCase(name: 'toString', type: UnsupportedPlatformExceptionShowcase)
Widget toStringUseCase(BuildContext context) {
  final platform = _platformKnob(context, label: 'platform');

  return UnsupportedPlatformExceptionShowcase(
    children: [
      ResultTile(
        label: 'UnsupportedPlatformException(${platform.name}).toString()',
        value: UnsupportedPlatformException(platform).toString(),
      ),
    ],
  );
}

/// Value equality: exceptions match when their platforms match.
@UseCase(name: 'equality', type: UnsupportedPlatformExceptionShowcase)
Widget equalityUseCase(BuildContext context) {
  final first = UnsupportedPlatformException(
    _platformKnob(context, label: 'first'),
  );
  final second = UnsupportedPlatformException(
    _platformKnob(context, label: 'second'),
  );

  return UnsupportedPlatformExceptionShowcase(
    children: [
      ResultTile(label: 'first == second', value: '${first == second}'),
      ResultTile(
        label: 'first.hashCode == second.hashCode',
        value: '${first.hashCode == second.hashCode}',
      ),
    ],
  );
}

OSPlatform _platformKnob(BuildContext context, {required String label}) =>
    context.knobs.object.dropdown<OSPlatform>(
      label: label,
      options: OSPlatform.values,
      initialOption: OSPlatform.fuchsia,
      labelBuilder: (platform) => platform.name,
    );

UnsupportedPlatformException _throwAndCatch(OSPlatform platform) {
  try {
    throw UnsupportedPlatformException(platform);
  } on UnsupportedPlatformException catch (exception) {
    return exception;
  }
}
