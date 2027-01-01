// programs/widgetbook_workspace/lib/packages/app_navigation/navigation_cubit.usecase.dart

import 'package:app_navigation/app_navigation.dart'
    show NavigationCubit, NavigationState;
import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/app_navigation/class_stage.dart'
    show ClassStage, FactCard;
import 'package:widgetbook_workspace/packages/app_navigation/demo_nav_items.dart'
    show DemoNavItems;

/// [NavigationCubit] without a screen: a button for every call it has,
/// above the state it is in.
@widgetbook.UseCase(name: 'Interactive', type: NavigationCubit)
Widget buildNavigationCubitInteractive(BuildContext context) =>
    BlocProvider<NavigationCubit>(
      create: (_) =>
          NavigationCubit(initialDestinationName: DemoNavItems.initial.name),
      child: BlocBuilder<NavigationCubit, NavigationState>(
        builder: (context, state) => ClassStage(
          children: [
            _StateCard(state),
            _CubitButtons(cubit: context.read<NavigationCubit>()),
          ],
        ),
      ),
    );

/// A [NavigationState], and what `copyWith` changes in it.
@widgetbook.UseCase(name: 'copyWith', type: NavigationState)
Widget buildNavigationStateCopyWith(BuildContext context) {
  final destination = context.knobs.object.dropdown<DemoNavItems>(
    label: 'destinationName',
    options: DemoNavItems.values,
    initialOption: DemoNavItems.search,
    labelBuilder: (item) => item.name,
  );
  final isRailVisible = context.knobs.boolean(label: 'railVisible');
  final original = NavigationState(destinationName: DemoNavItems.initial.name);
  final copy = original.copyWith(
    destinationName: destination.name,
    railVisible: isRailVisible,
  );

  return ClassStage(
    children: [
      const Text('Original'),
      _StateCard(original),
      const Text('copyWith'),
      _StateCard(copy),
      Text('original == copy: ${original == copy}'),
    ],
  );
}

/// Selects a destination or toggles the rail of [cubit].
class _CubitButtons extends StatelessWidget {
  const new({required this.cubit});

  final NavigationCubit cubit;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final item in DemoNavItems.order)
        OutlinedButton(
          onPressed: () => cubit.select(item.name),
          child: Text("select('${item.name}')"),
        ),
      FilledButton(
        onPressed: cubit.toggleRail,
        child: const Text('toggleRail()'),
      ),
    ],
  );
}

/// The members of a [state].
class _StateCard extends StatelessWidget {
  const new(this.state);

  final NavigationState state;

  @override
  Widget build(BuildContext context) => FactCard(
    title: 'NavigationState',
    facts: {
      'destinationName': state.destinationName,
      'railVisible': state.railVisible,
    },
  );
}
