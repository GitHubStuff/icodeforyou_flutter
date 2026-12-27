// packages/place_holder_widget/test/src/place_holder_screen_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:place_holder_widget/place_holder_widget.dart'
    show PlaceholderScreen, PlaceholderWidget;

void main() {
  const headerKey = Key('header');
  const bodyKey = Key('body');
  const header = Text('Header', key: headerKey);
  const body = SizedBox(key: bodyKey, width: 10, height: 10);
  const title = 'Under Construction';

  /// Pumps [screen] as the home of a [MaterialApp], which supplies the
  /// `MediaQuery`, `Directionality` and `Theme` a [Scaffold] requires.
  Future<void> pumpScreen(WidgetTester tester, PlaceholderScreen screen) {
    return tester.pumpWidget(MaterialApp(home: screen));
  }

  PlaceholderWidget placeholderOf(WidgetTester tester) {
    return tester.widget<PlaceholderWidget>(find.byType(PlaceholderWidget));
  }

  group('PlaceholderScreen', () {
    group('construction', () {
      testWidgets('can be instantiated as a const widget', (tester) async {
        await pumpScreen(tester, const PlaceholderScreen());

        expect(find.byType(PlaceholderScreen), findsOneWidget);
      });

      testWidgets('forwards key to the widget', (tester) async {
        // A runtime key makes this a non-const construction, which records
        // an LCOV hit on the const constructor line.
        final key = UniqueKey();

        await pumpScreen(tester, PlaceholderScreen(key: key));

        expect(find.byKey(key), findsOneWidget);
        expect(tester.widget(find.byKey(key)), isA<PlaceholderScreen>());
      });

      testWidgets('header and body default to null', (tester) async {
        final screen = PlaceholderScreen(key: UniqueKey());

        expect(screen.header, isNull);
        expect(screen.body, isNull);
      });

      testWidgets('exposes the header and body it was given', (tester) async {
        final screen = PlaceholderScreen(
          key: UniqueKey(),
          header: header,
          body: body,
        );

        expect(screen.header, same(header));
        expect(screen.body, same(body));
      });
    });

    group('withString', () {
      testWidgets('builds a Text header from the string', (tester) async {
        final screen = PlaceholderScreen.withString(title);

        expect(
          screen.header,
          isA<Text>().having((text) => text.data, 'data', title),
        );
      });

      testWidgets('styles the header large, bold and purple', (tester) async {
        final screen = PlaceholderScreen.withString(title);

        final style = (screen.header! as Text).style!;

        expect(style.fontSize, 32);
        expect(style.fontWeight, FontWeight.bold);
        expect(style.color, Colors.deepPurpleAccent);
      });

      testWidgets('centers a header that wraps', (tester) async {
        final screen = PlaceholderScreen.withString(title);

        expect((screen.header! as Text).textAlign, TextAlign.center);
      });

      testWidgets('body defaults to null', (tester) async {
        final screen = PlaceholderScreen.withString(title);

        expect(screen.body, isNull);
      });

      testWidgets('passes the body through', (tester) async {
        final screen = PlaceholderScreen.withString(title, body: body);

        expect(screen.body, same(body));
      });

      testWidgets('renders the string and the body', (tester) async {
        await pumpScreen(
          tester,
          PlaceholderScreen.withString(title, body: body),
        );

        expect(find.text(title), findsOneWidget);
        expect(find.byKey(bodyKey), findsOneWidget);
      });
    });

    group('route', () {
      test('is the place holder screen path', () {
        expect(PlaceholderScreen.route, '/place_holder_screen');
      });
    });

    group('build', () {
      testWidgets('uses a PlaceholderWidget as the Scaffold body', (
        tester,
      ) async {
        await pumpScreen(tester, const PlaceholderScreen());

        final scaffold = tester.widget<Scaffold>(
          find.descendant(
            of: find.byType(PlaceholderScreen),
            matching: find.byType(Scaffold),
          ),
        );

        expect(scaffold.body, isA<PlaceholderWidget>());
      });

      testWidgets('passes null header and body by default', (tester) async {
        await pumpScreen(tester, const PlaceholderScreen());

        final placeholder = placeholderOf(tester);

        expect(placeholder.header, isNull);
        expect(placeholder.body, isNull);
      });

      testWidgets('passes header and body to the PlaceholderWidget', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          const PlaceholderScreen(header: header, body: body),
        );

        final placeholder = placeholderOf(tester);

        expect(placeholder.header, same(header));
        expect(placeholder.body, same(body));
        expect(find.byKey(headerKey), findsOneWidget);
        expect(find.byKey(bodyKey), findsOneWidget);
      });
    });
  });
}
