// programs/widgetbook_workspace/lib/packages/platform_utils/form_factor.usecase.dart

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:platform_utils/platform_utils.dart' show FormFactor;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/platform_utils/showcase_stage.dart'
    show ShowcaseStage;

/// [FormFactor.of] for the space this use case is shown in.
@widgetbook.UseCase(name: 'of', type: FormFactor)
Widget buildFormFactorOf(BuildContext context) => ShowcaseStage(
  results: {
    'MediaQuery.sizeOf': '${MediaQuery.sizeOf(context)}',
    'FormFactor.of': FormFactor.of(context).name,
  },
);

/// [FormFactor.from] for a size chosen with knobs.
///
/// The size only matters on Android and iOS: a browser is always `web` and a
/// desktop system is always `desktop`.
@widgetbook.UseCase(name: 'from', type: FormFactor)
Widget buildFormFactorFrom(BuildContext context) {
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
    results: {'FormFactor.from($size)': FormFactor.from(size).name},
  );
}

/// [FormFactor.setFormFactor], which only works in debug builds.
@widgetbook.UseCase(name: 'setFormFactor', type: FormFactor)
Widget buildFormFactorSetFormFactor(BuildContext context) {
  final override = context.knobs.objectOrNull.dropdown<FormFactor>(
    label: 'to',
    options: FormFactor.values,
    initialOption: FormFactor.values.last,
    labelBuilder: (value) => value.name,
  );

  return ShowcaseStage(
    results: {
      'FormFactor.of': _readAs(override, () => FormFactor.of(context).name),
      if (!kDebugMode) 'Not a debug build': 'The override is ignored.',
    },
  );
}

/// The result of [read] while the override is [value].
///
/// The override is static, so it is cleared before returning; otherwise it
/// would leak into every other use case.
String _readAs(FormFactor? value, String Function() read) {
  FormFactor.setFormFactor(to: value);
  try {
    return read();
  } finally {
    FormFactor.setFormFactor();
  }
}
