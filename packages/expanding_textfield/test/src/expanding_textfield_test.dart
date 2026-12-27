// packages/expanding_textfield/test/src/expanding_textfield_test.dart

import 'package:expanding_textfield/expanding_textfield.dart'
    show ExpandingTextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [field] inside a Material scaffold and returns the theme in use.
Future<ThemeData> _pump(WidgetTester tester, Widget field) async {
  final theme = ThemeData();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Theme(data: theme, child: field),
      ),
    ),
  );
  return theme;
}

void main() {
  group('ExpandingTextField', () {
    testWidgets('applies its multiline defaults', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        ExpandingTextField(controller: controller, onChanged: (_) {}),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.minLines, 4);
      expect(field.maxLines, 10);
      expect(field.keyboardType, TextInputType.multiline);
      expect(field.autofocus, isFalse);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.textInputAction, TextInputAction.newline);
      expect(field.style!.fontFamily, 'monospace');
      expect(field.style!.fontSize, 18);
      expect(field.style!.fontWeight, FontWeight.bold);
    });

    // Regression: the label used to be the hardcoded literal 'LabelText',
    // drawn on every field.
    testWidgets('shows no label unless one is given', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          hintText: 'type here',
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.labelText, isNull);
      expect(field.decoration!.label, isNull);
      expect(find.text('LabelText'), findsNothing);
    });

    testWidgets('shows the given label, floating even when empty', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          labelText: 'Description',
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.labelText, 'Description');
      expect(
        field.decoration!.floatingLabelBehavior,
        FloatingLabelBehavior.always,
      );
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('LabelText'), findsNothing);
    });

    // Regression: autofocus used to be hardcoded to true, so every field
    // competed for the keyboard as soon as it was built.
    testWidgets('does not take focus on its own', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          focusNode: focusNode,
        ),
      );
      await tester.pump();

      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('takes focus when autofocus is set', (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          focusNode: focusNode,
          autofocus: true,
        ),
      );
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofocus, isTrue);
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('leaves focus with an earlier autofocus field', (tester) async {
      final tagController = TextEditingController();
      final controller = TextEditingController();
      final tagFocusNode = FocusNode();
      final focusNode = FocusNode();
      addTearDown(tagController.dispose);
      addTearDown(controller.dispose);
      addTearDown(tagFocusNode.dispose);
      addTearDown(focusNode.dispose);

      await _pump(
        tester,
        Column(
          children: [
            TextField(
              controller: tagController,
              focusNode: tagFocusNode,
              autofocus: true,
            ),
            ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
              focusNode: focusNode,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(tagFocusNode.hasFocus, isTrue);
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('honours custom lines, style, and hint', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      const style = TextStyle(fontSize: 12);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          minLines: 2,
          maxLines: null,
          textStyle: style,
          hintText: 'type here',
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.minLines, 2);
      expect(field.maxLines, isNull);
      expect(field.style, style);
      expect(field.decoration!.hintText, 'type here');
    });

    // Regression: TextInputType.text used to trip a TextField assertion,
    // because the newline action requires the multiline keyboard.
    for (final maxLines in [10, null]) {
      testWidgets(
        'treats a text keyboard as multiline when maxLines is $maxLines',
        (tester) async {
          final controller = TextEditingController();
          addTearDown(controller.dispose);

          await _pump(
            tester,
            ExpandingTextField(
              controller: controller,
              onChanged: (_) {},
              maxLines: maxLines,
              keyboardType: TextInputType.text,
            ),
          );

          expect(tester.takeException(), isNull);
          final field = tester.widget<TextField>(find.byType(TextField));
          expect(field.keyboardType, TextInputType.multiline);
        },
      );
    }

    testWidgets('keeps a text keyboard on a single line field', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          minLines: 1,
          maxLines: 1,
          keyboardType: TextInputType.text,
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.keyboardType, TextInputType.text);
    });

    testWidgets('passes other keyboard types through', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          keyboardType: TextInputType.url,
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.keyboardType, TextInputType.url);
    });

    testWidgets('defaults the border color to the theme primary', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      final theme = await _pump(
        tester,
        ExpandingTextField(controller: controller, onChanged: (_) {}),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      final enabled = field.decoration!.enabledBorder! as OutlineInputBorder;
      final focused = field.decoration!.focusedBorder! as OutlineInputBorder;
      expect(enabled.borderSide.color, theme.colorScheme.primary);
      expect(focused.borderSide.color, theme.colorScheme.primary);
      expect(focused.borderSide.width, 2);
    });

    testWidgets('uses a supplied border color', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          borderColor: Colors.teal,
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      final enabled = field.decoration!.enabledBorder! as OutlineInputBorder;
      expect(enabled.borderSide.color, Colors.teal);
    });

    testWidgets('forwards text input to onChanged', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? received;

      await _pump(
        tester,
        ExpandingTextField(
          controller: controller,
          onChanged: (value) => received = value,
        ),
      );

      await tester.enterText(find.byType(TextField), 'hello');

      expect(received, 'hello');
      expect(controller.text, 'hello');
    });

    test('asserts when maxLines is less than minLines', () {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      expect(
        () => ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          minLines: 4,
          maxLines: 2,
        ),
        throwsAssertionError,
      );
    });

    test('asserts when minLines is below one', () {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      expect(
        () => ExpandingTextField(
          controller: controller,
          onChanged: (_) {},
          minLines: 0,
        ),
        throwsAssertionError,
      );
    });
  });
}
