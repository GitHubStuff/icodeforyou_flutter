// packages/ext_widget/test/src/ext_widget_test.dart

import 'package:ext_widget/src/ext_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 50 x 50 tappable stateful child.
///
/// Its [State] identity shows whether an extension preserved the element
/// across a toggle, and [onTap] shows whether pointer events still reach it.
class _Probe extends StatefulWidget {
  const _Probe({this.onTap});

  static const double side = 50;

  final VoidCallback? onTap;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: widget.onTap,
    child: const SizedBox.square(dimension: _Probe.side),
  );
}

/// Loosens the root constraints so the wrapped widget reports its own size.
Widget _loose(Widget child) => Center(child: child);

/// Pins the wrapped widget to the top-left corner at its own size.
Widget _topLeft(Widget child) =>
    Align(alignment: Alignment.topLeft, child: child);

void main() {
  const childKey = Key('test_child');
  // ignore: sized_box_for_whitespace
  final baseWidget = Container(key: childKey, width: 50, height: 50);

  group('ExtWidget.hide', () {
    testWidgets('wraps child in a size-maintaining hidden Visibility when '
        'true', (tester) async {
      await tester.pumpWidget(baseWidget.hide(true));

      final visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isFalse);
      expect(visibility.maintainSize, isTrue);
      expect(visibility.maintainAnimation, isTrue);
      expect(visibility.maintainState, isTrue);
      expect(find.byKey(childKey, skipOffstage: false), findsOneWidget);
    });

    testWidgets('wraps child in a visible Visibility when false', (
      tester,
    ) async {
      await tester.pumpWidget(baseWidget.hide(false));

      final visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isTrue);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('keeps the layout space while hidden', (tester) async {
      await tester.pumpWidget(_loose(baseWidget.hide(true)));

      expect(
        tester.getSize(find.byType(Visibility)),
        const Size(50, 50),
      );
      expect(
        tester.getSize(find.byKey(childKey, skipOffstage: false)),
        const Size(50, 50),
      );
    });

    testWidgets('blocks pointer events while hidden', (tester) async {
      var taps = 0;
      final probe = _Probe(onTap: () => taps++);

      await tester.pumpWidget(_loose(probe.hide(true)));
      await tester.tap(
        find.byType(_Probe, skipOffstage: false),
        warnIfMissed: false,
      );

      expect(taps, 0);
    });

    testWidgets('delivers pointer events while shown', (tester) async {
      var taps = 0;
      final probe = _Probe(onTap: () => taps++);

      await tester.pumpWidget(_loose(probe.hide(false)));
      await tester.tap(find.byType(_Probe));

      expect(taps, 1);
    });

    testWidgets('preserves the child state across the toggle', (tester) async {
      const probe = _Probe();

      await tester.pumpWidget(_loose(probe.hide(false)));
      final shown = tester.state<_ProbeState>(find.byType(_Probe));

      await tester.pumpWidget(_loose(probe.hide(true)));
      final hidden = tester.state<_ProbeState>(
        find.byType(_Probe, skipOffstage: false),
      );

      await tester.pumpWidget(_loose(probe.hide(false)));
      final shownAgain = tester.state<_ProbeState>(find.byType(_Probe));

      expect(hidden, same(shown));
      expect(shownAgain, same(shown));
    });
  });

  group('ExtWidget.remove', () {
    testWidgets('wraps child in a state-maintaining hidden Visibility when '
        'true', (tester) async {
      await tester.pumpWidget(baseWidget.remove(true));

      final visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isFalse);
      expect(visibility.maintainState, isTrue);
      expect(visibility.maintainSize, isFalse);
      expect(find.byKey(childKey), findsNothing);
      expect(find.byKey(childKey, skipOffstage: false), findsOneWidget);
    });

    testWidgets('wraps child in a visible Visibility when false', (
      tester,
    ) async {
      await tester.pumpWidget(baseWidget.remove(false));

      final visibility = tester.widget<Visibility>(find.byType(Visibility));
      expect(visibility.visible, isTrue);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('releases the layout space while removed', (tester) async {
      await tester.pumpWidget(_loose(baseWidget.remove(true)));

      expect(tester.getSize(find.byType(Visibility)), Size.zero);
    });

    testWidgets('keeps the layout space while not removed', (tester) async {
      await tester.pumpWidget(_loose(baseWidget.remove(false)));

      expect(
        tester.getSize(find.byType(Visibility)),
        const Size(50, 50),
      );
    });

    testWidgets('blocks pointer events while removed', (tester) async {
      var taps = 0;
      final probe = _Probe(onTap: () => taps++);

      await tester.pumpWidget(_loose(probe.remove(true)));
      await tester.tap(
        find.byType(_Probe, skipOffstage: false),
        warnIfMissed: false,
      );

      expect(taps, 0);
    });

    testWidgets('preserves the child state across the toggle', (tester) async {
      const probe = _Probe();

      await tester.pumpWidget(_loose(probe.remove(false)));
      final shown = tester.state<_ProbeState>(find.byType(_Probe));

      await tester.pumpWidget(_loose(probe.remove(true)));
      final removed = tester.state<_ProbeState>(
        find.byType(_Probe, skipOffstage: false),
      );

      await tester.pumpWidget(_loose(probe.remove(false)));
      final shownAgain = tester.state<_ProbeState>(find.byType(_Probe));

      expect(removed, same(shown));
      expect(shownAgain, same(shown));
    });
  });

  group('ExtWidget.removeAnimated', () {
    testWidgets('renders AnimatedSize with default arguments', (tester) async {
      await tester.pumpWidget(baseWidget.removeAnimated(false));

      final animatedSizeFinder = find.byType(AnimatedSize);
      expect(animatedSizeFinder, findsOneWidget);

      final animatedSize = tester.widget<AnimatedSize>(animatedSizeFinder);
      expect(animatedSize.duration, const Duration(milliseconds: 300));
      expect(animatedSize.curve, Curves.easeInOut);
      expect(animatedSize.alignment, Alignment.topCenter);
      expect(animatedSize.clipBehavior, Clip.hardEdge);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets(
      'renders a hidden Visibility inside AnimatedSize when shouldRemove is '
      'true',
      (tester) async {
        await tester.pumpWidget(
          baseWidget.removeAnimated(
            true,
            duration: const Duration(seconds: 1),
            curve: Curves.linear,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
          ),
        );

        final animatedSize = tester.widget<AnimatedSize>(
          find.byType(AnimatedSize),
        );
        expect(animatedSize.duration, const Duration(seconds: 1));
        expect(animatedSize.curve, Curves.linear);
        expect(animatedSize.alignment, Alignment.center);
        expect(animatedSize.clipBehavior, Clip.antiAlias);

        expect(animatedSize.child, isA<Visibility>());
        final visibility = animatedSize.child as Visibility;
        expect(visibility.visible, isFalse);
        expect(visibility.maintainState, isTrue);

        expect(find.byKey(childKey), findsNothing);
        expect(find.byKey(childKey, skipOffstage: false), findsOneWidget);
      },
    );

    testWidgets('animates the space closed when shouldRemove flips to true', (
      tester,
    ) async {
      await tester.pumpWidget(_loose(baseWidget.removeAnimated(false)));
      expect(
        tester.getSize(find.byType(AnimatedSize)),
        const Size(50, 50),
      );

      await tester.pumpWidget(_loose(baseWidget.removeAnimated(true)));
      await tester.pump(const Duration(milliseconds: 150));

      final midHeight = tester.getSize(find.byType(AnimatedSize)).height;
      expect(midHeight, greaterThan(0));
      expect(midHeight, lessThan(50));

      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(AnimatedSize)), Size.zero);
    });

    testWidgets('preserves the child state across the toggle', (tester) async {
      const probe = _Probe();

      await tester.pumpWidget(_loose(probe.removeAnimated(false)));
      final shown = tester.state<_ProbeState>(find.byType(_Probe));

      await tester.pumpWidget(_loose(probe.removeAnimated(true)));
      await tester.pumpAndSettle();
      final removed = tester.state<_ProbeState>(
        find.byType(_Probe, skipOffstage: false),
      );

      await tester.pumpWidget(_loose(probe.removeAnimated(false)));
      await tester.pumpAndSettle();
      final shownAgain = tester.state<_ProbeState>(find.byType(_Probe));

      expect(removed, same(shown));
      expect(shownAgain, same(shown));
    });
  });

  group('ExtWidget.squareFit', () {
    const wideKey = Key('wide_child');
    // ignore: sized_box_for_whitespace
    final wideWidget = Container(key: wideKey, width: 200, height: 100);

    testWidgets('wraps in SizedBox.square and FittedBox with defaults', (
      tester,
    ) async {
      await tester.pumpWidget(baseWidget.squareFit(side: 100));

      final sizedBoxFinder = find.byType(SizedBox);
      expect(sizedBoxFinder, findsOneWidget);
      final sizedBox = tester.widget<SizedBox>(sizedBoxFinder);
      expect(sizedBox.width, 100);
      expect(sizedBox.height, 100);

      final fittedBoxFinder = find.byType(FittedBox);
      expect(fittedBoxFinder, findsOneWidget);
      final fittedBox = tester.widget<FittedBox>(fittedBoxFinder);
      expect(fittedBox.fit, BoxFit.contain);
      expect(fittedBox.alignment, Alignment.center);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('passes custom alignment to FittedBox', (tester) async {
      await tester.pumpWidget(
        baseWidget.squareFit(side: 80, alignment: Alignment.bottomRight),
      );

      final fittedBox = tester.widget<FittedBox>(find.byType(FittedBox));
      expect(fittedBox.alignment, Alignment.bottomRight);
    });

    testWidgets('occupies exactly side by side', (tester) async {
      await tester.pumpWidget(_topLeft(wideWidget.squareFit(side: 100)));

      expect(
        tester.getSize(find.byType(FittedBox)),
        const Size(100, 100),
      );
    });

    testWidgets('scales a wide child down without distorting it', (
      tester,
    ) async {
      await tester.pumpWidget(_topLeft(wideWidget.squareFit(side: 100)));

      expect(
        tester.getRect(find.byKey(wideKey)),
        const Rect.fromLTWH(0, 25, 100, 50),
      );
    });

    testWidgets('scales a small child up to fill the box', (tester) async {
      await tester.pumpWidget(_topLeft(baseWidget.squareFit(side: 100)));

      expect(
        tester.getRect(find.byKey(childKey)),
        const Rect.fromLTWH(0, 0, 100, 100),
      );
    });

    testWidgets('positions a non-square child with alignment', (tester) async {
      await tester.pumpWidget(
        _topLeft(
          wideWidget.squareFit(side: 100, alignment: Alignment.bottomCenter),
        ),
      );

      expect(
        tester.getRect(find.byKey(wideKey)),
        const Rect.fromLTWH(0, 50, 100, 50),
      );
    });
  });

  group('ExtWidget.withBackground', () {
    testWidgets('wraps in DecoratedBox with specified background color', (
      tester,
    ) async {
      const color = Color(0xFFFF0000);
      await tester.pumpWidget(baseWidget.withBackground(color));

      final decoratedBoxFinder = find.byType(DecoratedBox);
      expect(decoratedBoxFinder, findsOneWidget);

      final decoratedBox = tester.widget<DecoratedBox>(decoratedBoxFinder);
      expect(decoratedBox.decoration, isA<BoxDecoration>());
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.color, color);
      expect(decoratedBox.position, DecorationPosition.background);
      expect(find.byKey(childKey), findsOneWidget);
    });
  });

  group('ExtWidget.withBorder', () {
    testWidgets('applies default border properties', (tester) async {
      const color = Color(0xFF00FF00);
      await tester.pumpWidget(baseWidget.withBorder(color));

      final decoratedBox = tester.widget<DecoratedBox>(
        find.byType(DecoratedBox),
      );
      final decoration = decoratedBox.decoration as BoxDecoration;

      expect(decoration.border, isA<Border>());
      final border = decoration.border as Border;
      expect(border.top.color, color);
      expect(border.top.width, 1.5);
      expect(border.top.style, BorderStyle.solid);
      expect(decoration.borderRadius, BorderRadius.circular(0));
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('paints the border in front of the child', (tester) async {
      await tester.pumpWidget(
        baseWidget.withBorder(const Color(0xFF00FF00)),
      );

      final decoratedBox = tester.widget<DecoratedBox>(
        find.byType(DecoratedBox),
      );
      expect(decoratedBox.position, DecorationPosition.foreground);
    });

    testWidgets('does not add to the size of the child', (tester) async {
      await tester.pumpWidget(
        _loose(baseWidget.withBorder(const Color(0xFF00FF00), width: 4)),
      );

      expect(
        tester.getSize(find.byType(DecoratedBox)),
        const Size(50, 50),
      );
    });

    testWidgets('applies custom border width, radius, and style', (
      tester,
    ) async {
      const color = Color(0xFF0000FF);
      await tester.pumpWidget(
        baseWidget.withBorder(
          color,
          width: 4,
          radius: 12,
          style: BorderStyle.none,
        ),
      );

      final decoratedBox = tester.widget<DecoratedBox>(
        find.byType(DecoratedBox),
      );
      final decoration = decoratedBox.decoration as BoxDecoration;
      final border = decoration.border as Border;

      expect(border.top.color, color);
      expect(border.top.width, 4.0);
      expect(border.top.style, BorderStyle.none);
      expect(decoration.borderRadius, BorderRadius.circular(12));
    });
  });

  group('ExtWidget.withOpacity', () {
    testWidgets('applies valid opacity', (tester) async {
      await tester.pumpWidget(baseWidget.withOpacity(0.5));

      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 0.5);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('accepts the 0.0 and 1.0 bounds', (tester) async {
      await tester.pumpWidget(baseWidget.withOpacity(0));
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.0);

      await tester.pumpWidget(baseWidget.withOpacity(1));
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1.0);
    });

    test('throws ArgumentError when opacity < 0.0', () {
      expect(
        () => baseWidget.withOpacity(-0.1),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'opacity')
              .having((e) => e.invalidValue, 'invalidValue', -0.1),
        ),
      );
    });

    test('throws ArgumentError when opacity > 1.0', () {
      expect(
        () => baseWidget.withOpacity(1.01),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'opacity')
              .having((e) => e.invalidValue, 'invalidValue', 1.01),
        ),
      );
    });

    test('throws ArgumentError when opacity is NaN', () {
      expect(
        () => baseWidget.withOpacity(double.nan),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'name', 'opacity')
              .having((e) => e.invalidValue, 'invalidValue', isNaN),
        ),
      );
    });
  });

  group('ExtWidget padding extensions', () {
    testWidgets('withPadding defaults all insets to 0.0', (tester) async {
      await tester.pumpWidget(baseWidget.withPadding());

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, EdgeInsets.zero);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('withPadding applies explicit individual insets', (
      tester,
    ) async {
      await tester.pumpWidget(
        baseWidget.withPadding(left: 1, top: 2, right: 3, bottom: 4),
      );

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(
        padding.padding,
        const EdgeInsets.only(left: 1, top: 2, right: 3, bottom: 4),
      );
    });

    testWidgets('withPaddingAll applies uniform insets', (tester) async {
      await tester.pumpWidget(baseWidget.withPaddingAll(16));

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, const EdgeInsets.all(16));
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('withSymmetricPadding defaults to 0.0', (tester) async {
      await tester.pumpWidget(baseWidget.withSymmetricPadding());

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, EdgeInsets.zero);
    });

    testWidgets('withSymmetricPadding applies horizontal and vertical insets', (
      tester,
    ) async {
      await tester.pumpWidget(
        baseWidget.withSymmetricPadding(horizontal: 12, vertical: 8),
      );

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(
        padding.padding,
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      );
    });
  });

  group('ExtWidget wrap extensions', () {
    testWidgets('withWrap defaults color to transparent and insets to 0.0', (
      tester,
    ) async {
      await tester.pumpWidget(baseWidget.withWrap());

      final coloredBox = tester.widget<ColoredBox>(find.byType(ColoredBox));
      expect(coloredBox.color, const Color(0x00000000));

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, EdgeInsets.zero);
      expect(find.byKey(childKey), findsOneWidget);
    });

    testWidgets('withWrap applies custom insets and background color', (
      tester,
    ) async {
      const color = Color(0xFF123456);
      await tester.pumpWidget(
        baseWidget.withWrap(
          left: 5,
          right: 6,
          top: 7,
          bottom: 8,
          color: color,
        ),
      );

      final coloredBox = tester.widget<ColoredBox>(find.byType(ColoredBox));
      expect(coloredBox.color, color);

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(
        padding.padding,
        const EdgeInsets.only(left: 5, top: 7, right: 6, bottom: 8),
      );
    });

    testWidgets(
      'withWrapAll applies uniform insets with default transparent color',
      (tester) async {
        await tester.pumpWidget(baseWidget.withWrapAll(10));

        final coloredBox = tester.widget<ColoredBox>(find.byType(ColoredBox));
        expect(coloredBox.color, const Color(0x00000000));

        final padding = tester.widget<Padding>(find.byType(Padding));
        expect(padding.padding, const EdgeInsets.all(10));
        expect(find.byKey(childKey), findsOneWidget);
      },
    );

    testWidgets('withWrapAll applies uniform insets with specified color', (
      tester,
    ) async {
      const color = Color(0xFFABCDEF);
      await tester.pumpWidget(baseWidget.withWrapAll(14, color: color));

      final coloredBox = tester.widget<ColoredBox>(find.byType(ColoredBox));
      expect(coloredBox.color, color);

      final padding = tester.widget<Padding>(find.byType(Padding));
      expect(padding.padding, const EdgeInsets.all(14));
    });
  });
}
