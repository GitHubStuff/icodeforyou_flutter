// packages/application_settings_widget/test/src/cupertino_settings_test.dart
import 'package:application_settings_widget/application_settings_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _screen = Size(800, 600);
const double _rowHeight = 40;
const double _searchHeight = 50;
const Key _searchKey = ValueKey<String>('search');

final Finder _search = find.byKey(_searchKey);
final Finder _caption = find.text('Settings');

Finder _row(int index) => find.byKey(ValueKey<int>(index));

Future<void> _pumpSettings(
  WidgetTester tester, {
  int count = 3,
  EdgeInsets? padding,
  EdgeInsets safeArea = EdgeInsets.zero,
  double keyboardHeight = 0,
  TextDirection textDirection = TextDirection.ltr,
}) {
  const searchWidget = SizedBox(key: _searchKey, height: _searchHeight);
  const captionWidget = Text('Settings');
  final settings = [
    for (var index = 0; index < count; index++)
      SizedBox(key: ValueKey<int>(index), height: _rowHeight),
  ];

  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: _screen,
        padding: safeArea,
        viewInsets: EdgeInsets.only(bottom: keyboardHeight),
      ),
      child: Directionality(
        textDirection: textDirection,
        child: padding == null
            ? CupertinoSettings(
                searchWidget: searchWidget,
                captionWidget: captionWidget,
                settings: settings,
              )
            : CupertinoSettings(
                searchWidget: searchWidget,
                captionWidget: captionWidget,
                settings: settings,
                padding: padding,
              ),
      ),
    ),
  );
}

void main() {
  group('CupertinoSettings caption', () {
    testWidgets('starts at the top-left, below the status bar', (tester) async {
      await _pumpSettings(tester, safeArea: const EdgeInsets.only(top: 59));

      expect(tester.getTopLeft(_caption), const Offset(16, 59 + 8));
    });

    testWidgets('starts at the top-right in right-to-left text', (
      tester,
    ) async {
      await _pumpSettings(tester, textDirection: TextDirection.rtl);

      expect(tester.getTopRight(_caption), Offset(_screen.width - 16, 8));
    });

    testWidgets('sits 8 above the first setting', (tester) async {
      await _pumpSettings(tester);

      final gap =
          tester.getTopLeft(_row(0)).dy - tester.getBottomLeft(_caption).dy;

      expect(gap, 8);
    });

    testWidgets('scrolls away with the settings', (tester) async {
      await _pumpSettings(tester, count: 50);
      expect(_caption.hitTestable(), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(_caption.hitTestable(), findsNothing);
    });
  });

  group('CupertinoSettings search', () {
    testWidgets('floats above the home indicator', (tester) async {
      await _pumpSettings(tester, safeArea: const EdgeInsets.only(bottom: 34));

      final bottom = _screen.height - 34 - 8;
      expect(
        tester.getRect(_search),
        Rect.fromLTRB(16, bottom - _searchHeight, _screen.width - 16, bottom),
      );
    });

    testWidgets('rises above the keyboard and drops back', (tester) async {
      await _pumpSettings(tester, keyboardHeight: 300);
      expect(tester.getRect(_search).bottom, _screen.height - 300 - 8);

      await _pumpSettings(tester);
      expect(tester.getRect(_search).bottom, _screen.height - 8);
    });

    testWidgets('stays in place while the settings scroll', (tester) async {
      await _pumpSettings(tester, count: 50);
      final before = tester.getRect(_search);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(tester.getRect(_search), before);
    });
  });

  group('CupertinoSettings settings', () {
    testWidgets('pass behind the search', (tester) async {
      await _pumpSettings(tester, count: 50);

      final search = tester.getRect(_search);
      final rowsBehindSearch = [
        for (var index = 0; index < 50; index++)
          if (_row(index).evaluate().isNotEmpty)
            if (tester.getRect(_row(index)).overlaps(search)) index,
      ];

      expect(rowsBehindSearch, isNotEmpty);
    });

    for (final keyboardHeight in <double>[0, 300]) {
      testWidgets('scroll clear of the search with a keyboard height of '
          '$keyboardHeight', (tester) async {
        const count = 50;
        final lastRow = _row(count - 1);
        await _pumpSettings(
          tester,
          count: count,
          keyboardHeight: keyboardHeight,
        );

        await tester.scrollUntilVisible(lastRow, 200);
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -1000),
        );
        await tester.pumpAndSettle();

        final gap =
            tester.getTopLeft(_search).dy - tester.getBottomLeft(lastRow).dy;
        expect(gap, moreOrLessEquals(8));
      });
    }
  });

  testWidgets('CupertinoSettings applies a custom padding', (tester) async {
    await _pumpSettings(tester, padding: const EdgeInsets.all(24));

    expect(tester.getTopLeft(_caption), const Offset(24, 24));
    expect(
      tester.getBottomRight(_search),
      Offset(_screen.width - 24, _screen.height - 24),
    );
  });
}
