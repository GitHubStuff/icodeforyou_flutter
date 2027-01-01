// programs/widgetbook_workspace/lib/packages/application_settings_widget/platform_settings.usecase.dart

import 'package:application_settings_widget/application_settings_widget.dart'
    show ApplicationSettingsWidget;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// [ApplicationSettingsWidget], which picks the look of the platform that
/// Widgetbook runs on.
@widgetbook.UseCase(name: 'This Platform', type: ApplicationSettingsWidget)
Widget buildApplicationSettingsWidgetThisPlatform(BuildContext context) =>
    const Material(
      child: ApplicationSettingsWidget(
        settings: [
          ListTile(leading: Icon(Icons.wifi), title: Text('Network')),
          ListTile(leading: Icon(Icons.volume_up), title: Text('Sound')),
          ListTile(leading: Icon(Icons.info), title: Text('About')),
        ],
      ),
    );
