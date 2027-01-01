// programs/widgetbook_workspace/lib/packages/platform_utils/platform_optimizer.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:platform_tools/platform_tools.dart'
    show OSPlatform, UnsupportedPlatformException;
import 'package:platform_utils/platform_utils.dart' show PlatformOptimizer;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/platform_utils/showcase_stage.dart'
    show ShowcaseStage;

/// The [PlatformOptimizer] values for a platform and a width set by knobs.
///
/// Fuchsia is the one platform it does not support.
@widgetbook.UseCase(name: 'Interactive', type: PlatformOptimizer)
Widget buildPlatformOptimizerInteractive(BuildContext context) {
  final platform = context.knobs.object.dropdown<OSPlatform>(
    label: 'Platform',
    options: OSPlatform.values,
    initialOption: OSPlatform.current,
    labelBuilder: (platform) => platform.name,
  );
  final width = context.knobs.double.slider(
    label: 'Widget width',
    initialValue: 400,
    min: 50,
    max: 1600,
  );

  return ShowcaseStage(
    results: _tuningOf(PlatformOptimizer(platform: platform), width),
  );
}

/// The frame rate before and after [PlatformOptimizer.resolveFrameRate] has
/// read it from this display.
@widgetbook.UseCase(name: 'resolveFrameRate', type: PlatformOptimizer)
Widget buildPlatformOptimizerResolveFrameRate(BuildContext context) {
  final optimizer = PlatformOptimizer();
  final fallback = optimizer.calculateOptimalFrameRate();
  optimizer.resolveFrameRate(context);
  final resolved = optimizer.calculateOptimalFrameRate();

  return ShowcaseStage(
    results: {
      'Before resolveFrameRate': '${fallback.inMicroseconds} µs per frame',
      'After resolveFrameRate': '${resolved.inMicroseconds} µs per frame',
    },
  );
}

Map<String, String> _tuningOf(PlatformOptimizer optimizer, double width) {
  try {
    return {
      'getCurrentPlatformName': optimizer.getCurrentPlatformName(),
      'calculateOptimalParticleCount':
          '${optimizer.calculateOptimalParticleCount(width)}',
      'calculateParticleStep': '${optimizer.calculateParticleStep()}',
      'isHighPerformanceModeEnabled':
          '${optimizer.isHighPerformanceModeEnabled()}',
    };
  } on UnsupportedPlatformException catch (error) {
    return {'Threw': '$error'};
  }
}
