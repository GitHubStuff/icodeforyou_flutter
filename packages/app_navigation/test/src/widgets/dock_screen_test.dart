// packages/app_navigation/test/src/widgets/dock_screen_test.dart

import 'package:app_navigation/app_navigation.dart'
    show DockScreen, NavButton, NavButtonProperties, NavSlot, NavigationCubit;
import 'package:app_navigation/src/widgets/carousel_stack.dart'
    show CarouselStack;
import 'package:app_navigation/src/widgets/dock_row.dart' show DockRow;
import 'package:app_navigation/src/widgets/more_nav_button.dart'
    show MoreNavButton;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';

/// Names of the destinations whose `viewBuilder` has run, in call order.
final List<String> _built = <String>[];

Widget _view(String name) {
  _built.add(name);
  return Text('view:$name');
}

Widget _homeView() => _view('home');

Widget _searchView() => _view('search');

Widget _settingsView() => _view('settings');

Widget _moreView() => _view('more');

Widget _libraryView() => _view('library');

Widget _profileView() => _view('profile');

enum _Items implements NavButtonProperties {
  home(NavSlot.pinned, Icons.home, 'Home', _homeView),
  search(NavSlot.pinned, Icons.search, 'Search', _searchView),
  settings(NavSlot.pinned, Icons.settings, 'Settings', _settingsView),
  more(NavSlot.more, Icons.more_horiz, 'More', _moreView),
  library(NavSlot.overflow, Icons.video_library, 'Library', _libraryView),
  profile(NavSlot.overflow, Icons.person, 'Profile', _profileView);

  new(this.slot, this.iconData, this.caption, this.viewBuilder);

  @override
  final NavSlot slot;

  @override
  final IconData iconData;

  @override
  final String caption;

  @override
  final Widget Function() viewBuilder;

  @override
  HapticIntensity get haptic => HapticIntensity.primary;
}

/// One button; the default 800 px test surface holds ten of them.
const Size _size = Size(80, 64);

/// Width that holds exactly two buttons.
const double _narrowWidth = 160;

const List<_Items> _pinnedOnly = [
  _Items.home,
  _Items.search,
  _Items.settings,
];

/// Every destination except `more`, in list order — the CarouselStack's
/// children order.
const List<_Items> _destinations = [
  _Items.home,
  _Items.search,
  _Items.settings,
  _Items.library,
  _Items.profile,
];

NavigationCubit _cubit([String initialDestinationName = '']) {
  final cubit = NavigationCubit(
    initialDestinationName: initialDestinationName,
  );
  addTearDown(cubit.close);
  return cubit;
}

Widget _harness({
  required NavigationCubit cubit,
  List<_Items> buttons = _Items.values,
  _Items more = _Items.more,
  _Items initial = _Items.home,
}) {
  return BlocProvider<NavigationCubit>.value(
    value: cubit,
    child: MaterialApp(
      // Deliberately not const: a const invocation records no LCOV hit
      // on the constructor.
      home: DockScreen<_Items>(
        buttons: buttons,
        more: more,
        initial: initial,
        size: _size,
      ),
    ),
  );
}

void _setWidth(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 600);
  addTearDown(tester.view.reset);
}

Finder _keyed(_Items item) => find.byKey(ValueKey<_Items>(item));

DockRow<_Items> _row(WidgetTester tester) =>
    tester.widget<DockRow<_Items>>(find.byType(DockRow<_Items>));

CarouselStack _stack(WidgetTester tester) =>
    tester.widget<CarouselStack>(find.byType(CarouselStack));

NavButton<_Items> _moreInnerButton(WidgetTester tester) =>
    tester.widget<NavButton<_Items>>(
      find.descendant(
        of: _keyed(_Items.more),
        matching: find.byType(NavButton<_Items>),
      ),
    );

