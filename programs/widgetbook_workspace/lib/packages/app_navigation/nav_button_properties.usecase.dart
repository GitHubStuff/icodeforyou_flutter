// programs/widgetbook_workspace/lib/packages/app_navigation/nav_button_properties.usecase.dart

import 'package:app_navigation/app_navigation.dart'
    show NavButtonProperties, NavSlot;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/app_navigation/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/app_navigation/demo_nav_items.dart'
    show DemoNavItems;

/// What an enum has to supply to be a [NavButtonProperties].
@widgetbook.UseCase(name: 'Example', type: NavButtonProperties)
Widget buildNavButtonPropertiesExample(BuildContext context) => ClassStage(
  children: [
    for (final NavButtonProperties item in DemoNavItems.values)
      FactCard(
        title: item.name,
        facts: {
          'slot': item.slot.name,
          'caption': item.caption,
          'has an iconData': item.iconData != null,
          'haptic': item.haptic.name,
        },
      ),
  ],
);

/// The destinations of an app, by the [NavSlot] their button goes in.
@widgetbook.UseCase(name: 'Values', type: NavSlot)
Widget buildNavSlotValues(BuildContext context) => ClassStage(
  children: [
    for (final slot in NavSlot.values)
      FactCard(
        title: slot.name,
        facts: {
          'destinations': [
            for (final item in DemoNavItems.order)
              if (item.slot == slot) item.name,
          ].join(', '),
        },
      ),
  ],
);
