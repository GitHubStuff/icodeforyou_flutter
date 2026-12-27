// packages/app_navigation/test/src/widgets/more_nav_button_test.dart

import 'package:app_navigation/app_navigation.dart'
    show NavButtonProperties, NavSlot;
import 'package:app_navigation/src/widgets/more_nav_button.dart'
    show MoreNavButton;
import 'package:app_navigation/src/widgets/nav_button.dart' show NavButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

Widget _placeholder() => const SizedBox.shrink();

enum _Items implements NavButtonProperties {
  home(NavSlot.pinned, Icons.home, 'Home'),
  more(NavSlot.more, Icons.more_horiz, 'More'),
  library(NavSlot.overflow, Icons.video_library, 'Library'),
  profile(NavSlot.overflow, Icons.person, 'Profile'),
  iconOnly(NavSlot.overflow, Icons.star, null),
  captionOnly(NavSlot.overflow, null, 'Caption only');

  const _Items(this.slot, this.iconData, this.caption);

  @override
  final NavSlot slot;

  @override
  final IconData? iconData;

  @override
  final String? caption;

  @override
  HapticIntensity get haptic => HapticIntensity.primary;

  @override
  Widget Function() get viewBuilder => _placeholder;
}

const Size _size = Size(80, 64);

const List<_Items> _overflow = [_Items.library, _Items.profile];

Widget _harness({
  required ValueChanged<_Items>? onSelect,
  List<_Items> overflow = _overflow,
  _Items? selected,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: MoreNavButton<_Items>(
          item: _Items.more,
          size: _size,
          overflow: overflow,
          onSelect: onSelect,
          selected: selected,
        ),
      ),
    ),
  );
}

Finder _anchor() => find.byType(NavButton<_Items>);

NavButton<_Items> _anchorButton(WidgetTester tester) =>
    tester.widget<NavButton<_Items>>(_anchor());

Finder _row(_Items item) => find.descendant(
  of: find.byKey(ValueKey<_Items>(item)),
  matching: find.byType(MenuItemButton),
);

MenuItemButton _rowButton(WidgetTester tester, _Items item) =>
    tester.widget<MenuItemButton>(_row(item));

ColorScheme _scheme(WidgetTester tester) =>
    Theme.of(tester.element(_anchor())).colorScheme;

Future<void> _open(WidgetTester tester) async {
  await tester.tap(_anchor());
  await tester.pumpAndSettle();
}

