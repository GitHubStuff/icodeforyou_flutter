// packages/sincewhen_widgets/test/src/glossary_edits/widgets/glossary_item_create_dialog_test.dart

import 'package:expanding_textfield/expanding_textfield.dart'
    show ExpandingTextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ice_chip/ice_chip.dart' show IceChip;
import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show GlossaryItem;
import 'package:sincewhen_widgets/sincewhen_widgets.dart'
    show GlossaryItemCreateDialog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const createdTimestamp = 1700000000000000;
  const colorArgb = 0xFF336699;
  const lightImpact = 'HapticFeedbackType.lightImpact';

  // The `arguments` of every `HapticFeedback.vibrate` platform call, in order.
  final hapticCalls = <Object?>[];

  // What `GlossaryItemCreateDialog.show` resolved with, and whether it has.
  GlossaryItem? result;
  var completed = false;

  final dialogFinder = find.byType(GlossaryItemCreateDialog);
  final tagFieldFinder = find.widgetWithText(TextField, 'TAG');
  final descrFieldFinder = find.byType(ExpandingTextField);
  final chipFinder = find.byType(IceChip);
  final cancelFinder = find.widgetWithText(OutlinedButton, 'Cancel');
  final addFinder = find.widgetWithText(FilledButton, 'Add');

  setUp(() {
    hapticCalls.clear();
    result = null;
    completed = false;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            hapticCalls.add(call.arguments);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  /// Pumps a host screen and opens the dialog through
  /// [GlossaryItemCreateDialog.show], recording what it resolves with.
  Future<void> openDialog(
    WidgetTester tester, {
    String initialTag = '',
    String initialDescr = '',
    String? errorText,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await GlossaryItemCreateDialog.show(
                    context,
                    createdTimestamp: createdTimestamp,
                    colorArgb: colorArgb,
                    initialTag: initialTag,
                    initialDescr: initialDescr,
                    errorText: errorText,
                  );
                  completed = true;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> enterTag(WidgetTester tester, String text) async {
    await tester.enterText(tagFieldFinder, text);
    await tester.pump();
  }

  Future<void> enterDescr(WidgetTester tester, String text) async {
    await tester.enterText(descrFieldFinder, text);
    await tester.pump();
  }

  Future<void> tapButton(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String tagText(WidgetTester tester) =>
      tester.widget<TextField>(tagFieldFinder).controller!.text;

  bool addEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(addFinder).onPressed != null;

  bool chipShowsBorder(WidgetTester tester) =>
      tester.widget<IceChip>(chipFinder).showBorder;

  group('GlossaryItemCreateDialog', () {
    group('show', () {
      testWidgets(
        'renders the editor with the given values and Add disabled',
        (tester) async {
          await openDialog(tester);

          expect(dialogFinder, findsOneWidget);
          expect(find.text('Glossary Item Details Editor'), findsOneWidget);
          expect(find.text('Preview:'), findsOneWidget);
          expect(find.text('Tag Description'), findsOneWidget);
          expect(tagFieldFinder, findsOneWidget);
          expect(descrFieldFinder, findsOneWidget);

          final dialog = tester.widget<GlossaryItemCreateDialog>(
            dialogFinder,
          );
          expect(dialog.createdTimestamp, createdTimestamp);
          expect(dialog.colorArgb, colorArgb);
          expect(dialog.initialTag, isEmpty);
          expect(dialog.initialDescr, isEmpty);
          expect(dialog.errorText, isNull);
          expect(tagText(tester), isEmpty);

          final chip = tester.widget<IceChip>(chipFinder);
          expect(chip.backgroundColor, const Color(colorArgb));
          expect(chip.showBorder, isTrue);

          expect(addEnabled(tester), isFalse);
          expect(completed, isFalse);
        },
      );

      testWidgets('opens on the nearest navigator, not the root one', (
        tester,
      ) async {
        final nestedKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            home: Navigator(
              key: nestedKey,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () => GlossaryItemCreateDialog.show(
                        context,
                        createdTimestamp: createdTimestamp,
                        colorArgb: colorArgb,
                      ),
                      child: const Text('Open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: find.byKey(nestedKey), matching: dialogFinder),
          findsOneWidget,
        );
      });

      testWidgets('is not dismissed by tapping the barrier', (tester) async {
        await openDialog(tester);

        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        expect(dialogFinder, findsOneWidget);
        expect(completed, isFalse);
      });
    });

    group('a rejected draft', () {
      const errorText = 'Not saved. That tag is already in use.';

      testWidgets(
        'starts with the given tag and description, shows the error in '
        'the error color, and enables Add',
        (tester) async {
          await openDialog(
            tester,
            initialTag: 'WORK',
            initialDescr: 'Work related items',
            errorText: errorText,
          );

          expect(tagText(tester), 'WORK');
          expect(
            find.descendant(of: chipFinder, matching: find.text('WORK')),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: descrFieldFinder,
              matching: find.text('Work related items'),
            ),
            findsOneWidget,
          );

          final error = tester.widget<Text>(find.text(errorText));
          final theme = Theme.of(tester.element(dialogFinder));
          expect(error.style?.color, theme.colorScheme.error);

          expect(addEnabled(tester), isTrue);
        },
      );

      testWidgets(
        'returns the corrected item when the tag is changed and Add is '
        'pressed',
        (tester) async {
          await openDialog(
            tester,
            initialTag: 'WORK',
            initialDescr: 'Work related items',
            errorText: errorText,
          );

          await enterTag(tester, 'office');
          await tapButton(tester, addFinder);

          expect(dialogFinder, findsNothing);
          expect(
            result,
            const GlossaryItem(
              id: 0,
              createdTimestamp: createdTimestamp,
              tag: 'OFFICE',
              colorArgb: colorArgb,
              descr: 'Work related items',
            ),
          );
        },
      );

      testWidgets('shows no error text when none is given', (tester) async {
        await openDialog(tester, initialTag: 'WORK');

        expect(tagText(tester), 'WORK');
        expect(find.text(errorText), findsNothing);
      });
    });

    group('tag field', () {
      testWidgets(
        'upper-cases input, strips whitespace, and mirrors it in the '
        'preview chip',
        (tester) async {
          await openDialog(tester);

          await enterTag(tester, 'a b c');

          expect(tagText(tester), 'ABC');
          expect(
            find.descendant(of: chipFinder, matching: find.text('ABC')),
            findsOneWidget,
          );
        },
      );

      testWidgets('limits input to 12 characters', (tester) async {
        await openDialog(tester);

        await enterTag(tester, 'abcdefghijklmnop');

        expect(tagText(tester), 'ABCDEFGHIJKL');
      });

      testWidgets('moves focus to the description when submitted', (
        tester,
      ) async {
        await openDialog(tester);

        final descrEditableFinder = find.descendant(
          of: descrFieldFinder,
          matching: find.byType(EditableText),
        );

        await tester.showKeyboard(tagFieldFinder);
        await tester.pump();
        expect(
          tester.widget<EditableText>(descrEditableFinder).focusNode.hasFocus,
          isFalse,
        );

        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();

        expect(
          tester.widget<EditableText>(descrEditableFinder).focusNode.hasFocus,
          isTrue,
        );
      });
    });

    group('preview chip', () {
      testWidgets(
        'toggles its border with light haptic feedback on each tap, for '
        'both the empty and the text chip',
        (tester) async {
          await openDialog(tester);
          expect(chipShowsBorder(tester), isTrue);

          // Empty chip.
          await tester.tap(chipFinder);
          await tester.pump();

          expect(chipShowsBorder(tester), isFalse);
          expect(hapticCalls, [lightImpact]);

          // Text chip keeps the toggled state and toggles back.
          await enterTag(tester, 'abc');
          expect(chipShowsBorder(tester), isFalse);

          await tester.tap(chipFinder);
          await tester.pump();

          expect(chipShowsBorder(tester), isTrue);
          expect(hapticCalls, [lightImpact, lightImpact]);
        },
      );
    });

    group('validation', () {
      testWidgets(
        'keeps Add disabled until the tag and description meet their '
        'length bounds',
        (tester) async {
          await openDialog(tester);
          expect(addEnabled(tester), isFalse);

          // Tag too short.
          await enterTag(tester, 'ab');
          await enterDescr(tester, 'long enough');
          expect(addEnabled(tester), isFalse);

          // Tag valid, description too short.
          await enterTag(tester, 'abc');
          await enterDescr(tester, 'four');
          expect(addEnabled(tester), isFalse);

          // Whitespace does not count toward the description length.
          await enterDescr(tester, '      ');
          expect(addEnabled(tester), isFalse);

          // Both at their minimum.
          await enterDescr(tester, 'fives');
          expect(addEnabled(tester), isTrue);
        },
      );
    });

    group('Cancel', () {
      testWidgets(
        'pops the dialog with null and fires light haptic feedback',
        (tester) async {
          await openDialog(tester);

          await tapButton(tester, cancelFinder);

          expect(dialogFinder, findsNothing);
          expect(completed, isTrue);
          expect(result, isNull);
          expect(hapticCalls, [lightImpact]);
        },
      );
    });

    group('Add', () {
      testWidgets(
        'pops the dialog with a GlossaryItem built from the trimmed input '
        'and fires light haptic feedback',
        (tester) async {
          await openDialog(tester);

          await enterTag(tester, 'work');
          await enterDescr(tester, '  Work related items  ');
          expect(addEnabled(tester), isTrue);

          await tapButton(tester, addFinder);

          expect(dialogFinder, findsNothing);
          expect(completed, isTrue);
          expect(
            result,
            isA<GlossaryItem>()
                .having((item) => item.id, 'id', 0)
                .having(
                  (item) => item.createdTimestamp,
                  'createdTimestamp',
                  createdTimestamp,
                )
                .having((item) => item.tag, 'tag', 'WORK')
                .having((item) => item.colorArgb, 'colorArgb', colorArgb)
                .having(
                  (item) => item.descr,
                  'descr',
                  'Work related items',
                ),
          );
          expect(hapticCalls, [lightImpact]);
        },
      );
    });
  });
}
