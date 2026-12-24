// packages/application_settings_widget/lib/application_settings_widget.dart
/// Local root export
library;

import 'package:application_settings_widget/application_settings_widget.dart'
    show MaterialSettings;
import 'package:application_settings_widget/src/cupertino_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:search_widget/search_widget.dart' show SearchWidget;
import 'package:speech_input/speech_input.dart';

export 'src/cupertino_settings.dart';
export 'src/material_settings.dart';

///
final class ApplicationSettingsWidget extends StatelessWidget {
  ///
  const ApplicationSettingsWidget({super.key});

  /// For Navigaation
  static const String route = '/application_settings_widget';

  @override
  Widget build(BuildContext context) {
    switch (OSPlatform.current) {
      case OSPlatform.android:
      case OSPlatform.linux:
        return MaterialSettings(
          searchWidget: SearchWidget(speechInput: SpeechInput()),
          settings: const [],
        );

      case OSPlatform.fuchsia:
        throw UnimplementedError();
      case OSPlatform.iOS:
      case OSPlatform.macOS:
      case OSPlatform.web:
      case OSPlatform.windows:
        return CupertinoSettings(
          searchWidget: SearchWidget(speechInput: SpeechInput()),
          captionWidget: const Text('Settings'),
          settings: const [],
        );
    }
  }
}
