// packages/datetime_popover_pickers/test/src/util/picker_surface_test.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_popover_pickers/datetime_popover_pickers.dart';
import 'package:datetime_popover_pickers/src/util/picker_surface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/wheel_tester.dart';

void main() {
  const label = 'label';
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  /// The colour of text that Flutter shows outside a `Material`.
  const fallbackRed = Color(0xD0FF0000);

  final onLight = CupertinoColors.label.color.toARGB32();
  final onDark = CupertinoColors.label.darkColor.toARGB32();

  PickerSurface surface({TextStyle? textStyle}) => PickerSurface(
    size: PickerSize.large,
    textStyle: textStyle,
    builder: (_, style) => Text(label, style: style),
  );

  group('PickerSurface', () {
    group('without a CupertinoTheme', () {
      for (final system in Brightness.values) {
        testWidgets('dark text means a light surface, system ${system.name}', (
          tester,
        ) async {
          await tester.pumpOnSurface(
            surface(),
            textColor: black,
            system: system,
          );

          expect(tester.labelColor(label), onLight);
        });

        testWidgets('light text means a dark surface, system ${system.name}', (
          tester,
        ) async {
          await tester.pumpOnSurface(
            surface(),
            textColor: white,
            system: system,
          );

          expect(tester.labelColor(label), onDark);
        });

        for (final (name, color) in [
          ('no text colour', null),
          ('an unclear text colour', fallbackRed),
        ]) {
          testWidgets('$name follows the system, ${system.name}', (
            tester,
          ) async {
            await tester.pumpOnSurface(
              surface(),
              textColor: color,
              system: system,
            );

            expect(
              tester.labelColor(label),
              system == Brightness.dark ? onDark : onLight,
            );
          });
        }
      }
    });

    group('with a CupertinoTheme above the surface', () {
      testWidgets('light text wins over a light theme', (tester) async {
        await tester.pumpOnSurface(
          surface(),
          textColor: white,
          system: Brightness.dark,
          appTheme: Brightness.light,
        );

        expect(tester.labelColor(label), onDark);
      });

      testWidgets('dark text wins over a dark theme', (tester) async {
        await tester.pumpOnSurface(
          surface(),
          textColor: black,
          system: Brightness.dark,
          appTheme: Brightness.dark,
        );

        expect(tester.labelColor(label), onLight);
      });

      for (final theme in Brightness.values) {
        testWidgets('an unclear text colour follows the ${theme.name} theme', (
          tester,
        ) async {
          await tester.pumpOnSurface(
            surface(),
            textColor: fallbackRed,
            system: theme == Brightness.dark
                ? Brightness.light
                : Brightness.dark,
            appTheme: theme,
          );

          expect(
            tester.labelColor(label),
            theme == Brightness.dark ? onDark : onLight,
          );
        });
      }
    });

    testWidgets('a CupertinoTheme closer than the text colour wins', (
      tester,
    ) async {
      await tester.pumpOnSurface(
        CupertinoTheme(
          data: const CupertinoThemeData(brightness: Brightness.dark),
          child: surface(),
        ),
        textColor: black,
        system: Brightness.light,
      );

      expect(tester.labelColor(label), onDark);
    });

    testWidgets('keeps its child when the surface changes', (tester) async {
      await tester.pumpOnSurface(
        surface(),
        textColor: black,
        system: Brightness.dark,
      );
      final before = tester.element(find.text(label));

      for (final color in [fallbackRed, white]) {
        await tester.pumpOnSurface(
          surface(),
          textColor: color,
          system: Brightness.dark,
        );
        expect(tester.element(find.text(label)), same(before));
      }
    });

    testWidgets('resolves a dynamic colour in textStyle', (tester) async {
      await tester.pumpOnSurface(
        surface(
          textStyle: const TextStyle(color: CupertinoColors.activeBlue),
        ),
        textColor: white,
        system: Brightness.light,
      );

      expect(
        tester.labelColor(label),
        CupertinoColors.activeBlue.darkColor.toARGB32(),
      );
    });

    testWidgets('takes the font size from the size preset', (tester) async {
      await tester.pumpOnSurface(
        surface(textStyle: const TextStyle(fontSize: 99)),
        textColor: black,
        system: Brightness.light,
      );

      expect(tester.labelStyle(label).fontSize, PickerSize.large.fontSize);
    });
  });
}
