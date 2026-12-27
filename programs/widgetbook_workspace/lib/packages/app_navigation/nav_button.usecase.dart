// programs/widgetbook_workspace/lib/packages/app_navigation/nav_button.usecase.dart
import 'package:app_navigation/app_navigation.dart' show NavButton;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/app_navigation/demo_nav_items.dart'
    show DemoNavItems;

/// Interactive use case: every constructor parameter exposed as a knob.
@widgetbook.UseCase(name: 'Interactive', type: NavButton)
Widget buildNavButtonInteractive(BuildContext context) {
  final item = context.knobs.object.dropdown<DemoNavItems>(
    label: 'Item',
    options: DemoNavItems.values,
    initialOption: DemoNavItems.home,
    labelBuilder: (item) => item.name,
  );

  final selected = context.knobs.boolean(label: 'Selected');

  final enabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
  );

  final width = context.knobs.double.slider(
    label: 'Width',
    initialValue: DemoNavItems.size.width,
    min: 48,
    max: 160,
    divisions: 28,
  );

  final height = context.knobs.double.slider(
    label: 'Height',
    initialValue: DemoNavItems.size.height,
    min: 48,
    max: 160,
    divisions: 28,
  );

  return _Stage(
    child: NavButton<DemoNavItems>(
      item: item,
      size: Size(width, height),
      selected: selected,
      onTap: enabled ? _ignoreTap : null,
    ),
  );
}

/// Gallery use case: icon and caption, icon only, caption only.
@widgetbook.UseCase(name: 'Content Gallery', type: NavButton)
Widget buildNavButtonContentGallery(BuildContext context) {
  const items = {
    'Icon and caption': DemoNavItems.home,
    'Icon only': DemoNavItems.iconOnly,
    'Caption only': DemoNavItems.captionOnly,
  };

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in items.entries)
          _Labelled(
            label: entry.key,
            child: NavButton<DemoNavItems>(
              item: entry.value,
              size: DemoNavItems.size,
              onTap: _ignoreTap,
            ),
          ),
      ],
    ),
  );
}

/// Gallery use case: every combination of selected and enabled.
@widgetbook.UseCase(name: 'State Gallery', type: NavButton)
Widget buildNavButtonStateGallery(BuildContext context) {
  const states = {
    'Unselected': (selected: false, enabled: true),
    'Selected': (selected: true, enabled: true),
    'Unselected, disabled': (selected: false, enabled: false),
    'Selected, disabled': (selected: true, enabled: false),
  };

  return _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        for (final entry in states.entries)
          _Labelled(
            label: entry.key,
            child: NavButton<DemoNavItems>(
              item: DemoNavItems.home,
              size: DemoNavItems.size,
              selected: entry.value.selected,
              onTap: entry.value.enabled ? _ignoreTap : null,
            ),
          ),
      ],
    ),
  );
}

/// Enables a button without reacting to it; a use case owns no selection.
void _ignoreTap(DemoNavItems item) {}

/// A gallery entry: [child] above a [label] naming what it shows.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        child,
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

/// Centred, padded backdrop shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: child,
      ),
    );
  }
}
