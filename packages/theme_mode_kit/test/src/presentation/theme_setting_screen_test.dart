// packages/theme_mode_kit/test/src/presentation/theme_setting_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:theme_mode_kit/src/domain/theme_mode_storage_abstract.dart'
    show ThemeModeStorageAbstract;
import 'package:theme_mode_kit/src/presentation/theme_mode_card.dart'
    show ThemeModeCard;
import 'package:theme_mode_kit/theme_mode_kit.dart'
    show ThemeModeCubit, ThemeSettingScreen;

/// A storage double that serves [stored] and records every write in order.
class _FakeThemeModeStorage implements ThemeModeStorageAbstract {
  _FakeThemeModeStorage(this.stored);

  /// The mode [read] resolves with.
  final ThemeMode stored;

  /// Every mode passed to [write], oldest first.
  final List<ThemeMode> writes = <ThemeMode>[];

  @override
  Future<ThemeMode> read() async => stored;

  @override
  Future<void> write(ThemeMode newMode) async => writes.add(newMode);
}

/// Pumps the screen under test and locates the parts of it.
extension _ScreenTester on WidgetTester {
  /// Pumps a [ThemeSettingScreen] below a provider of [cubit], placed above
  /// the app as the screen's contract requires, then restores the stored
  /// mode the way the composition root does: by calling
  /// [ThemeModeCubit.load].
  Future<void> pumpScreen(ThemeModeCubit cubit) async {
    await pumpWidget(
      BlocProvider<ThemeModeCubit>.value(
        value: cubit,
        child: const MaterialApp(home: ThemeSettingScreen()),
      ),
    );
    await cubit.load();
    await pump();
  }

  /// The card the screen hosts.
  ThemeModeCard get card => widget<ThemeModeCard>(find.byType(ThemeModeCard));

  /// The row labelled [label].
  Finder tile(String label) => find.widgetWithText(ListTile, label);

  /// The check mark inside the row labelled [label].
  Finder checkIn(String label) => find.descendant(
    of: tile(label),
    matching: find.byIcon(Icons.check),
  );
}

void main() {
  late _FakeThemeModeStorage storage;
  late ThemeModeCubit cubit;

  /// Builds the cubit over a storage that holds [stored].
  void createCubit({ThemeMode stored = ThemeMode.dark}) {
    storage = _FakeThemeModeStorage(stored);
    cubit = ThemeModeCubit(storage: storage);
    addTearDown(cubit.close);
  }

  group('ThemeSettingScreen', () {
    group('construction', () {
      test('can be created without a key', () {
        // Built without `const` so the constructor runs and is covered.
        // ignore: prefer_const_constructors
        final screen = ThemeSettingScreen();

        expect(screen.key, isNull);
      });

      test('keeps the key it is given', () {
        const key = ValueKey<String>('settings');

        expect(const ThemeSettingScreen(key: key).key, key);
      });
    });

    group('app bar', () {
      testWidgets('shows the centered App Settings title', (tester) async {
        createCubit();
        await tester.pumpScreen(cubit);

        final appBar = tester.widget<AppBar>(find.byType(AppBar));

        expect(find.widgetWithText(AppBar, 'App Settings'), findsOneWidget);
        expect(appBar.centerTitle, isTrue);
      });

      testWidgets('is tinted with the tertiary container colors', (
        tester,
      ) async {
        createCubit();
        await tester.pumpScreen(cubit);

        final appBarFinder = find.byType(AppBar);
        final appBar = tester.widget<AppBar>(appBarFinder);
        final colorScheme = Theme.of(tester.element(appBarFinder)).colorScheme;

        expect(appBar.backgroundColor, colorScheme.tertiaryContainer);
        expect(appBar.foregroundColor, colorScheme.onTertiaryContainer);
      });
    });

    group('body', () {
      testWidgets('hosts the card in a padded scroll view', (tester) async {
        createCubit();
        await tester.pumpScreen(cubit);

        final scrollView = tester.widget<SingleChildScrollView>(
          find.ancestor(
            of: find.byType(ThemeModeCard),
            matching: find.byType(SingleChildScrollView),
          ),
        );

        expect(scrollView.padding, const EdgeInsets.all(16));
        expect(find.byType(ThemeModeCard), findsOneWidget);
      });

      testWidgets('wires the card to the cubit', (tester) async {
        createCubit();
        await tester.pumpScreen(cubit);

        expect(tester.card.onChanged, cubit.setTheme);
      });
    });

    group('reading the mode', () {
      for (final mode in ThemeMode.values) {
        testWidgets('shows the $mode restored from storage', (tester) async {
          createCubit(stored: mode);
          await tester.pumpScreen(cubit);

          expect(tester.card.value, mode);
        });
      }

      testWidgets('follows a mode the cubit emits from elsewhere', (
        tester,
      ) async {
        createCubit();
        await tester.pumpScreen(cubit);
        expect(tester.checkIn('Dark'), findsOneWidget);

        // No awaited gesture precedes this emission, so the cubit's stream
        // event is still queued when the first frame is drawn. Settling
        // delivers it and then draws the frame that rebuilds the card.
        cubit.setTheme(ThemeMode.system);
        await tester.pumpAndSettle();

        expect(tester.card.value, ThemeMode.system);
        expect(tester.checkIn('Dark'), findsNothing);
        expect(tester.checkIn('System'), findsOneWidget);
      });
    });

    group('selecting a mode', () {
      testWidgets('emits it, persists it and moves the check mark', (
        tester,
      ) async {
        createCubit();
        await tester.pumpScreen(cubit);

        await tester.tap(tester.tile('Light'));
        await tester.pump();

        expect(cubit.state, ThemeMode.light);
        expect(storage.writes, [ThemeMode.light]);
        expect(tester.card.value, ThemeMode.light);
        expect(tester.checkIn('Light'), findsOneWidget);
        expect(tester.checkIn('Dark'), findsNothing);
      });

      testWidgets('does nothing for the mode already selected', (
        tester,
      ) async {
        createCubit();
        await tester.pumpScreen(cubit);

        await tester.tap(tester.tile('Dark'));
        await tester.pump();

        expect(cubit.state, ThemeMode.dark);
        expect(storage.writes, isEmpty);
        expect(tester.checkIn('Dark'), findsOneWidget);
      });

      testWidgets('tracks successive selections', (tester) async {
        createCubit();
        await tester.pumpScreen(cubit);

        await tester.tap(tester.tile('System'));
        await tester.pump();
        await tester.tap(tester.tile('Light'));
        await tester.pump();

        expect(cubit.state, ThemeMode.light);
        expect(storage.writes, [ThemeMode.system, ThemeMode.light]);
        expect(find.byIcon(Icons.check), findsOneWidget);
        expect(tester.checkIn('Light'), findsOneWidget);
      });
    });
  });
}
