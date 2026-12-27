// packages/datetime_popover_pickers/test/helpers/wheel_tester.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Drives the [CupertinoPicker] wheels of the picker under test.
extension WheelTester on WidgetTester {
  /// Pumps [picker] centred inside a [CupertinoApp], so it is laid out at
  /// its intrinsic size with theme, directionality and media query present.
  Future<void> pumpPicker(Widget picker) =>
      pumpWidget(CupertinoApp(home: Center(child: picker)));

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
}
