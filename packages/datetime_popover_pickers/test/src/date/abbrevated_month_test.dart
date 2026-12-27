// packages/datetime_popover_pickers/test/src/date/abbrevated_month_test.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_popover_pickers/src/date/abbrevated_month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const abbreviations = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  group('AbbreviatedMonth', () {
    // Constructed at runtime (not const) so the constructor is executed
    // and recorded by coverage.
    // ignore: prefer_const_constructors
    final localizations = AbbreviatedMonth();

    test('is a DefaultCupertinoLocalizations', () {
      expect(localizations, isA<DefaultCupertinoLocalizations>());
    });

    for (var month = 1; month <= abbreviations.length; month++) {
      final expected = abbreviations[month - 1];

      test('datePickerMonth($month) is $expected', () {
        expect(localizations.datePickerMonth(month), expected);
      });

      test('datePickerStandaloneMonth($month) is $expected', () {
        expect(localizations.datePickerStandaloneMonth(month), expected);
      });
    }

    test('keeps the inherited non-month labels', () {
      expect(
        localizations.datePickerYear(2024),
        const DefaultCupertinoLocalizations().datePickerYear(2024),
      );
    });
  });

  group('AbbreviatedMonth.delegate', () {
    const delegate = AbbreviatedMonth.delegate;

    test('supports English', () {
      expect(delegate.isSupported(const Locale('en')), isTrue);
    });

    test('supports regional English', () {
      expect(delegate.isSupported(const Locale('en', 'GB')), isTrue);
    });

    test('does not support other languages', () {
      expect(delegate.isSupported(const Locale('fr')), isFalse);
    });

    test('loads an AbbreviatedMonth', () async {
      final loaded = await delegate.load(const Locale('en'));

      expect(loaded, isA<AbbreviatedMonth>());
    });

    test('never asks to be reloaded', () {
      expect(delegate.shouldReload(delegate), isFalse);
    });

    testWidgets('installs AbbreviatedMonth below Localizations', (
      tester,
    ) async {
      late CupertinoLocalizations resolved;

      await tester.pumpWidget(
        CupertinoApp(
          localizationsDelegates: const [AbbreviatedMonth.delegate],
          home: Builder(
            builder: (context) {
              resolved = CupertinoLocalizations.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolved, isA<AbbreviatedMonth>());
      expect(resolved.datePickerMonth(9), 'Sep');
    });
  });
}
