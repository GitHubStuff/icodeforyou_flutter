// programs/widgetbook_workspace/lib/packages/platform_tools/os_platform.usecase.dart

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' show UseCase;
import 'package:widgetbook_workspace/packages/platform_tools/showcase_stage.dart';

/// Anchors the [OSPlatform] use cases in the Widgetbook navigation tree.
class OSPlatformShowcase extends StatelessWidget {
  /// Creates an [OSPlatformShowcase] around [children].
  const OSPlatformShowcase({required this.children, super.key});

  /// The results to display.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ShowcaseStage(children: children);
}

/// [OSPlatform.current] on the host, beside the framework values behind it.
@UseCase(name: 'current', type: OSPlatformShowcase)
Widget currentUseCase(BuildContext context) => OSPlatformShowcase(
  children: [
    ResultTile(label: 'OSPlatform.current', value: OSPlatform.current.name),
    ResultTile(
      label: 'defaultTargetPlatform',
      value: defaultTargetPlatform.name,
    ),
    const ResultTile(label: 'kIsWeb', value: '$kIsWeb'),
  ],
);

/// [OSPlatform.override] forcing [OSPlatform.current]; set the knob to null
/// to see the platform resolved at runtime.
@UseCase(name: 'override', type: OSPlatformShowcase)
Widget overrideUseCase(BuildContext context) {
  final platform = context.knobs.objectOrNull.dropdown<OSPlatform>(
    label: 'to',
    options: OSPlatform.values,
    initialOption: OSPlatform.iOS,
    labelBuilder: (platform) => platform.name,
  );

  return OSPlatformShowcase(
    children: [
      if (!kDebugMode) const _OverrideDisabledNotice(),
      ResultTile(
        label: 'OSPlatform.override(to: ${platform?.name})',
        value: _readAs(platform, () => OSPlatform.current.name),
      ),
      ResultTile(
        label: 'OSPlatform.isMobile()',
        value: _readAs(platform, () => '${OSPlatform.isMobile()}'),
      ),
    ],
  );
}

/// [OSPlatform.isMobile] for every platform, side by side.
@UseCase(name: 'isMobile', type: OSPlatformShowcase)
Widget isMobileUseCase(BuildContext context) => OSPlatformShowcase(
  children: [
    if (kDebugMode)
      for (final platform in OSPlatform.values)
        ResultTile(
          label: platform.name,
          value: _readAs(platform, () => '${OSPlatform.isMobile()}'),
        )
    else ...[
      const _OverrideDisabledNotice(),
      ResultTile(
        label: OSPlatform.current.name,
        value: '${OSPlatform.isMobile()}',
      ),
    ],
  ],
);

/// Evaluates [read] with [OSPlatform.current] forced to [platform].
///
/// The override is static, so it is cleared before returning; otherwise it
/// would leak into every other use case in the running Widgetbook.
String _readAs(OSPlatform? platform, String Function() read) {
  OSPlatform.override(to: platform);
  try {
    return read();
  } finally {
    OSPlatform.override();
  }
}

/// Explains why results show the host platform outside debug builds.
class _OverrideDisabledNotice extends StatelessWidget {
  const _OverrideDisabledNotice();

  @override
  Widget build(BuildContext context) => const ListTile(
    leading: Icon(Icons.info_outline),
    title: Text(
      'OSPlatform.override only works in debug builds. '
      'Showing the host platform.',
    ),
  );
}
