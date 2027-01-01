// programs/widgetbook_workspace/lib/packages/platform_utils/frame_refresh_rate.usecase.dart

import 'package:material_ui/material_ui.dart';
import 'package:platform_utils/platform_utils.dart' show FrameRefreshRate;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/platform_utils/showcase_stage.dart'
    show ShowcaseStage;

/// Every [FrameRefreshRate] with the time it leaves for one frame.
@widgetbook.UseCase(name: 'Gallery', type: FrameRefreshRate)
Widget buildFrameRefreshRateGallery(BuildContext context) => ShowcaseStage(
  results: {
    for (final rate in FrameRefreshRate.values)
      rate.name: _format(rate.duration),
    'preset': _format(FrameRefreshRate.preset),
  },
);

String _format(Duration duration) => '${duration.inMicroseconds} µs per frame';