void main() {
  group('MoreNavButton', () {
    group('button', () {
      testWidgets('renders a NavButton for item with the shared size', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(onSelect: (_) {}));

        final button = _anchorButton(tester);

        expect(button.item, _Items.more);
        expect(button.size, _size);
        expect(button.onTap, isNotNull);
      });

      testWidgets('shows no popover until tapped', (tester) async {
        await tester.pumpWidget(_harness(onSelect: (_) {}));

        expect(find.byType(MenuItemButton), findsNothing);
      });

      testWidgets('is disabled when onSelect is null', (tester) async {
        await tester.pumpWidget(_harness(onSelect: null));

        expect(_anchorButton(tester).onTap, isNull);

        await tester.tap(_anchor());
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemButton), findsNothing);
      });

      testWidgets('is disabled when overflow is empty', (tester) async {
        await tester.pumpWidget(
          _harness(onSelect: (_) {}, overflow: const []),
        );

        expect(_anchorButton(tester).onTap, isNull);
      });
    });

    group('selected', () {
      testWidgets('draws selected when selected is in overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(onSelect: (_) {}, selected: _Items.profile),
        );

        expect(_anchorButton(tester).selected, isTrue);
      });

      testWidgets('draws unselected when selected is not in overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(onSelect: (_) {}, selected: _Items.home),
        );

        expect(_anchorButton(tester).selected, isFalse);
      });

      testWidgets('draws unselected when selected is null', (tester) async {
        await tester.pumpWidget(_harness(onSelect: (_) {}));

        expect(_anchorButton(tester).selected, isFalse);
      });
    });

    group('popover', () {
      testWidgets(
        'tapping opens it, lists overflow in order, reports nothing',
        (
          tester,
        ) async {
          final picks = <_Items>[];
          await tester.pumpWidget(_harness(onSelect: picks.add));

          await _open(tester);

          final captions = tester
              .widgetList<Text>(
                find.descendant(
                  of: find.byType(MenuItemButton),
                  matching: find.byType(Text),
                ),
              )
              .map((text) => text.data)
              .toList();

          expect(captions, ['Library', 'Profile']);
          expect(picks, isEmpty);
        },
      );

      testWidgets('rises above the button', (tester) async {
        await tester.pumpWidget(_harness(onSelect: (_) {}));

        await _open(tester);

        expect(
          tester.getBottomLeft(_row(_Items.profile)).dy,
          lessThanOrEqualTo(tester.getTopLeft(_anchor()).dy),
        );
      });

      testWidgets('tapping the button again closes it and reports nothing', (
        tester,
      ) async {
        final picks = <_Items>[];
        await tester.pumpWidget(_harness(onSelect: picks.add));

        await _open(tester);
        expect(find.byType(MenuItemButton), findsNWidgets(2));

        await tester.tap(_anchor());
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemButton), findsNothing);
        expect(picks, isEmpty);
      });

      testWidgets('reopens after being closed by the button', (tester) async {
        await tester.pumpWidget(_harness(onSelect: (_) {}));

        await _open(tester);
        await tester.tap(_anchor());
        await tester.pumpAndSettle();
        await _open(tester);

        expect(find.byType(MenuItemButton), findsNWidgets(2));
      });

      testWidgets('picking a row reports it and closes the popover', (
        tester,
      ) async {
        final picks = <_Items>[];
        await tester.pumpWidget(_harness(onSelect: picks.add));

        await _open(tester);
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(picks, [_Items.profile]);
        expect(find.byType(MenuItemButton), findsNothing);
      });

      testWidgets('never reports item itself', (tester) async {
        final picks = <_Items>[];
        await tester.pumpWidget(_harness(onSelect: picks.add));

        await _open(tester);
        await tester.tap(find.text('Library'));
        await tester.pumpAndSettle();

        expect(picks, isNot(contains(_Items.more)));
      });

      testWidgets('tapping outside closes it and reports nothing', (
        tester,
      ) async {
        final picks = <_Items>[];
        await tester.pumpWidget(_harness(onSelect: picks.add));

        await _open(tester);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemButton), findsNothing);
        expect(picks, isEmpty);
      });
    });

    group('rows', () {
      testWidgets('are at least popoverWidthFactor buttons wide', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(onSelect: (_) {}));

        await _open(tester);

        const minimum = Size(80 * MoreNavButton.popoverWidthFactor, 64);
        final rowSize = tester.getSize(_row(_Items.library));

        expect(
          _rowButton(tester, _Items.library).style!.minimumSize!.resolve({}),
          minimum,
        );
        expect(rowSize.width, greaterThanOrEqualTo(minimum.width));
        expect(rowSize.height, greaterThanOrEqualTo(minimum.height));
      });

      testWidgets('fill the selected row with primary and bold its caption', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(onSelect: (_) {}, selected: _Items.library),
        );

        await _open(tester);

        final scheme = _scheme(tester);
        final style = _rowButton(tester, _Items.library).style!;
        final caption = tester.widget<Text>(find.text('Library'));
        final icon = tester.widget<Icon>(find.byIcon(Icons.video_library));

        expect(style.backgroundColor!.resolve({}), scheme.primary);
        expect(style.foregroundColor!.resolve({}), scheme.onPrimary);
        expect(caption.style!.color, scheme.onPrimary);
        expect(caption.style!.fontWeight, FontWeight.w600);
        expect(icon.color, scheme.onPrimary);
      });

      testWidgets('leave unselected rows transparent and not bold', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(onSelect: (_) {}, selected: _Items.library),
        );

        await _open(tester);

        final scheme = _scheme(tester);
        final style = _rowButton(tester, _Items.profile).style!;
        final caption = tester.widget<Text>(find.text('Profile'));
        final icon = tester.widget<Icon>(find.byIcon(Icons.person));

        expect(style.backgroundColor!.resolve({}), Colors.transparent);
        expect(style.foregroundColor!.resolve({}), scheme.onSurfaceVariant);
        expect(caption.style!.color, scheme.onSurfaceVariant);
        expect(caption.style!.fontWeight, isNot(FontWeight.w600));
        expect(icon.color, scheme.onSurfaceVariant);
      });

      testWidgets('omit the icon when the destination has none', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(onSelect: (_) {}, overflow: const [_Items.captionOnly]),
        );

        await _open(tester);

        expect(_rowButton(tester, _Items.captionOnly).leadingIcon, isNull);
        expect(find.text('Caption only'), findsOneWidget);
      });

      testWidgets('omit the caption when the destination has none', (
        tester,
      ) async {
        final picks = <_Items>[];
        await tester.pumpWidget(
          _harness(onSelect: picks.add, overflow: const [_Items.iconOnly]),
        );

        await _open(tester);

        expect(_rowButton(tester, _Items.iconOnly).child, isA<SizedBox>());
        expect(find.byIcon(Icons.star), findsOneWidget);

        await tester.tap(find.byIcon(Icons.star));
        await tester.pumpAndSettle();

        expect(picks, [_Items.iconOnly]);
      });
    });
  });
}
