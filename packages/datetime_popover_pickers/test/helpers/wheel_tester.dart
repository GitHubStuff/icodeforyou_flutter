// packages/datetime_popover_pickers/test/helpers/wheel_tester.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Drives the [CupertinoPicker] wheels of the picker under test.
extension WheelTester on WidgetTester {
  /// Pumps [picker] centred inside a [CupertinoApp], so it is laid out at
  /// its intrinsic size with theme, directionality and media query present.
  Future<void> pumpPicker(Widget picker, {Brightness? brightness}) =>
      pumpWidget(
        CupertinoApp(
          theme: CupertinoThemeData(brightness: brightness),
          home: Center(child: picker),
        ),
      );

  /// Pumps [child] on a surface whose text has [textColor], while the system
  /// setting is [system].
  ///
  /// With [appTheme], a [CupertinoTheme] of that brightness sits above the
  /// surface, as it does in an app. Without it there is no [CupertinoTheme].
  Future<void> pumpOnSurface(
    Widget child, {
    required Color? textColor,
    required Brightness system,
    Brightness? appTheme,
  }) {
    final surface = DefaultTextStyle(
      style: TextStyle(color: textColor),
      child: Center(child: child),
    );
    return pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          platformBrightness: system,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: appTheme == null
              ? surface
              : CupertinoTheme(
                  data: CupertinoThemeData(brightness: appTheme),
                  child: surface,
                ),
        ),
      ),
    );
  }

  /// Number of wheels currently on screen.
  int get wheelCount => widgetList(find.byType(CupertinoPicker)).length;

  /// Controller of the wheel at [column], counted from the leading edge.
  FixedExtentScrollController wheel(int column) =>
      widgetList<CupertinoPicker>(find.byType(CupertinoPicker))
          .elementAt(column)
          .scrollController!;

  /// Moves the wheel at [column] to [item] and lets every animation settle.
  Future<void> spinWheel(int column, int item) async {
    wheel(column).jumpToItem(item);
    await pumpAndSettle();
  }

  /// Resolved style of the single wheel label reading [label].
  TextStyle labelStyle(String label) => widget<Text>(find.text(label)).style!;

  /// Colour that the single wheel label reading [label] is painted in.
  int labelColor(String label) => labelStyle(label).color!.toARGB32();
}
