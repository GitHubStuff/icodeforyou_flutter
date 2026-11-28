// packages/theme_mode_kit/test/src/presentation/theme_mode_card_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:theme_mode_kit/src/presentation/theme_mode_card.dart'
    show ThemeModeCard;

/// One row of the card: the mode it selects and how it is presented.
typedef _Option = ({ThemeMode mode, String label, IconData icon});

const List<_Option> _options = [
  (mode: ThemeMode.light, label: 'Light', icon: Icons.light_mode),
  (mode: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode),
  (mode: ThemeMode.system, label: 'System', icon: Icons.brightness_auto),
];

/// Pumps the card under test and locates its rows.
extension _CardTester on WidgetTester {
  /// Pumps a [ThemeModeCard] showing [value]; selections land in [changes].
  Future<void> pumpCard({
    required ThemeMode value,
    List<ThemeMode>? changes,
  }) {
    return pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ThemeModeCard(
            value: value,
            onChanged: (mode) => changes?.add(mode),
          ),
        ),
      ),
    );
  }

  /// The row labelled [label].
  Finder tile(String label) => find.widgetWithText(ListTile, label);

  /// The check mark inside the row labelled [label].
  Finder checkIn(String label) => find.descendant(
    of: tile(label),
    matching: find.byIcon(Icons.check),
  );
}

void main() {
  group('ThemeModeCard', () {
    group('construction', () {
      test('keeps the value and callback it is given', () {
        void onChanged(ThemeMode mode) {}

        final card = ThemeModeCard(
          value: ThemeMode.system,
          onChanged: onChanged,
        );

        expect(card.value, ThemeMode.system);
        expect(card.onChanged, onChanged);
      });
    });

    group('header', () {
      testWidgets('shows Appearance in the titleLarge style, tinted '
          'onSurfaceVariant', (tester) async {
        await tester.pumpCard(value: ThemeMode.dark);

        final headerFinder = find.text('Appearance');
        final theme = Theme.of(tester.element(headerFinder));

        expect(headerFinder, findsOneWidget);
        expect(
          tester.widget<Text>(headerFinder).style,
          theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
      });

      testWidgets('is inset by the header padding', (tester) async {
        await tester.pumpCard(value: ThemeMode.dark);

        final padding = tester.widget<Padding>(
          find
              .ancestor(
                of: find.text('Appearance'),
                matching: find.byType(Padding),
              )
              .first,
        );

        expect(padding.padding, const EdgeInsets.fromLTRB(16, 0, 16, 8));
      });

      testWidgets('sits above the card, aligned to the start', (tester) async {
        await tester.pumpCard(value: ThemeMode.dark);

        final column = tester.widget<Column>(
          find
              .descendant(
                of: find.byType(ThemeModeCard),
                matching: find.byType(Column),
              )
              .first,
        );

        expect(column.mainAxisSize, MainAxisSize.min);
        expect(column.crossAxisAlignment, CrossAxisAlignment.start);
        expect(
          tester.getBottomLeft(find.text('Appearance')).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(Card)).dy),
        );
      });
    });

    group('card', () {
      testWidgets('is a clipped, margin-free surfaceContainerHigh card', (
        tester,
      ) async {
        await tester.pumpCard(value: ThemeMode.dark);

        final cardFinder = find.byType(Card);
        final card = tester.widget<Card>(cardFinder);
        final theme = Theme.of(tester.element(cardFinder));

        expect(card.margin, EdgeInsets.zero);
        expect(card.clipBehavior, Clip.antiAlias);
        expect(card.color, theme.colorScheme.surfaceContainerHigh);
      });

      testWidgets('lists Light, Dark and System in that order', (tester) async {
        await tester.pumpCard(value: ThemeMode.dark);

        final tiles = tester.widgetList<ListTile>(find.byType(ListTile));

        expect(
          tiles.map((tile) => (tile.title! as Text).data),
          _options.map((option) => option.label),
        );
        expect(
          tiles.map((tile) => (tile.leading! as Icon).icon),
          _options.map((option) => option.icon),
        );
      });

      testWidgets('separates the rows with hairline dividers', (tester) async {
        await tester.pumpCard(value: ThemeMode.dark);

        final dividers = tester.widgetList<Divider>(find.byType(Divider));

        expect(dividers, hasLength(_options.length - 1));
        expect(dividers.every((divider) => divider.height == 1), isTrue);
      });
    });

    group('selection', () {
      for (final selected in _options) {
        testWidgets('marks only ${selected.label} when the value is '
            '${selected.mode}', (tester) async {
          await tester.pumpCard(value: selected.mode);

          for (final option in _options) {
            final isSelected = option.mode == selected.mode;
            final tile = tester.widget<ListTile>(tester.tile(option.label));

            expect(tile.selected, isSelected, reason: option.label);
            expect(
              tester.checkIn(option.label),
              isSelected ? findsOneWidget : findsNothing,
              reason: option.label,
            );
          }
          expect(find.byIcon(Icons.check), findsOneWidget);
        });
      }

      testWidgets('moves the mark when the value changes', (tester) async {
        await tester.pumpCard(value: ThemeMode.light);
        expect(tester.checkIn('Light'), findsOneWidget);

        await tester.pumpCard(value: ThemeMode.system);

        expect(tester.checkIn('Light'), findsNothing);
        expect(tester.checkIn('System'), findsOneWidget);
      });
    });

    group('tapping', () {
      for (final option in _options) {
        testWidgets('${option.label} reports ${option.mode}', (tester) async {
          final changes = <ThemeMode>[];
          final other = _options.firstWhere((o) => o.mode != option.mode);

          await tester.pumpCard(value: other.mode, changes: changes);
          await tester.tap(tester.tile(option.label));
          await tester.pump();

          expect(changes, [option.mode]);
        });
      }

      testWidgets('the already selected row still reports its mode', (
        tester,
      ) async {
        final changes = <ThemeMode>[];

        await tester.pumpCard(value: ThemeMode.dark, changes: changes);
        await tester.tap(tester.tile('Dark'));
        await tester.pump();

        expect(changes, [ThemeMode.dark]);
      });

      testWidgets('does not move the mark by itself', (tester) async {
        await tester.pumpCard(value: ThemeMode.dark);

        await tester.tap(tester.tile('Light'));
        await tester.pump();

        expect(tester.checkIn('Dark'), findsOneWidget);
        expect(tester.checkIn('Light'), findsNothing);
      });
    });
  });
}
