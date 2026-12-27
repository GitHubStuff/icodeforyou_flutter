// programs/widgetbook_workspace/lib/packages/app_navigation/dock_screen.usecase.dart
import 'package:app_navigation/app_navigation.dart'
    show DockScreen, NavigationCubit;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/app_navigation/demo_nav_items.dart'
    show DemoNavItems;

/// Named button lists for the interactive knob.
const Map<String, List<DemoNavItems>> _buttonLists = {
  'Pinned, more and overflow': DemoNavItems.order,
  'Pinned only': [
    DemoNavItems.home,
    DemoNavItems.search,
    DemoNavItems.settings,
  ],
};

/// Interactive use case: the button list, the button footprint and the
/// width the dock is laid out in exposed as knobs.
///
/// Narrow the screen until a pinned button no longer fits and it is
/// demoted behind `more`. Selection lives in the cubit, so it survives
/// every knob change.
@widgetbook.UseCase(name: 'Interactive', type: DockScreen)
Widget buildDockScreenInteractive(BuildContext context) {
  final listName = context.knobs.object.dropdown<String>(
    label: 'Buttons',
    options: _buttonLists.keys.toList(),
    initialOption: _buttonLists.keys.first,
  );

  final screenWidth = context.knobs.double.slider(
    label: 'Screen width',
    initialValue: 480,
    min: 160,
    max: 800,
    divisions: 64,
  );

  final buttonWidth = context.knobs.double.slider(
    label: 'Button width',
    initialValue: DemoNavItems.size.width,
    min: 48,
    max: 160,
    divisions: 28,
  );

  final buttonHeight = context.knobs.double.slider(
    label: 'Button height',
    initialValue: DemoNavItems.size.height,
    min: 48,
    max: 160,
    divisions: 28,
  );

  return _Stage(
    width: screenWidth,
    // The screen reads its buttons and size once, when its state is
    // created; a new key rebuilds that state when either knob changes.
    child: DockScreen<DemoNavItems>(
      key: ValueKey<(String, double, double)>(
        (listName, buttonWidth, buttonHeight),
      ),
      buttons: _buttonLists[listName]!,
      more: DemoNavItems.more,
      initial: DemoNavItems.initial,
      size: Size(buttonWidth, buttonHeight),
    ),
  );
}

/// Preset use case: the cubit starts on an overflow destination, so the
/// `more` button is drawn selected.
@widgetbook.UseCase(name: 'Overflow Selected', type: DockScreen)
Widget buildDockScreenOverflowSelected(BuildContext context) {
  return _Stage(
    width: 480,
    initialDestinationName: DemoNavItems.library.name,
    child: const DockScreen<DemoNavItems>(
      buttons: DemoNavItems.order,
      more: DemoNavItems.more,
      initial: DemoNavItems.initial,
      size: DemoNavItems.size,
    ),
  );
}

/// Preset use case: a dock two buttons wide, so every pinned destination
/// after the first is demoted behind `more`.
@widgetbook.UseCase(name: 'Narrow', type: DockScreen)
Widget buildDockScreenNarrow(BuildContext context) {
  return _Stage(
    width: DemoNavItems.size.width * 2,
    child: const DockScreen<DemoNavItems>(
      buttons: DemoNavItems.order,
      more: DemoNavItems.more,
      initial: DemoNavItems.initial,
      size: DemoNavItems.size,
    ),
  );
}

/// Provides the [NavigationCubit] the screen reads and lays [child] out
/// [width] wide, centred. Shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.width,
    required this.child,
    this.initialDestinationName = '',
  });

  final double width;
  final Widget child;
  final String initialDestinationName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NavigationCubit>(
      create: (_) => NavigationCubit(
        initialDestinationName: initialDestinationName,
      ),
      child: Center(
        child: SizedBox(width: width, child: child),
      ),
    );
  }
}
