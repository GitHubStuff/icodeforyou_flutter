// packages/ping_pong_arena/test/src/ping_pong_arena_test.dart

import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:ping_pong_arena/ping_pong_arena.dart';
import 'package:ping_pong_arena/src/balls/ball_state.dart' show BallState;
import 'package:ping_pong_arena/src/exit/leaving_ball.dart' show LeavingBall;
import 'package:ping_pong_arena/src/physics/ping_physics.dart' show PingPhysics;
import 'package:ping_pong_arena/src/toasts/arena_toast.dart' show ArenaToast;

const _frame = Duration(milliseconds: 16);

void main() {
  late PingPongController controller;
  late List<String> played;

  PingPongController createController({ArenaRules rules = const ArenaRules()}) {
    final created = PingPongController(rules: rules);
    addTearDown(created.dispose);
    return created;
  }

  setUp(() {
    controller = createController();
    played = [];
  });

  PingPongBall ball(
    int id, {
    double radius = 20,
    double? speed,
    int? limit,
    HapticIntensity haptic = HapticIntensity.none,
    VoidCallback? onTap,
    ArenaSound? exitSound,
    Widget child = const SizedBox(),
  }) => PingPongBall(
    id: id,
    radius: radius,
    speed: speed,
    collisionLimit: limit,
    border: const Color(0xFF000000),
    color: const Color(0xFFFFFFFF),
    haptic: haptic,
    onTap: onTap,
    exitSound: exitSound,
    child: child,
  );

  Widget screen(Widget arena, {Size size = const Size(400, 400)}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(size: size, child: arena),
        ),
      );

  /// Shows an arena and lets it start.
  Future<void> show(
    WidgetTester tester, {
    ArenaFeedback feedback = const ArenaFeedback(),
    Size size = const Size(400, 400),
    void Function(int id)? onBallTooBig,
  }) async {
    await tester.pumpWidget(
      screen(
        PingPongArena(
          controller: controller,
          feedback: feedback,
          onBallTooBig: onBallTooBig,
        ),
        size: size,
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> run(WidgetTester tester, Duration time) async {
    for (var t = Duration.zero; t < time; t += _frame) {
      await tester.pump(_frame);
    }
  }

  List<int> onScreen() => [
    for (final BallState(:id) in controller.engine.inPlay) id,
  ];

  group('start', () {
    testWidgets('happens by itself and brings in the first ball', (
      tester,
    ) async {
      controller.add(ball(1));
      await show(tester);

      expect(controller.isRunning, isTrue);
      expect(find.byType(PingPongBall), findsOneWidget);
    });

    testWidgets('waits for the app without autoStart', (tester) async {
      controller.add(ball(1));
      await tester.pumpWidget(
        screen(PingPongArena(controller: controller, autoStart: false)),
      );
      await run(tester, const Duration(seconds: 1));
      expect(controller.hasStarted, isFalse);

      controller.start();
      await tester.pump();
      await tester.pump();
      expect(onScreen(), [1]);
    });

    testWidgets('may rebuild a widget that listens elsewhere', (tester) async {
      controller.add(ball(1));
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              ListenableBuilder(
                listenable: controller,
                builder: (_, _) => Text(controller.isRunning ? 'on' : 'off'),
              ),
              Expanded(child: PingPongArena(controller: controller)),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(find.text('on'), findsOneWidget);
    });

    testWidgets('never overrides a stop, not even on a new screen', (
      tester,
    ) async {
      controller.add(ball(1, speed: 100));
      await show(tester);
      controller.stop();
      final frozen = controller.engine.inPlay.single;
      await tester.pumpWidget(const SizedBox());
      await show(tester);
      await run(tester, const Duration(seconds: 1));

      expect(controller.isRunning, isFalse);
      expect(controller.engine.inPlay.single, frozen);
      expect(find.byType(PingPongBall), findsOneWidget);
    });
  });

  group('time', () {
    testWidgets('stops and resumes with the controller', (tester) async {
      controller.add(ball(1, speed: 100));
      await show(tester);
      controller.stop();
      final frozen = controller.engine.inPlay.single;
      await run(tester, const Duration(seconds: 1));
      expect(controller.engine.inPlay.single, frozen);

      controller.resume();
      await run(tester, _frame * 3);
      expect(controller.engine.inPlay.single, isNot(frozen));
    });

    testWidgets('pauses while the arena cannot be seen', (tester) async {
      controller.add(ball(1, speed: 100));
      Widget covered({required bool isCovered}) => TickerMode(
        enabled: !isCovered,
        child: screen(PingPongArena(controller: controller)),
      );
      await tester.pumpWidget(covered(isCovered: false));
      await tester.pump();
      await tester.pump();
      final before = controller.engine.inPlay.single;

      await tester.pumpWidget(covered(isCovered: true));
      await run(tester, const Duration(seconds: 2));
      expect(controller.engine.inPlay.single, before);

      await tester.pumpWidget(covered(isCovered: false));
      await tester.pump();
      final after = controller.engine.inPlay.single;
      expect(
        (after.center - before.center).distance,
        lessThanOrEqualTo(100 * 0.05 + 1e-6),
        reason: 'no jump ahead',
      );
    });
  });

  group('toast', () {
    const message = PingPongArena.defaultEmptyMessage;

    testWidgets('tells that there are no balls', (tester) async {
      await show(tester);
      await run(tester, ArenaToast.delay + _frame);

      expect(message, 'No Ping Pong Balls');
      expect(find.text(message), findsOneWidget);
    });

    testWidgets('goes away at once when a ball is added', (tester) async {
      await show(tester);
      await run(tester, ArenaToast.delay + _frame);
      controller.add(ball(1));
      await tester.pump();
      expect(find.text(message), findsNothing);

      await tester.pump();
      expect(onScreen(), [1]);
    });

    testWidgets('stays away while the arena is not running', (tester) async {
      await tester.pumpWidget(
        screen(PingPongArena(controller: controller, autoStart: false)),
      );
      await run(tester, ArenaToast.delay * 2);

      expect(find.text(message), findsNothing);
    });

    testWidgets('can have another text', (tester) async {
      await tester.pumpWidget(
        screen(
          PingPongArena(controller: controller, emptyMessage: 'Keine Bälle'),
        ),
      );
      await tester.pump();
      await run(tester, ArenaToast.delay + _frame);

      expect(find.text('Keine Bälle'), findsOneWidget);
    });
  });

  group('sounds', () {
    ArenaSound sound(String name) => _Sound(() => played.add(name));

    /// Two balls that must keep hitting each other in a narrow arena.
    Future<void> showHits(WidgetTester tester, ArenaFeedback feedback) async {
      controller = createController(
        rules: const ArenaRules(
          shortestWait: Duration.zero,
          longestWait: Duration.zero,
          speed: 200,
          // Enough to find even the smallest gap beside the first ball.
          spotTries: 100000,
        ),
      );
      controller
        ..add(ball(1))
        ..add(ball(2));
      await show(tester, feedback: feedback, size: const Size(120, 40));
      await run(tester, const Duration(seconds: 10));
      expect(onScreen(), hasLength(2));
    }

    testWidgets('the collide sound plays when balls hit', (tester) async {
      await showHits(tester, ArenaFeedback(collideSound: sound('tick')));

      expect(played, isNotEmpty);
      expect(played.toSet(), {'tick'});
    });

    testWidgets('the collide sound can be off', (tester) async {
      await showHits(
        tester,
        ArenaFeedback(collideSound: sound('tick'), collideSoundOn: false),
      );

      expect(played, isEmpty);
    });

    testWidgets("a leaving ball's own sound plays once", (tester) async {
      controller.add(ball(1, exitSound: sound('pop')));
      await show(tester);
      controller.requeue(1);
      expect(played, ['pop']);

      await run(tester, const Duration(milliseconds: 600));
      expect(find.byType(LeavingBall), findsNothing);
      expect(played, ['pop']);
    });

    testWidgets('the exit sounds can be off', (tester) async {
      controller.add(ball(1, exitSound: sound('pop')));
      await show(tester, feedback: const ArenaFeedback(exitSoundOn: false));
      controller.requeue(1);

      expect(played, isEmpty);
    });
  });

  group('haptics', () {
    Future<int> tapWith(WidgetTester tester, {required bool hapticsOn}) async {
      var haptics = 0;
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics++;
          return null;
        });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      var taps = 0;
      controller.add(
        ball(1, haptic: HapticIntensity.light, onTap: () => taps++),
      );
      await show(tester, feedback: ArenaFeedback(hapticsOn: hapticsOn));
      await tester.tap(find.byType(PingPongBall));
      expect(taps, 1);
      return haptics;
    }

    testWidgets('fire on a tap', (tester) async {
      expect(await tapWith(tester, hapticsOn: true), 1);
    });

    testWidgets('can be off for the whole arena', (tester) async {
      expect(await tapWith(tester, hapticsOn: false), 0);
    });
  });

  testWidgets('switching sounds and haptics never touches a ball', (
    tester,
  ) async {
    const size = Size(400, 400);
    const physics = PingPhysics();
    var builds = 0;
    controller.add(
      ball(
        1,
        speed: 150,
        child: Builder(
          builder: (_) {
            builds++;
            return const SizedBox();
          },
        ),
      ),
    );
    await show(tester);

    for (var i = 0; i < 300; i++) {
      final before = controller.engine.inPlay.single;
      final shown = tester.getRect(find.byType(PingPongBall));
      await tester.pumpWidget(
        screen(
          PingPongArena(
            controller: controller,
            feedback: ArenaFeedback(
              hapticsOn: i.isEven,
              collideSoundOn: i % 3 == 0,
              exitSoundOn: i % 5 == 0,
            ),
          ),
        ),
      );
      expect(controller.engine.inPlay.single, before);
      expect(tester.getRect(find.byType(PingPongBall)), shown);

      await tester.pump(_frame);
      final moved = physics.move(before, _frame);
      final expected = physics.reflectOffWalls(moved, size).ball;
      expect(controller.engine.inPlay.single, expected);
    }
    expect(builds, 1);
  });

  group('exits', () {
    testWidgets('a ball at its limit leaves and later returns', (tester) async {
      // Longer than the exit, so that the ball cannot come back, hit a wall
      // and leave again before the test looks.
      const wait = Duration(seconds: 2);
      controller = createController(
        rules: const ArenaRules(shortestWait: wait, longestWait: wait),
      );
      controller.add(ball(1, speed: 2000, limit: 1));
      await show(tester);
      await run(tester, const Duration(milliseconds: 320));
      expect(find.byType(LeavingBall), findsOneWidget);

      await run(tester, const Duration(milliseconds: 600));
      expect(find.byType(LeavingBall), findsNothing);

      // Look often, as it soon hits a wall again.
      var hasReturned = false;
      for (var i = 0; i < 120 && !hasReturned; i++) {
        await tester.pump(_frame);
        hasReturned = onScreen().isNotEmpty;
      }
      expect(hasReturned, isTrue);
    });

    testWidgets('an exit finishes while the arena is stopped', (tester) async {
      controller.add(ball(1));
      await show(tester);
      controller
        ..requeue(1)
        ..stop();
      await tester.pump();
      expect(find.byType(LeavingBall), findsOneWidget);

      await run(tester, const Duration(milliseconds: 600));
      expect(find.byType(LeavingBall), findsNothing);
    });
  });

  group('size', () {
    testWidgets('keeps the balls inside while it changes', (tester) async {
      controller.add(ball(1, speed: 100));
      await show(tester);
      for (var width = 400.0; width >= 60; width -= 20) {
        await tester.pumpWidget(
          screen(
            PingPongArena(controller: controller),
            size: Size(width, width),
          ),
        );
        final arena = tester.getRect(find.byType(PingPongArena));
        final shown = tester.getRect(find.byType(PingPongBall));
        expect(shown.right, lessThanOrEqualTo(arena.right + 1e-6));
        expect(shown.bottom, lessThanOrEqualTo(arena.bottom + 1e-6));
      }
    });

    testWidgets('a ball that is too big is reported once', (tester) async {
      final tooBig = <int>[];
      controller
        ..add(ball(1, radius: 300))
        ..add(ball(2));
      await show(tester, onBallTooBig: tooBig.add);
      await run(tester, const Duration(seconds: 1));

      expect(tooBig, [1]);
      expect(onScreen(), [2]);
    });

    testWidgets('a ball that is too big needs no listener', (tester) async {
      controller.add(ball(1, radius: 300));
      await show(tester);

      expect(tester.takeException(), isNull);
      expect(onScreen(), isEmpty);
    });

    testWidgets('must be limited, and the error says so', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            child: PingPongArena(controller: controller),
          ),
        ),
      );
      final error = tester.takeException();

      expect(error, isFlutterError);
      expect('$error', contains('needs a limited width and height'));
      expect('$error', contains('Expanded'));
    });

    testWidgets('nothing is drawn outside it', (tester) async {
      await show(tester);

      expect(
        find.descendant(
          of: find.byType(PingPongArena),
          matching: find.byType(ClipRect),
        ),
        findsOneWidget,
      );
    });
  });

  group('controller', () {
    testWidgets('can be changed for another', (tester) async {
      final first = controller..add(ball(1));
      await show(tester);
      controller = createController()..add(ball(2));
      await show(tester);

      expect(controller.isRunning, isTrue);
      expect(onScreen(), [2]);
      expect(first.engine.onBallsHit, isNull);
      expect(first.engine.onBallLeaving, isNull);
      expect(first.engine.onBallTooBig, isNull);
      final before = first.engine.inPlay.single;
      await run(tester, _frame * 5);
      expect(first.engine.inPlay.single, before);
    });

    testWidgets('keeps working when a new arena takes over', (tester) async {
      controller.add(ball(1, exitSound: _Sound(() => played.add('pop'))));
      await show(tester);
      await tester.pumpWidget(
        screen(PingPongArena(key: UniqueKey(), controller: controller)),
      );
      await run(tester, _frame * 3);
      controller.requeue(1);
      await run(tester, const Duration(milliseconds: 600));

      expect(played, ['pop']);
      expect(find.byType(LeavingBall), findsNothing);
    });
  });
}

class _Sound implements ArenaSound {
  const new(this._onPlay);

  final VoidCallback _onPlay;

  @override
  void play() => _onPlay();
}
