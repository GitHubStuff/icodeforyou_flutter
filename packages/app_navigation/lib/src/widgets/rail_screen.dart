// packages/app_navigation/lib/src/widgets/rail_screen.dart

import 'package:app_navigation/app_navigation.dart'
    show NavButtonProperties, NavSlot, NavigationCubit, NavigationState;
import 'package:app_navigation/src/utils/button_list_manager.dart'
    show ButtonListManager;
import 'package:app_navigation/src/widgets/carousel_stack.dart'
    show CarouselStack;
import 'package:app_navigation/src/widgets/rail_column.dart' show RailColumn;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// {@template rail_screen}
/// A screen whose left edge is a [RailColumn] and whose body is the
/// current destination's view.
///
/// Owns the single [Scaffold]. The body is a [Row]: the rail, then a
/// [CarouselStack] over every destination except [more], in [buttons]
/// order; each `viewBuilder` runs exactly once, so destinations keep
/// their state when the user switches between them.
///
/// Switching slides the body sideways: from the right when the new
/// destination's button is below the current one, from the left when it
/// is above. Destinations behind [more] count as being below every button
/// on the rail.
///
/// The rail's height comes from a [LayoutBuilder]; [size] is the shared
/// footprint of ONE button, not the height of the left edge. On every
/// layout the buttons are run through [ButtonListManager.organize] and
/// split at [more]: what precedes it (and [more] itself) is the rail,
/// what follows is handed to the column as its overflow.
///
/// Selection is read from the nearest [NavigationCubit]. The cubit
/// stores an enum member *name*; it is resolved against [buttons] here,
/// and a name with no match — including the cubit's empty initial name
/// — resolves to [initial]. Taps report the tapped member's name back
/// to the cubit. The column receives the resolved destination and
/// decides for itself which button to highlight.
/// {@endtemplate}
class RailScreen<T extends NavButtonProperties> extends StatefulWidget {
  /// {@macro rail_screen}
  ///
  /// [more] must have [NavSlot.more]; [initial] must not. Both are
  /// checked when the state is created and throw [ArgumentError].
  const new({
    required this.buttons,
    required this.more,
    required this.initial,
    required this.size,
    super.key,
  });

  /// Every destination, in display order (e.g. `RailItems.order`).
  /// May or may not contain [more].
  final List<T> buttons;

  /// The `more` affordance (e.g. `RailItems.more`).
  final T more;

  /// Destination shown when the cubit's name matches nothing in
  /// [buttons] (e.g. `RailItems.initial`).
  final T initial;

  /// Footprint shared by every button (e.g. `RailButtonSize.defaultSize`).
  final Size size;

  @override
  State<RailScreen<T>> createState() => _RailScreenState<T>();
}

class _RailScreenState<T extends NavButtonProperties>
    extends State<RailScreen<T>> {
  late final List<T> _destinations = widget.buttons
      .where((item) => item.slot != NavSlot.more)
      .toList(growable: false);

  late final List<Widget> _views = [
    for (final item in _destinations) item.viewBuilder(),
  ];

  late final ButtonListManager<T> _manager = ButtonListManager<T>(
    more: widget.more,
    buttonExtent: widget.size.height,
  );

  @override
  void initState() {
    super.initState();
    if (widget.more.slot != NavSlot.more) {
      throw ArgumentError.value(
        widget.more,
        'more',
        'must have NavSlot.more, has ${widget.more.slot}',
      );
    }
    if (widget.initial.slot == NavSlot.more) {
      throw ArgumentError.value(
        widget.initial,
        'initial',
        'must not have NavSlot.more',
      );
    }
  }

  T _resolve(NavigationState state) => _destinations.firstWhere(
    (item) => item.name == state.destinationName,
    orElse: () => widget.initial,
  );

  void _select(BuildContext context, T item) {
    if (item.slot == NavSlot.more) return;
    context.read<NavigationCubit>().select(item.name);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, state) {
        final selected = _resolve(state);

        return LayoutBuilder(
          builder: (context, constraints) {
            final organized = _manager.organize(
              widget.buttons,
              constraints.maxHeight,
            );
            final cut = organized.indexOf(widget.more);
            final rail = cut < 0 ? organized : organized.sublist(0, cut + 1);
            final overflow = cut < 0
                ? const <Never>[]
                : organized.sublist(cut + 1);

            final positions = [
              for (final item in _destinations) organized.indexOf(item),
            ];

            return Scaffold(
              body: Row(
                children: [
                  Material(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    child: RailColumn<T>(
                      buttons: rail,
                      overflow: overflow,
                      size: widget.size,
                      onTap: (item) => _select(context, item),
                      selected: selected,
                    ),
                  ),
                  Expanded(
                    child: CarouselStack(
                      index: _destinations.indexOf(selected),
                      positions: positions,
                      children: _views,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
