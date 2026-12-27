// packages/app_navigation/test/src/widgets/rail_column_test.dart

import 'package:app_navigation/app_navigation.dart'
    show NavButtonProperties, NavSlot;
import 'package:app_navigation/src/widgets/more_nav_button.dart'
    show MoreNavButton;
import 'package:app_navigation/src/widgets/nav_button.dart' show NavButton;
import 'package:app_navigation/src/widgets/rail_column.dart' show RailColumn;
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

Widget _placeholder() => const SizedBox.shrink();

enum _Items implements NavButtonProperties {
  home(NavSlot.pinned, Icons.home, 'Home'),
  search(NavSlot.pinned, Icons.search, 'Search'),
  settings(NavSlot.pinned, Icons.settings, 'Settings'),
  more(NavSlot.more, Icons.more_horiz, 'More'),
  library(NavSlot.overflow, Icons.video_library, 'Library'),
  profile(NavSlot.overflow, Icons.person, 'Profile');

  const _Items(this.slot, this.iconData, this.caption);

  @override
  final NavSlot slot;

  @override
  final IconData iconData;

  @override
  final String caption;

  @override
  HapticIntensity get haptic => HapticIntensity.primary;

  @override
  Widget Function() get viewBuilder => _placeholder;
}

const Size _size = Size(80, 64);

const List<_Items> _rail = [
  _Items.home,
  _Items.search,
  _Items.settings,
  _Items.more,
];

const List<_Items> _railWithoutMore = [
  _Items.home,
  _Items.search,
  _Items.settings,
];

const List<_Items> _overflow = [_Items.library, _Items.profile];

Widget _harness({
  required List<_Items> buttons,
  required ValueChanged<_Items>? onTap,
  List<_Items> overflow = _overflow,
  _Items? selected,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.centerLeft,
        // Deliberately not const: a const invocation records no LCOV
        // hit on the constructor.
        child: RailColumn<_Items>(
          buttons: buttons,
          overflow: overflow,
          size: _size,
          onTap: onTap,
          selected: selected,
        ),
      ),
    ),
  );
}

Finder _column() => find.byType(RailColumn<_Items>);

Finder _keyed(_Items item) => find.byKey(ValueKey<_Items>(item));

NavButton<_Items> _buttonFor(WidgetTester tester, _Items item) =>
    tester.widget<NavButton<_Items>>(_keyed(item));

MoreNavButton<_Items> _moreButton(WidgetTester tester) =>
    tester.widget<MoreNavButton<_Items>>(_keyed(_Items.more));

NavButton<_Items> _moreInnerButton(WidgetTester tester) =>
    tester.widget<NavButton<_Items>>(
      find.descendant(
        of: _keyed(_Items.more),
        matching: find.byType(NavButton<_Items>),
      ),
    );

