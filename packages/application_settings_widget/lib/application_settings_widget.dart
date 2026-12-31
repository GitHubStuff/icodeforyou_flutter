// packages/application_settings_widget/lib/application_settings_widget.dart
/// Settings screens that follow the look of the host platform.
library;

import 'package:application_settings_widget/src/cupertino_settings.dart'
    show CupertinoSettings;
import 'package:application_settings_widget/src/material_settings.dart'
    show MaterialSettings;
import 'package:flutter/widgets.dart';
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:search_widget/search_widget.dart' show SearchWidget;
import 'package:speech_input/speech_input.dart' show SpeechInput;

export 'src/cupertino_settings.dart';
export 'src/material_settings.dart';

/// Shows the settings screen that suits [OSPlatform.current].
///
/// Android and Linux get [MaterialSettings]. iOS, macOS, web and Windows get
/// [CupertinoSettings]. Fuchsia throws an [UnimplementedError].
final class ApplicationSettingsWidget extends StatelessWidget {
  /// Creates the settings screen for the current platform.
  const new({this.settings = const [], super.key});

  /// The settings, in display order.
  final List<Widget> settings;

  /// Navigation table name.
  static const String route = '/application_settings_widget';

  @override
  Widget build(BuildContext context) {
    switch (OSPlatform.current) {
      case OSPlatform.android:
      case OSPlatform.linux:
        return MaterialSettings(
          searchWidget: SearchWidget(speechInput: SpeechInput()),
          settings: settings,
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
          settings: settings,
        );
    }
  }
}
