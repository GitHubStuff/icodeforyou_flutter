// packages/ping_pong_arena/test/src/balls/ball_layer_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/balls/ball_layer.dart' show BallLayer;
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/balls/ping_pong_ball.dart'
    show PingPongBall;
import 'package:ping_pong_arena/src/controllers/ping_pong_controller.dart'
    show PingPongController;
import 'package:ping_pong_arena/src/exit/exit_animation.dart'
    show ExitAnimation;
import 'package:ping_pong_arena/src/exit/fade_exit.dart' show FadeExit;
import 'package:ping_pong_arena/src/exit/leaving_ball.dart' show LeavingBall;
import 'package:ping_pong_arena/src/exit/shrink_exit.dart' show ShrinkExit;
import 'package:ping_pong_arena/src/settings/arena_rules.dart' show ArenaRules;

void main() {
  const frame = Duration(milliseconds: 16);
  const arenaExit = ShrinkExit();
  late PingPongController controller;
  late int builds;

  PingPongController createController() {
    final created = PingPongController(
      rules: const ArenaRules(
        shortestWait: Duration.zero,
        longestWait: Duration.zero,
      ),
    );
    addTearDown(created.dispose);
    created.engine.resize(const Size(400, 400));
    return created;
  }

  setUp(() {
    builds = 0;
    controller = createController();
  });

  PingPongBall ball(
    int id, {
    double radius = 20,
    ExitAnimation? exit,
    VoidCallback? onTap,
    Widget? child,
  }) => PingPongBall(
    id: id,
    radius: radius,
    border: const Color(0xFF000000),
    color: const Color(0xFFFFFFFF),
    exitAnimation: exit,
    onTap: onTap,
    child:
        child ??
        Builder(
          builder: (_) {
            builds++;
            return const SizedBox();
          },
        ),
  );

  Future<void> show(
    WidgetTester tester, {
    PingPongController? other,
    bool reducedMotion = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reducedMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.square(
            dimension: 400,
            child: BallLayer(
              controller: other ?? controller,
              exitAnimation: arenaExit,
            ),
          ),
        ),
      ),
    ),
  );

  /// Lets the engine take one step and shows the result.
  Future<void> step(WidgetTester tester) {
    controller.engine.step(frame);
    return tester.pump();
  }

  Finder ballWith(int id) => find.byWidgetPredicate(
    (widget) => widget is PingPongBall && widget.id == id,
  );

  Offset engineCenter(int id) => controller.engine.inPlay
      .firstWhere((BallState ball) => ball.id == id)
      .center;

  group('BallLayer', () {
    testWidgets('shows only the balls on screen', (tester) async {
      controller
        ..add(ball(1))
        ..add(ball(2))
        ..start();
      await show(tester);
      expect(find.byType(PingPongBall), findsNothing);

      await step(tester);
      expect(ballWith(1), findsOneWidget);
      expect(ballWith(2), findsNothing);
    });

    testWidgets('follows a ball without rebuilding it', (tester) async {
      controller
        ..add(ball(1))
        ..start();
      await show(tester);
      await step(tester);
      final start = tester.getCenter(ballWith(1));

      for (var i = 0; i < 20; i++) {
        await step(tester);
        expect(
          (tester.getCenter(ballWith(1)) - engineCenter(1)).distance,
          lessThan(1e-6),
        );
      }
      expect(tester.getCenter(ballWith(1)), isNot(start));
      expect(builds, 1);
    });

    testWidgets('a ball can be tapped where it is', (tester) async {
      final tapped = <int>[];
      controller
        ..add(ball(1, onTap: () => tapped.add(1)))
        ..start();
      await show(tester);
      for (var i = 0; i < 20; i++) {
        await step(tester);
      }
      await tester.tapAt(engineCenter(1));

      expect(tapped, [1]);
    });

    testWidgets('shows an updated ball at once', (tester) async {
      controller
        ..add(ball(1))
        ..start();
      await show(tester);
      await step(tester);
      controller.update(ball(1, radius: 35, child: const Text('new')));
      await tester.pump();

      expect(find.text('new'), findsOneWidget);
      expect(tester.getSize(ballWith(1)), const Size.square(70));
    });

    group('a leaving ball', () {
      Future<void> showLeaving(
        WidgetTester tester, {
        ExitAnimation? exit,
        bool reducedMotion = false,
      }) async {
        controller
          ..add(ball(1, exit: exit))
          ..start();
        await show(tester, reducedMotion: reducedMotion);
        await step(tester);
        controller
          ..stop()
          ..requeue(1);
        await tester.pump();
      }

      ExitAnimation exit(WidgetTester tester) =>
          tester.widget<LeavingBall>(find.byType(LeavingBall)).exit;

      testWidgets("uses the arena's exit", (tester) async {
        await showLeaving(tester);
        expect(exit(tester), same(arenaExit));
      });

      testWidgets('prefers its own exit', (tester) async {
        const own = ShrinkExit(duration: Duration(seconds: 2));
        await showLeaving(tester, exit: own);
        expect(exit(tester), same(own));
      });

      testWidgets('only fades under reduced motion', (tester) async {
        await showLeaving(tester, exit: arenaExit, reducedMotion: true);
        expect(exit(tester), isA<FadeExit>());
      });

      testWidgets('stays in place until its exit is over', (tester) async {
        await showLeaving(tester);
        final center = controller.engine.leaving.single.center;
        expect(tester.getCenter(find.byType(LeavingBall)), center);

        await tester.pump(arenaExit.duration);
        expect(find.byType(LeavingBall), findsOneWidget);

        await tester.pump(frame);
        await tester.pump();
        expect(find.byType(LeavingBall), findsNothing);
        expect(controller.engine.leaving, isEmpty);
      });
    });

    testWidgets('a widget keeps its state until gone, then starts afresh', (
      tester,
    ) async {
      final created = <Object>[];
      controller
        ..add(ball(1, child: _Clip(onCreated: created.add)))
        ..start();
      await show(tester);
      await step(tester);
      controller.requeue(1);
      await tester.pump();
      expect(find.byType(LeavingBall), findsOneWidget);
      expect(created, hasLength(1));

      controller.engine.ballGone(1);
      controller.engine.step(frame);
      await tester.pump();
      expect(find.byType(LeavingBall), findsNothing);
      expect(ballWith(1), findsOneWidget);
      expect(created, hasLength(2));
    });

    testWidgets('can change to another controller', (tester) async {
      controller
        ..add(ball(1))
        ..start();
      await show(tester);
      await step(tester);

      final other = createController()
        ..add(ball(2))
        ..start();
      other.engine.step(frame);
      await show(tester, other: other);
      expect(ballWith(1), findsNothing);
      expect(ballWith(2), findsOneWidget);

      controller.add(ball(3));
      controller.engine.step(frame);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('stops listening when it is removed', (tester) async {
      controller
        ..add(ball(1))
        ..start();
      await show(tester);
      await tester.pumpWidget(const SizedBox());
      controller.add(ball(2));
      controller.engine.step(frame);

      expect(tester.takeException(), isNull);
    });
  });
}

/// Stands for a widget with a state worth keeping, such as a video clip.
class _Clip extends StatefulWidget {
  const _Clip({required this.onCreated});

  final void Function(Object state) onCreated;

  @override
  State<_Clip> createState() => _ClipState();
}

class _ClipState extends State<_Clip> {
  @override
  void initState() {
    super.initState();
    widget.onCreated(this);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
