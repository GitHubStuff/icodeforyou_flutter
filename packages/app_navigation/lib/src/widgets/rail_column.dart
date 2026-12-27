// packages/app_navigation/lib/src/widgets/rail_column.dart

import 'package:app_navigation/app_navigation.dart'
    show MoreNavButton, NavButton, NavButtonProperties, NavSlot;
import 'package:material_ui/material_ui.dart';

/// {@template rail_column}
/// A vertical column of buttons for the left edge of the screen.
///
/// Renders [buttons] in list order, evenly spaced down the available
/// height, each with the shared [size]. The column is wrapped in a
/// left/top/bottom [SafeArea] so device chrome (notch, status bar,
/// rounded corners) never covers it.
///
/// Every button is a [NavButton] except the one whose slot is
/// [NavSlot.more], which becomes a [MoreNavButton] anchored to a popover
/// listing [overflow]. The button equal to [selected] is drawn
/// selected; the `more` button draws itself selected when [selected]
/// lives in [overflow].
///
/// Every chosen destination — tapped on the column or picked from the
/// popover — is reported unchanged through [onTap]. The `more` button
/// itself is never reported; it opens the popover and nothing else.
///
/// Background and elevation belong to the parent.
/// {@endtemplate}
class RailColumn<T extends NavButtonProperties> extends StatelessWidget {
  /// {@macro rail_column}
  const RailColumn({
    required this.buttons,
    required this.overflow,
    required this.size,
    required this.onTap,
    this.selected,
    super.key,
  });

  /// Buttons to draw, in display order. At most one has [NavSlot.more].
  final List<T> buttons;

  /// Destinations listed in the `more` popover, in display order. Empty
  /// when [buttons] has no `more`.
  final List<T> overflow;

  /// Footprint shared by every button in the column.
  final Size size;

  /// Invoked with the chosen destination. `null` disables every button.
  final ValueChanged<T>? onTap;

  /// The current destination, or `null` for none.
  final T? selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      right: false,
      child: SizedBox(
        width: size.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final item in buttons)
              if (item.slot == NavSlot.more)
                MoreNavButton<T>(
                  key: ValueKey<T>(item),
                  item: item,
                  size: size,
                  overflow: overflow,
                  selected: selected,
                  onSelect: onTap,
                )
              else
                NavButton<T>(
                  key: ValueKey<T>(item),
                  item: item,
                  size: size,
                  selected: item == selected,
                  onTap: onTap,
                ),
          ],
        ),
      ),
    );
  }
}