void main() {
  setUp(_built.clear);

  group('DockScreen', () {
    group('constructor arguments', () {
      testWidgets('throws ArgumentError when more lacks NavSlot.more', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(), more: _Items.home),
        );

        expect(
          tester.takeException(),
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'more')
              .having((error) => error.invalidValue, 'value', _Items.home)
              .having(
                (error) => error.message,
                'message',
                'must have NavSlot.more, has NavSlot.pinned',
              ),
        );
      });

      testWidgets('throws ArgumentError when initial has NavSlot.more', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(), initial: _Items.more),
        );

        expect(
          tester.takeException(),
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'initial')
              .having((error) => error.invalidValue, 'value', _Items.more)
              .having(
                (error) => error.message,
                'message',
                'must not have NavSlot.more',
              ),
        );
      });
    });

    group('structure', () {
      testWidgets('owns a single Scaffold with a CarouselStack body', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));

        expect(find.byType(Scaffold), findsOneWidget);
        expect(scaffold.body, isA<CarouselStack>());
      });

      testWidgets('bottom edge is a surfaceContainer Material over a DockRow', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        final bar = scaffold.bottomNavigationBar! as Material;
        final scheme = Theme.of(
          tester.element(find.byType(DockRow<_Items>)),
        ).colorScheme;

        expect(bar.color, scheme.surfaceContainer);
        expect(bar.child, isA<DockRow<_Items>>());
      });

      testWidgets('passes the shared size to the row', (tester) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));

        expect(_row(tester).size, _size);
      });
    });

    group('body', () {
      testWidgets('holds one view per destination except more, in order', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));

        expect(_stack(tester).children, hasLength(_destinations.length));
        expect(_built, [
          for (final item in _destinations) item.name,
        ]);
        for (final item in _destinations) {
          expect(
            find.text('view:${item.name}', skipOffstage: false),
            findsOneWidget,
          );
        }
        expect(find.text('view:more', skipOffstage: false), findsNothing);
      });

      testWidgets('runs each viewBuilder exactly once across rebuilds', (
        tester,
      ) async {
        final cubit = _cubit();
        await tester.pumpWidget(_harness(cubit: cubit));
        final children = _stack(tester).children;

        await tester.tap(_keyed(_Items.search));
        await tester.pump();
        cubit.select(_Items.library.name);
        await tester.pump();
        _setWidth(tester, _narrowWidth);
        await tester.pump();

        expect(_built, [
          for (final item in _destinations) item.name,
        ]);
        expect(_stack(tester).children, same(children));
      });
    });

    group('layout', () {
      testWidgets('splits the organized list at more', (tester) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));

        expect(_row(tester).buttons, [..._pinnedOnly, _Items.more]);
        expect(_row(tester).overflow, [_Items.library, _Items.profile]);
        expect(find.byType(MoreNavButton<_Items>), findsOneWidget);
      });

      testWidgets('docks everything with no overflow when more is absent', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(), buttons: _pinnedOnly),
        );

        expect(_row(tester).buttons, _pinnedOnly);
        expect(_row(tester).overflow, isEmpty);
        expect(find.byType(MoreNavButton<_Items>), findsNothing);
      });

      testWidgets('demotes pinned destinations a narrow dock cannot hold', (
        tester,
      ) async {
        _setWidth(tester, _narrowWidth);
        await tester.pumpWidget(_harness(cubit: _cubit()));

        expect(_row(tester).buttons, [_Items.home, _Items.more]);
        expect(_row(tester).overflow, [
          _Items.search,
          _Items.settings,
          _Items.library,
          _Items.profile,
        ]);
      });

      testWidgets('pulls more in for a narrow dock when it is not listed', (
        tester,
      ) async {
        _setWidth(tester, _narrowWidth);
        await tester.pumpWidget(
          _harness(cubit: _cubit(), buttons: _pinnedOnly),
        );

        expect(_row(tester).buttons, [_Items.home, _Items.more]);
        expect(_row(tester).overflow, [_Items.search, _Items.settings]);
      });

      testWidgets('reorganizes when the available width changes', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));
        expect(_row(tester).buttons, [..._pinnedOnly, _Items.more]);

        _setWidth(tester, _narrowWidth);
        await tester.pump();

        expect(_row(tester).buttons, [_Items.home, _Items.more]);
      });
    });

    group('selection', () {
      testWidgets("resolves the cubit's empty initial name to initial", (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(), initial: _Items.search),
        );

        expect(_row(tester).selected, _Items.search);
        expect(_stack(tester).index, _destinations.indexOf(_Items.search));
      });

      testWidgets('resolves a matching name to its destination', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(_Items.settings.name)),
        );

        expect(_row(tester).selected, _Items.settings);
        expect(_stack(tester).index, _destinations.indexOf(_Items.settings));
      });

      testWidgets('resolves an unknown name to initial', (tester) async {
        await tester.pumpWidget(_harness(cubit: _cubit('bogus')));

        expect(_row(tester).selected, _Items.home);
        expect(_stack(tester).index, _destinations.indexOf(_Items.home));
      });

      testWidgets("resolves more's own name to initial", (tester) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(_Items.more.name)),
        );

        expect(_row(tester).selected, _Items.home);
        expect(_stack(tester).index, _destinations.indexOf(_Items.home));
      });

      testWidgets('follows the cubit when the name changes', (tester) async {
        final cubit = _cubit();
        await tester.pumpWidget(_harness(cubit: cubit));

        cubit.select(_Items.library.name);
        await tester.pump();

        expect(_row(tester).selected, _Items.library);
        expect(_stack(tester).index, _destinations.indexOf(_Items.library));
        expect(_moreInnerButton(tester).selected, isTrue);
      });

      testWidgets('hands a demoted pinned selection to the row unchanged', (
        tester,
      ) async {
        _setWidth(tester, _narrowWidth);
        await tester.pumpWidget(
          _harness(cubit: _cubit(_Items.settings.name)),
        );

        expect(_row(tester).selected, _Items.settings);
        expect(_stack(tester).index, _destinations.indexOf(_Items.settings));
        expect(_moreInnerButton(tester).selected, isTrue);
      });
    });

    group('carousel', () {
      const half = Duration(milliseconds: 150);

      double left(WidgetTester tester, _Items item) =>
          tester.getTopLeft(find.text('view:${item.name}')).dx;

      testWidgets('a button further along brings its view from the right', (
        tester,
      ) async {
        await tester.pumpWidget(_harness(cubit: _cubit()));
        final rest = left(tester, _Items.home);

        await tester.tap(_keyed(_Items.settings));
        await tester.pump();
        await tester.pump(half);

        expect(left(tester, _Items.settings), greaterThan(rest));
        expect(left(tester, _Items.home), lessThan(rest));

        await tester.pumpAndSettle();
        expect(left(tester, _Items.settings), rest);
        expect(find.text('view:home'), findsNothing);
      });

      testWidgets('a button further back brings its view from the left', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(cubit: _cubit(_Items.settings.name)),
        );
        final rest = left(tester, _Items.settings);

        await tester.tap(_keyed(_Items.search));
        await tester.pump();
        await tester.pump(half);

        expect(left(tester, _Items.search), lessThan(rest));
        expect(left(tester, _Items.settings), greaterThan(rest));
      });

      testWidgets('a view behind more comes from the right, wherever listed', (
        tester,
      ) async {
        final cubit = _cubit(_Items.home.name);
        await tester.pumpWidget(
          _harness(
            cubit: cubit,
            buttons: const [_Items.library, _Items.home, _Items.more],
          ),
        );
        final rest = left(tester, _Items.home);

        cubit.select(_Items.library.name);
        await tester.pump();
        await tester.pump(half);

        expect(left(tester, _Items.library), greaterThan(rest));
      });
    });

    group('taps', () {
      testWidgets("reports a tapped dock button's name to the cubit", (
        tester,
      ) async {
        final cubit = _cubit();
        await tester.pumpWidget(_harness(cubit: cubit));

        await tester.tap(_keyed(_Items.settings));
        await tester.pump();

        expect(cubit.state.destinationName, _Items.settings.name);
        expect(_row(tester).selected, _Items.settings);
        expect(_stack(tester).index, _destinations.indexOf(_Items.settings));
      });

      testWidgets("reports a popover pick's name to the cubit", (
        tester,
      ) async {
        final cubit = _cubit();
        await tester.pumpWidget(_harness(cubit: cubit));

        await tester.tap(_keyed(_Items.more));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(cubit.state.destinationName, _Items.profile.name);
        expect(_row(tester).selected, _Items.profile);
        expect(_stack(tester).index, _destinations.indexOf(_Items.profile));
      });

      testWidgets('tapping more leaves the cubit untouched', (tester) async {
        final cubit = _cubit(_Items.search.name);
        await tester.pumpWidget(_harness(cubit: cubit));

        await tester.tap(_keyed(_Items.more));
        await tester.pumpAndSettle();

        expect(cubit.state.destinationName, _Items.search.name);
        expect(_stack(tester).index, _destinations.indexOf(_Items.search));
      });

      testWidgets('ignores more if the row ever reports it', (tester) async {
        final cubit = _cubit(_Items.search.name);
        await tester.pumpWidget(_harness(cubit: cubit));

        _row(tester).onTap!(_Items.more);
        await tester.pump();

        expect(cubit.state.destinationName, _Items.search.name);
        expect(_row(tester).selected, _Items.search);
      });

      testWidgets('leaves railVisible alone when selecting', (tester) async {
        final cubit = _cubit();
        await tester.pumpWidget(_harness(cubit: cubit));

        await tester.tap(_keyed(_Items.search));
        await tester.pump();

        expect(cubit.state.railVisible, isTrue);
      });
    });
  });
}
