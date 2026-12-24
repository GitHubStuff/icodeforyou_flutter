// packages/application_settings_widget/test/src/material_settings_test.dart
import 'package:application_settings_widget/application_settings_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _screen = Size(800, 600);
const double _rowHeight = 40;
const double _searchHeight = 50;
const Key _searchKey = ValueKey<String>('search');

final Finder _search = find.byKey(_searchKey);

Finder _row(int index) => find.byKey(ValueKey<int>(index));

Widget _tappable({
  required Key key,
  required double height,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    key: key,
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(height: height),
  );
}

/// Pumps the widget and returns the log of tapped children.
Future<List<String>> _pumpSettings(
  WidgetTester tester, {
  int count = 3,
  EdgeInsets? padding,
  EdgeInsets safeArea = EdgeInsets.zero,
  double keyboardHeight = 0,
}) async {
  final taps = <String>[];
  final searchWidget = _tappable(
    key: _searchKey,
    height: _searchHeight,
    onTap: () => taps.add('search'),
  );
  final settings = [
    for (var index = 0; index < count; index++)
      _tappable(
        key: ValueKey<int>(index),
        height: _rowHeight,
        onTap: () => taps.add('setting'),
      ),
  ];

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: _screen,
        padding: safeArea,
        viewInsets: EdgeInsets.only(bottom: keyboardHeight),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: padding == null
            ? MaterialSettings(searchWidget: searchWidget, settings: settings)
            : MaterialSettings(
                searchWidget: searchWidget,
                settings: settings,
                padding: padding,
              ),
      ),
    ),
  );
  return taps;
}

Future<void> _scrollUp(WidgetTester tester, double distance) async {
  await tester.drag(find.byType(CustomScrollView), Offset(0, -distance));
  await tester.pumpAndSettle();
}

void main() {
  group('MaterialSettings search', () {
    testWidgets('sits along the top, below the status bar', (tester) async {
      await _pumpSettings(tester, safeArea: const EdgeInsets.only(top: 24));

      const top = 24.0 + 8;
      expect(
        tester.getRect(_search),
        Rect.fromLTRB(16, top, _screen.width - 16, top + _searchHeight),
      );
    });

    testWidgets('stays in place while the settings scroll', (tester) async {
      await _pumpSettings(tester, count: 50);
      final before = tester.getRect(_search);

      await _scrollUp(tester, 300);

      expect(tester.getRect(_search), before);
    });

    testWidgets('stays in front of the settings', (tester) async {
      final taps = await _pumpSettings(tester, count: 50);
      await _scrollUp(tester, 300);

      final search = tester.getRect(_search);
      final rowsBehindSearch = [
        for (var index = 0; index < 50; index++)
          if (_row(index).evaluate().isNotEmpty)
            if (tester.getRect(_row(index)).overlaps(search)) index,
      ];
      expect(rowsBehindSearch, isNotEmpty);

      await tester.tapAt(search.topCenter + const Offset(0, 5));
      await tester.tapAt(search.center);
      await tester.tapAt(search.bottomCenter - const Offset(0, 5));

      expect(taps, ['search', 'search', 'search']);
    });
  });

  group('MaterialSettings settings', () {
    testWidgets('start 8 below the search', (tester) async {
      await _pumpSettings(tester);

      final gap =
          tester.getTopLeft(_row(0)).dy - tester.getBottomLeft(_search).dy;

      expect(gap, 8);
    });

    testWidgets('stop above the navigation bar', (tester) async {
      const count = 50;
      final lastRow = _row(count - 1);
      await _pumpSettings(
        tester,
        count: count,
        safeArea: const EdgeInsets.only(bottom: 34),
      );

      await tester.scrollUntilVisible(lastRow, 200);
      await _scrollUp(tester, 1000);

      expect(
        tester.getRect(lastRow).bottom,
        moreOrLessEquals(_screen.height - 34 - 8),
      );
    });

    testWidgets('stop above the keyboard', (tester) async {
      const count = 50;
      final lastRow = _row(count - 1);
      await _pumpSettings(tester, count: count, keyboardHeight: 300);

      await tester.scrollUntilVisible(lastRow, 200);
      await _scrollUp(tester, 1000);

      expect(
        tester.getRect(lastRow).bottom,
        moreOrLessEquals(_screen.height - 300 - 8),
      );
    });
  });

  testWidgets('MaterialSettings applies a custom padding', (tester) async {
    await _pumpSettings(tester, padding: const EdgeInsets.all(24));

    expect(tester.getTopLeft(_search), const Offset(24, 24));
    expect(
      tester.getTopLeft(_row(0)),
      const Offset(24, 24 + _searchHeight + 24),
    );
  });
}
