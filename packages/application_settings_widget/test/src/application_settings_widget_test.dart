// packages/application_settings_widget/test/src/application_settings_widget_test.dart

import 'package:application_settings_widget/application_settings_widget.dart'
    show ApplicationSettingsWidget, CupertinoSettings, MaterialSettings;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:search_widget/search_widget.dart' show SearchWidget;

const List<OSPlatform> _materialPlatforms = [
  OSPlatform.android,
  OSPlatform.linux,
];

const List<OSPlatform> _cupertinoPlatforms = [
  OSPlatform.iOS,
  OSPlatform.macOS,
  OSPlatform.web,
  OSPlatform.windows,
];

void main() {
  tearDown(OSPlatform.override);

  Future<BuildContext> pumpContext(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    return tester.element(find.byType(SizedBox));
  }

  // The runtime key keeps the constructor call non-const, so LCOV records it.
  ApplicationSettingsWidget createWidget() =>
      ApplicationSettingsWidget(key: UniqueKey());

  group('ApplicationSettingsWidget', () {
    test('exposes its navigation route', () {
      expect(ApplicationSettingsWidget.route, '/application_settings_widget');
    });

    test('accounts for every platform', () {
      expect(
        [..._materialPlatforms, ..._cupertinoPlatforms, OSPlatform.fuchsia],
        unorderedEquals(OSPlatform.values),
      );
    });

    for (final platform in _materialPlatforms) {
      testWidgets('builds MaterialSettings on ${platform.name}', (
        tester,
      ) async {
        final context = await pumpContext(tester);
        OSPlatform.override(to: platform);

        final built = createWidget().build(context);

        expect(
          built,
          isA<MaterialSettings>()
              .having(
                (w) => w.searchWidget,
                'searchWidget',
                isA<SearchWidget>(),
              )
              .having((w) => w.settings, 'settings', isEmpty),
        );
      });
    }

    for (final platform in _cupertinoPlatforms) {
      testWidgets('builds CupertinoSettings on ${platform.name}', (
        tester,
      ) async {
        final context = await pumpContext(tester);
        OSPlatform.override(to: platform);

        final built = createWidget().build(context);

        expect(
          built,
          isA<CupertinoSettings>()
              .having(
                (w) => w.searchWidget,
                'searchWidget',
                isA<SearchWidget>(),
              )
              .having(
                (w) => w.captionWidget,
                'captionWidget',
                isA<Text>().having((t) => t.data, 'data', 'Settings'),
              )
              .having((w) => w.settings, 'settings', isEmpty),
        );
      });
    }

    testWidgets('throws UnimplementedError on fuchsia', (tester) async {
      final context = await pumpContext(tester);
      OSPlatform.override(to: OSPlatform.fuchsia);

      expect(() => createWidget().build(context), throwsUnimplementedError);
    });
  });
}
