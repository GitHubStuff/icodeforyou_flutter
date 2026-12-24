// packages/place_holder_widget/test/src/place_holder_widget_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gap/gap.dart' show Gap;
import 'package:place_holder_widget/place_holder_widget.dart'
    show PlaceholderWidget;

void main() {
  const placeholderAsset = 'assets/placeholder512x512.png';
  const placeholderPackage = 'place_holder_widget';
  const decodeSize = 256;
  const headerGap = 8;
  const horizontalPadding = 8.0;

  const headerKey = Key('header');
  const bodyKey = Key('body');
  const header = Text('Header', key: headerKey);
  const body = SizedBox(key: bodyKey, width: 10, height: 10);

  /// Pumps [widget] inside a minimal, Material-free tree so the test
  /// exercises only what `PlaceholderWidget` itself depends on.
  Future<void> pumpPlaceholder(WidgetTester tester, Widget widget) {
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: widget,
      ),
    );
  }

  Finder inPlaceholder(Finder matching) {
    return find.descendant(
      of: find.byType(PlaceholderWidget),
      matching: matching,
    );
  }

  group('PlaceholderWidget', () {
    group('construction', () {
      testWidgets('can be instantiated as a const widget', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget());

        expect(find.byType(PlaceholderWidget), findsOneWidget);
      });

      testWidgets('forwards key to the widget', (tester) async {
        // A runtime key makes this a non-const construction, which records
        // an LCOV hit on the const constructor line.
        final key = UniqueKey();

        await pumpPlaceholder(tester, PlaceholderWidget(key: key));

        expect(find.byKey(key), findsOneWidget);
        expect(tester.widget(find.byKey(key)), isA<PlaceholderWidget>());
      });

      testWidgets('header and body default to null', (tester) async {
        final widget = PlaceholderWidget(key: UniqueKey());

        expect(widget.header, isNull);
        expect(widget.body, isNull);
      });

      testWidgets('exposes the header and body it was given', (tester) async {
        final widget = PlaceholderWidget(
          key: UniqueKey(),
          header: header,
          body: body,
        );

        expect(widget.header, same(header));
        expect(widget.body, same(body));
      });
    });

    group('layout', () {
      testWidgets('centers its content in the parent', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget());

        final center = inPlaceholder(find.byType(Center));
        expect(center, findsOneWidget);
        expect(
          find.descendant(of: center, matching: find.byType(Image)),
          findsOneWidget,
        );
      });

      testWidgets('insets its content horizontally by 8', (tester) async {
        const surface = Size(800, 600);
        await tester.binding.setSurfaceSize(surface);
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await pumpPlaceholder(
          tester,
          const PlaceholderWidget(body: SizedBox.expand(key: bodyKey)),
        );

        expect(
          tester.getRect(find.byKey(bodyKey)),
          Rect.fromLTRB(
            horizontalPadding,
            0,
            surface.width - horizontalPadding,
            surface.height,
          ),
        );
      });
    });

    group('without a header', () {
      testWidgets('renders only the placeholder image', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget());

        expect(inPlaceholder(find.byType(Image)), findsOneWidget);
        expect(inPlaceholder(find.byType(Column)), findsNothing);
        expect(inPlaceholder(find.byType(Gap)), findsNothing);
      });

      testWidgets('renders the body instead of the image', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget(body: body));

        expect(inPlaceholder(find.byKey(bodyKey)), findsOneWidget);
        expect(inPlaceholder(find.byType(Image)), findsNothing);
        expect(inPlaceholder(find.byType(Column)), findsNothing);
        expect(inPlaceholder(find.byType(Gap)), findsNothing);
      });
    });

    group('with a header', () {
      testWidgets('stacks header, gap and image in a column', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget(header: header));

        final column = tester.widget<Column>(
          inPlaceholder(find.byType(Column)),
        );

        expect(column.children, hasLength(3));
        expect(column.children[0], same(header));
        expect(
          column.children[1],
          isA<Gap>().having(
            (gap) => gap.mainAxisExtent,
            'mainAxisExtent',
            headerGap,
          ),
        );
        expect(
          column.children[2],
          isA<Flexible>().having((it) => it.child, 'child', isA<Image>()),
        );
      });

      testWidgets('stacks header, gap and body in a column', (tester) async {
        await pumpPlaceholder(
          tester,
          const PlaceholderWidget(header: header, body: body),
        );

        final column = tester.widget<Column>(
          inPlaceholder(find.byType(Column)),
        );

        expect(column.children, hasLength(3));
        expect(column.children[0], same(header));
        expect(column.children[1], isA<Gap>());
        expect(
          column.children[2],
          isA<Flexible>().having((it) => it.child, 'child', same(body)),
        );
        expect(inPlaceholder(find.byType(Image)), findsNothing);
      });

      testWidgets('shrinks the content to the height the header leaves', (
        tester,
      ) async {
        const surface = Size(200, 100);
        await tester.binding.setSurfaceSize(surface);
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await pumpPlaceholder(
          tester,
          const PlaceholderWidget(
            header: SizedBox(key: headerKey, height: 20),
            body: SizedBox(key: bodyKey, height: 256),
          ),
        );

        // An overflowing column would report an exception.
        expect(tester.takeException(), isNull);
        expect(tester.getRect(find.byKey(headerKey)).top, 0);
        expect(tester.getRect(find.byKey(bodyKey)).bottom, surface.height);
      });

      testWidgets('lays out inside a parent of unbounded height', (
        tester,
      ) async {
        await pumpPlaceholder(
          tester,
          const SingleChildScrollView(
            child: PlaceholderWidget(header: header, body: body),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byKey(bodyKey), findsOneWidget);
      });

      testWidgets('centers the column on both axes', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget(header: header));

        final column = tester.widget<Column>(
          inPlaceholder(find.byType(Column)),
        );

        expect(column.mainAxisAlignment, MainAxisAlignment.center);
        expect(column.crossAxisAlignment, CrossAxisAlignment.center);
      });

      testWidgets('renders the header above the content', (tester) async {
        await pumpPlaceholder(
          tester,
          const PlaceholderWidget(header: header, body: body),
        );

        final headerRect = tester.getRect(find.byKey(headerKey));
        final bodyRect = tester.getRect(find.byKey(bodyKey));

        expect(bodyRect.top - headerRect.bottom, headerGap);
      });
    });

    group('placeholder image', () {
      testWidgets('scales with BoxFit.contain', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget());

        final image = tester.widget<Image>(find.byType(Image));

        expect(image.fit, BoxFit.contain);
      });

      testWidgets('loads the bundled placeholder asset', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget());

        final image = tester.widget<Image>(find.byType(Image));
        final provider = image.image;

        // cacheWidth / cacheHeight wrap the AssetImage in a ResizeImage.
        expect(provider, isA<ResizeImage>());
        final resize = provider as ResizeImage;
        expect(resize.imageProvider, isA<AssetImage>());

        final asset = resize.imageProvider as AssetImage;
        expect(asset.assetName, placeholderAsset);

        // The asset ships inside this package, so it must be resolved
        // through the package-qualified key or consuming apps cannot find it.
        expect(asset.package, placeholderPackage);
        expect(asset.keyName, 'packages/$placeholderPackage/$placeholderAsset');
      });

      testWidgets('caps the decode size at 256x256 pixels', (tester) async {
        await pumpPlaceholder(tester, const PlaceholderWidget());

        final image = tester.widget<Image>(find.byType(Image));
        final resize = image.image as ResizeImage;

        expect(resize.width, decodeSize);
        expect(resize.height, decodeSize);
      });
    });
  });
}
