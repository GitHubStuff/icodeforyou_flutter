// packages/application_settings_widget/test/src/util/settings_sliver_test.dart
import 'package:application_settings_widget/src/util/settings_sliver.dart'
    show SettingsSliver, settingsGap;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gap/gap.dart' show Gap;

const double _settingHeight = 100;

// A viewport treats a sliver without extent as offstage, and finders skip
// offstage widgets by default. Including them finds an empty SettingsSliver,
// and makes findsNothing prove that a widget was not built at all.
final Finder _sliver = find.byType(SettingsSliver, skipOffstage: false);
final Finder _gaps = find.byType(Gap, skipOffstage: false);

Finder _setting(int index) =>
    find.byKey(ValueKey<int>(index), skipOffstage: false);

List<Widget> _buildSettings(int count) => [
  for (var index = 0; index < count; index++)
    SizedBox(key: ValueKey<int>(index), height: _settingHeight),
];

Future<void> _pumpSettings(WidgetTester tester, List<Widget> settings) {
  return tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: CustomScrollView(slivers: [SettingsSliver(settings: settings)]),
    ),
  );
}

void main() {
  group('SettingsSliver', () {
    testWidgets('renders nothing when there are no settings', (tester) async {
      await _pumpSettings(tester, _buildSettings(0));

      expect(_sliver, findsOneWidget);
      expect(_setting(0), findsNothing);
      expect(_gaps, findsNothing);
    });

    testWidgets('renders a single setting without a gap', (tester) async {
      await _pumpSettings(tester, _buildSettings(1));

      expect(_setting(0), findsOneWidget);
      expect(_gaps, findsNothing);
    });

    testWidgets('places a gap only between neighbours', (tester) async {
      await _pumpSettings(tester, _buildSettings(3));

      expect(_gaps, findsNWidgets(2));
    });

    testWidgets('lays out settings in order, settingsGap apart', (
      tester,
    ) async {
      await _pumpSettings(tester, _buildSettings(3));

      expect(tester.getTopLeft(_setting(0)).dy, 0);
      for (var index = 1; index < 3; index++) {
        final previousBottom = tester.getBottomLeft(_setting(index - 1)).dy;
        final currentTop = tester.getTopLeft(_setting(index)).dy;

        expect(currentTop - previousBottom, settingsGap);
      }
    });

    testWidgets('builds settings lazily and disposes distant ones', (
      tester,
    ) async {
      const count = 100;
      const lastIndex = count - 1;
      await _pumpSettings(tester, _buildSettings(count));

      expect(_setting(0), findsOneWidget);
      expect(_setting(lastIndex), findsNothing);

      await tester.scrollUntilVisible(_setting(lastIndex), 500);
      await tester.pumpAndSettle();

      expect(_setting(lastIndex), findsOneWidget);
      expect(_setting(0), findsNothing);
    });
  });
}
