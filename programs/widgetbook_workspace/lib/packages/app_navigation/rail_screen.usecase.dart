// programs/widgetbook_workspace/lib/packages/app_navigation/rail_screen.usecase.dart
import 'package:app_navigation/app_navigation.dart'
    show NavigationCubit, RailScreen;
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
/// height the rail is laid out in exposed as knobs.
///
/// Shorten the screen until a pinned button no longer fits and it is
/// demoted behind `more`. Selection lives in the cubit, so it survives
/// every knob change.
@widgetbook.UseCase(name: 'Interactive', type: RailScreen)
Widget buildRailScreenInteractive(BuildContext context) {
  final listName = context.knobs.object.dropdown<String>(
    label: 'Buttons',
    options: _buttonLists.keys.toList(),
    initialOption: _buttonLists.keys.first,
  );

  final screenHeight = context.knobs.double.slider(
    label: 'Screen height',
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
    height: screenHeight,
    // The screen reads its buttons and size once, when its state is
    // created; a new key rebuilds that state when either knob changes.
    child: RailScreen<DemoNavItems>(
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
@widgetbook.UseCase(name: 'Overflow Selected', type: RailScreen)
Widget buildRailScreenOverflowSelected(BuildContext context) {
  return _Stage(
    height: 480,
    initialDestinationName: DemoNavItems.library.name,
    child: const RailScreen<DemoNavItems>(
      buttons: DemoNavItems.order,
      more: DemoNavItems.more,
      initial: DemoNavItems.initial,
      size: DemoNavItems.size,
    ),
  );
}

/// Preset use case: a rail two buttons tall, so every pinned destination
/// after the first is demoted behind `more`.
@widgetbook.UseCase(name: 'Short', type: RailScreen)
Widget buildRailScreenShort(BuildContext context) {
  return _Stage(
    height: DemoNavItems.size.height * 2,
    child: const RailScreen<DemoNavItems>(
      buttons: DemoNavItems.order,
      more: DemoNavItems.more,
      initial: DemoNavItems.initial,
      size: DemoNavItems.size,
    ),
  );
}

/// Provides the [NavigationCubit] the screen reads and lays [child] out
/// [height] tall, centred. Shared by every use case.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.height,
    required this.child,
    this.initialDestinationName = '',
  });

  final double height;
  final Widget child;
  final String initialDestinationName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NavigationCubit>(
      create: (_) => NavigationCubit(
        initialDestinationName: initialDestinationName,
      ),
      child: Center(
        child: SizedBox(height: height, child: child),
      ),
    );
  }
}
