// packages/app_navigation/test/src/widgets/carousel_stack_test.dart
import 'package:app_navigation/src/widgets/carousel_stack.dart'
    show CarouselStack;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _duration = Duration(milliseconds: 300);
const _half = Duration(milliseconds: 150);
const double _width = 800;

void main() {
  Future<void> show(
    WidgetTester tester,
    int index, {
    List<int> positions = const [0, 1, 2, 3],
    TextDirection textDirection = TextDirection.ltr,
    bool disableAnimations = false,
  }) {
    return tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Directionality(
          textDirection: textDirection,
          child: CarouselStack(
            index: index,
            positions: positions,
            children: const [_View('0'), _View('1'), _View('2'), _View('3')],
          ),
        ),
      ),
    );
  }

  double left(WidgetTester tester, String name) =>
      tester.getTopLeft(find.byKey(ValueKey(name))).dx;

  testWidgets('shows only the current view at rest', (tester) async {
    await show(tester, 1);

    expect(find.byKey(const ValueKey('1')), findsOneWidget);
    expect(find.byKey(const ValueKey('0')), findsNothing);
    expect(find.byKey(const ValueKey('2')), findsNothing);
  });

  testWidgets('a later view enters from the right', (tester) async {
    await show(tester, 0);
    await show(tester, 1);
    await tester.pump(_half);

    expect(left(tester, '1'), closeTo(_width / 2, 1));
    expect(left(tester, '0'), closeTo(-_width / 2, 1));

    await tester.pumpAndSettle();
    expect(left(tester, '1'), 0);
    expect(find.byKey(const ValueKey('0')), findsNothing);
  });

  testWidgets('an earlier view enters from the left', (tester) async {
    await show(tester, 1);
    await show(tester, 0);
    await tester.pump(_half);

    expect(left(tester, '0'), closeTo(-_width / 2, 1));
    expect(left(tester, '1'), closeTo(_width / 2, 1));
  });

  testWidgets('follows positions, not the order of the children', (
    tester,
  ) async {
    const positions = [3, 2, 1, 0];
    await show(tester, 0, positions: positions);
    await show(tester, 1, positions: positions);
    await tester.pump(_half);

    expect(left(tester, '1'), closeTo(-_width / 2, 1));
  });

  testWidgets('skips the views in between', (tester) async {
    await show(tester, 0);
    await show(tester, 3);
    await tester.pump(_half);

    expect(left(tester, '3'), closeTo(_width / 2, 1));
    expect(find.byKey(const ValueKey('1')), findsNothing);
    expect(find.byKey(const ValueKey('2')), findsNothing);
  });

  testWidgets('goes back without a jump when reversed midway', (tester) async {
    await show(tester, 0);
    await show(tester, 1);
    await tester.pump(_half);
    await show(tester, 0);

    expect(left(tester, '0'), closeTo(-_width / 2, 1));
    await tester.pumpAndSettle();
    expect(left(tester, '0'), 0);
  });

  testWidgets('does not jump when sent elsewhere midway', (tester) async {
    await show(tester, 0);
    await show(tester, 3);
    await tester.pump(_half);
    await show(tester, 2);

    expect(left(tester, '0'), closeTo(-_width / 2, 1));
    expect(left(tester, '3'), closeTo(_width / 2, 1));
    await tester.pumpAndSettle();
    expect(left(tester, '2'), 0);
    expect(find.byKey(const ValueKey('3')), findsNothing);
  });

  testWidgets('keeps the state of hidden views', (tester) async {
    await show(tester, 0);
    final before = tester.state(find.byType(_View).first);
    await show(tester, 2);
    await tester.pumpAndSettle();
    await show(tester, 0);
    await tester.pumpAndSettle();

    expect(tester.state(find.byType(_View).first), same(before));
  });

  testWidgets('is mirrored in right-to-left layouts', (tester) async {
    await show(tester, 0, textDirection: TextDirection.rtl);
    await show(tester, 1, textDirection: TextDirection.rtl);
    await tester.pump(_half);

    expect(left(tester, '1'), closeTo(-_width / 2, 1));
  });

  testWidgets('switches at once with reduced motion', (tester) async {
    await show(tester, 0, disableAnimations: true);
    await show(tester, 1, disableAnimations: true);

    expect(left(tester, '1'), 0);
    expect(find.byKey(const ValueKey('0')), findsNothing);
  });

  testWidgets('takes the default duration', (tester) async {
    await show(tester, 0);
    await show(tester, 1);
    await tester.pump(_duration - const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pump(const Duration(milliseconds: 2));

    expect(tester.hasRunningAnimations, isFalse);
  });
}

final class _View extends StatefulWidget {
  const new(this.name);

  final String name;

  @override
  State<_View> createState() => _ViewState();
}

final class _ViewState extends State<_View> {
  @override
  Widget build(BuildContext context) =>
      SizedBox.expand(key: ValueKey(widget.name));
}
