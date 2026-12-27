// programs/widgetbook_workspace/lib/packages/app_navigation/more_nav_button.usecase.dart
import 'package:app_navigation/app_navigation.dart' show MoreNavButton;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/app_navigation/demo_nav_items.dart'
    show DemoNavItems;

/// Named choices for the current destination knob.
const Map<String, DemoNavItems?> _selections = {
  'None': null,
  'Home (on the dock)': DemoNavItems.home,
  'Library (in overflow)': DemoNavItems.library,
  'Profile (in overflow)': DemoNavItems.profile,
};

/// Interactive use case: every constructor parameter exposed as a knob.
///
/// The button sits on the bottom edge, where a dock puts it, so the
/// popover rises above it.
@widgetbook.UseCase(name: 'Interactive', type: MoreNavButton)
Widget buildMoreNavButtonInteractive(BuildContext context) {
  final selection = context.knobs.object.dropdown<String>(
    label: 'Selected',
    options: _selections.keys.toList(),
    initialOption: 'None',
  );

  final enabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
  );

  final hasOverflow = context.knobs.boolean(
    label: 'Has overflow',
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
    alignment: Alignment.bottomCenter,
    child: MoreNavButton<DemoNavItems>(
      item: DemoNavItems.more,
      size: Size(width, height),
      overflow: hasOverflow ? DemoNavItems.overflow : const [],
      selected: _selections[selection],
      onSelect: enabled ? _ignoreSelect : null,
    ),
  );
}

/// Gallery use case: the button's selected and disabled states.
@widgetbook.UseCase(name: 'State Gallery', type: MoreNavButton)
Widget buildMoreNavButtonStateGallery(BuildContext context) {
  return const _Stage(
    child: Wrap(
      spacing: 48,
      runSpacing: 48,
      alignment: WrapAlignment.center,
      children: [
        _Labelled(
          label: 'Current is on the dock',
          child: MoreNavButton<DemoNavItems>(
            item: DemoNavItems.more,
            size: DemoNavItems.size,
            overflow: DemoNavItems.overflow,
            selected: DemoNavItems.home,
            onSelect: _ignoreSelect,
          ),
        ),
        _Labelled(
          label: 'Current is in overflow',
          child: MoreNavButton<DemoNavItems>(
            item: DemoNavItems.more,
            size: DemoNavItems.size,
            overflow: DemoNavItems.overflow,
            selected: DemoNavItems.library,
            onSelect: _ignoreSelect,
          ),
        ),
        _Labelled(
          label: 'Disabled, no callback',
          child: MoreNavButton<DemoNavItems>(
            item: DemoNavItems.more,
            size: DemoNavItems.size,
            overflow: DemoNavItems.overflow,
            onSelect: null,
          ),
        ),
        _Labelled(
          label: 'Disabled, empty overflow',
          child: MoreNavButton<DemoNavItems>(
            item: DemoNavItems.more,
            size: DemoNavItems.size,
            overflow: [],
            onSelect: _ignoreSelect,
          ),
        ),
      ],
    ),
  );
}

/// Enables the button without reacting to a pick; a use case owns no
/// selection.
void _ignoreSelect(DemoNavItems item) {}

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

/// Padded backdrop shared by every use case; [alignment] places [child].
class _Stage extends StatelessWidget {
  const _Stage({required this.child, this.alignment = Alignment.center});

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: child,
      ),
    );
  }
}