void main() {
  group('RailColumn', () {
    group('rendering', () {
      testWidgets('renders a NavButton per item in list order', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        final rendered = tester
            .widgetList<NavButton<_Items>>(find.byType(NavButton<_Items>))
            .map((button) => button.item)
            .toList();

        expect(rendered, _rail);
        expect(find.byType(MoreNavButton<_Items>), findsOneWidget);
      });

      testWidgets('renders the more slot as a MoreNavButton', (tester) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        final more = _moreButton(tester);

        expect(more.item, _Items.more);
        expect(more.overflow, _overflow);
        expect(more.size, _size);
      });

      testWidgets('renders no MoreNavButton when buttons has no more', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(
            buttons: _railWithoutMore,
            overflow: const [],
            onTap: (_) {},
          ),
        );

        expect(find.byType(MoreNavButton<_Items>), findsNothing);
        expect(find.byType(NavButton<_Items>), findsNWidgets(3));
      });

      testWidgets('keys every button by its item', (tester) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        for (final item in _rail) {
          expect(_keyed(item), findsOneWidget);
        }
      });

      testWidgets('passes the shared size to every NavButton', (tester) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        for (final item in _railWithoutMore) {
          expect(_buttonFor(tester, item).size, _size);
        }
        expect(_moreInnerButton(tester).size, _size);
      });

      testWidgets('column width equals size.width', (tester) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        expect(tester.getSize(_column()).width, _size.width);
      });

      testWidgets('spaces buttons evenly down the full height', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        final columnFinder = find
            .descendant(of: _column(), matching: find.byType(Column))
            .first;
        final column = tester.widget<Column>(columnFinder);
        final columnHeight = tester.getSize(columnFinder).height;
        final top = tester.getTopLeft(_keyed(_Items.home));
        final bottom = tester.getBottomLeft(_keyed(_Items.more));

        expect(column.mainAxisAlignment, MainAxisAlignment.spaceEvenly);
        expect(columnHeight, tester.getSize(_column()).height);
        expect(top.dy, greaterThan(0));
        expect(bottom.dy, lessThan(columnHeight));
      });

      testWidgets('stacks the buttons top to bottom in list order', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        final tops = [
          for (final item in _rail) tester.getTopLeft(_keyed(item)).dy,
        ];

        expect(tops, [...tops]..sort());
        expect(tops.toSet(), hasLength(_rail.length));
      });

      testWidgets('wraps the column in a left/top/bottom SafeArea', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        final safeArea = tester.widget<SafeArea>(
          find.descendant(of: _column(), matching: find.byType(SafeArea)).first,
        );

        expect(safeArea.left, isTrue);
        expect(safeArea.top, isTrue);
        expect(safeArea.bottom, isTrue);
        expect(safeArea.right, isFalse);
      });

      testWidgets('renders an empty column for an empty list', (tester) async {
        await tester.pumpWidget(
          _harness(buttons: const [], overflow: const [], onTap: (_) {}),
        );

        expect(find.byType(NavButton<_Items>), findsNothing);
        expect(find.byType(MoreNavButton<_Items>), findsNothing);
        expect(tester.getSize(_column()).width, _size.width);
      });
    });

    group('selected', () {
      testWidgets('marks only the selected rail item', (tester) async {
        await tester.pumpWidget(
          _harness(buttons: _rail, onTap: (_) {}, selected: _Items.search),
        );

        for (final item in _railWithoutMore) {
          expect(
            _buttonFor(tester, item).selected,
            item == _Items.search,
            reason: '$item',
          );
        }
        expect(_moreInnerButton(tester).selected, isFalse);
      });

      testWidgets('marks more when the selected item is in overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(buttons: _rail, onTap: (_) {}, selected: _Items.library),
        );

        expect(_moreButton(tester).selected, _Items.library);
        expect(_moreInnerButton(tester).selected, isTrue);
        for (final item in _railWithoutMore) {
          expect(_buttonFor(tester, item).selected, isFalse, reason: '$item');
        }
      });

      testWidgets('null selects nothing', (tester) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: (_) {}));

        for (final item in _railWithoutMore) {
          expect(_buttonFor(tester, item).selected, isFalse);
        }
        expect(_moreInnerButton(tester).selected, isFalse);
      });
    });

    group('onTap', () {
      testWidgets('delivers the tapped rail item', (tester) async {
        final taps = <_Items>[];
        await tester.pumpWidget(_harness(buttons: _rail, onTap: taps.add));

        await tester.tap(_keyed(_Items.settings));
        await tester.pump();

        expect(taps, [_Items.settings]);
      });

      testWidgets('tapping more opens the popover and delivers nothing', (
        tester,
      ) async {
        final taps = <_Items>[];
        await tester.pumpWidget(_harness(buttons: _rail, onTap: taps.add));

        await tester.tap(_keyed(_Items.more));
        await tester.pumpAndSettle();

        expect(taps, isEmpty);
        expect(find.text('Library'), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
      });

      testWidgets('delivers the item picked from the popover', (tester) async {
        final taps = <_Items>[];
        await tester.pumpWidget(_harness(buttons: _rail, onTap: taps.add));

        await tester.tap(_keyed(_Items.more));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(taps, [_Items.profile]);
        expect(find.text('Profile'), findsNothing);
      });

      testWidgets('null disables every button', (tester) async {
        await tester.pumpWidget(_harness(buttons: _rail, onTap: null));

        for (final item in _railWithoutMore) {
          expect(_buttonFor(tester, item).onTap, isNull);
        }
        expect(_moreButton(tester).onSelect, isNull);
        expect(_moreInnerButton(tester).onTap, isNull);
      });
    });
  });
}
