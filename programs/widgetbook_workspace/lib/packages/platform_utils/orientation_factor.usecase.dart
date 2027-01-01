// programs/widgetbook_workspace/lib/packages/platform_utils/orientation_factor.usecase.dart

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:platform_utils/platform_utils.dart' show OrientationFactor;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/platform_utils/showcase_stage.dart'
    show ShowcaseStage;

/// [OrientationFactor.of] for the space this use case is shown in.
@widgetbook.UseCase(name: 'of', type: OrientationFactor)
Widget buildOrientationFactorOf(BuildContext context) => ShowcaseStage(
  results: {
    'MediaQuery.sizeOf': '${MediaQuery.sizeOf(context)}',
    'OrientationFactor.of': OrientationFactor.of(context).name,
  },
);

/// [OrientationFactor.from] for a size chosen with knobs.
@widgetbook.UseCase(name: 'from', type: OrientationFactor)
Widget buildOrientationFactorFrom(BuildContext context) {
  final size = Size(
    context.knobs.double.slider(
      label: 'Width',
      initialValue: 800,
      min: 200,
      max: 1600,
    ),
    context.knobs.double.slider(
      label: 'Height',
      initialValue: 1280,
      min: 200,
      max: 1600,
    ),
  );

  return ShowcaseStage(
    results: {
      'OrientationFactor.from($size)': OrientationFactor.from(size).name,
    },
  );
}

/// [OrientationFactor.setOrientation], which only works in debug builds.
@widgetbook.UseCase(name: 'setOrientation', type: OrientationFactor)
Widget buildOrientationFactorSetOrientation(BuildContext context) {
  final override = context.knobs.objectOrNull.dropdown<Orientation>(
    label: 'to',
    options: Orientation.values,
    initialOption: Orientation.values.last,
    labelBuilder: (value) => value.name,
  );

  return ShowcaseStage(
    results: {
      'OrientationFactor.of': _readAs(
        override,
        () => OrientationFactor.of(context).name,
      ),
      if (!kDebugMode) 'Not a debug build': 'The override is ignored.',
    },
  );
}

/// The result of [read] while the override is [value].
///
/// The override is static, so it is cleared before returning; otherwise it
/// would leak into every other use case.
String _readAs(Orientation? value, String Function() read) {
  OrientationFactor.setOrientation(to: value);
  try {
    return read();
  } finally {
    OrientationFactor.setOrientation();
  }
}
