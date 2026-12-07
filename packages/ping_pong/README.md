<!-- packages/ping_pong/README.md -->

# ping_pong

A Flutter widget that bounces circular balls around its own bounds. Balls
appear one at a time, reflect off the edges and off each other, and take
turns on screen when they cannot all fit at once.

## Features

- **`PingPong`:** the arena. Give it a list of balls and a controller; it
  sizes itself to its parent and runs the simulation inside those bounds.
- **`PingPongBall`:** a circular ball that clips any child widget to a circle
  and frames it with a border. Each ball can have its own speed, tap handler
  and exit animation.
- **`PingPongController`:** start, pause and reset the simulation, and read
  how many balls are on screen or still waiting.
- **Staggered spawning.** Balls appear in list order, one per
  `spawnInterval`, each at a random position that overlaps no other ball.
- **Recycling.** When a ball cannot find room, the oldest ball on screen
  shrinks away and goes to the back of the queue, so every ball in the list
  is eventually shown.
- **Haptics and callbacks.** `onSpawned` and `onEvicted` report each event,
  and a haptic fires on every eviction.
- **Reduced motion.** When the platform asks for reduced motion, every ball
  that fits is placed at once and nothing moves.
- **`BallCaption`:** an optional overlay that lays out up to three widgets
  (header, banner, footer) inside a circle.

## Getting started

This is a workspace package (`publish_to: none`, `resolution: workspace`), so
it is consumed from inside the monorepo rather than from pub.dev.

Add `ping_pong` to the `dependencies` of the consuming package's
`pubspec.yaml`, then import the library:

```dart
import 'package:ping_pong/ping_pong.dart';
```

The library itself uses:

- `flutter`
- `equatable`
- `haptic_intensity` (workspace package: the eviction haptic)

`PingPong` takes its size from its parent, so place it where it gets bounded
constraints, for example inside a `SizedBox` or an `Expanded`.

## Usage

### A basic arena

Create the controller, hand it to the widget, and call `start`. Nothing moves
until you do. You own the controller, so dispose it when you are done.

```dart
class BouncingLogos extends StatefulWidget {
  const BouncingLogos({super.key});

  @override
  State<BouncingLogos> createState() => _BouncingLogosState();
}

class _BouncingLogosState extends State<BouncingLogos> {
  final _controller = PingPongController();

  @override
  void initState() {
    super.initState();
    _controller.start();
  }

  @override
  void dispose() {
    _controller
      ..pause()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PingPong(
      controller: _controller,
      pingpongBall: const [
        PingPongBall(
          radius: 24,
          border: Colors.black,
          child: FlutterLogo(),
        ),
        PingPongBall(
          radius: 32,
          border: Colors.blue,
          speed: 200,
          child: FlutterLogo(),
        ),
      ],
    );
  }
}
```

Pause the controller before disposing it, as above, so the widget's ticker
stops first.

### Controlling the simulation

```dart
_controller.start(); // begin, or resume after a pause
_controller.pause(); // freeze every ball where it is
_controller.reset(); // clear the arena and spawn again from the first ball

_controller.isRunning;      // whether the simulation is advancing
_controller.displayedCount; // balls on screen now
_controller.queuedCount;    // balls waiting to spawn
_controller.allSpawned;     // whether no ball is left waiting
```

`PingPongController` is a `ChangeNotifier`, so you can listen to it to
rebuild your own controls. It notifies on every frame while balls are moving.

### Reacting to spawns, evictions and taps

```dart
PingPong(
  controller: _controller,
  pingpongBall: [
    PingPongBall(
      radius: 24,
      border: Colors.black,
      onTap: () => debugPrint('tapped'),
      child: const FlutterLogo(),
    ),
  ],
  haptic: HapticIntensity.light,
  onSpawned: (index) => debugPrint('ball $index appeared'),
  onEvicted: (index) => debugPrint('ball $index made room'),
);
```

Both callbacks receive the ball's index in your list. `onEvicted` is called
as the ball starts to shrink away. `HapticIntensity` comes from the
`haptic_intensity` package; use `HapticIntensity.none` for no haptic.

### Captions inside a ball

`BallCaption` splits a circle into three horizontal bands and scales each
child down to fit the width of the circle at that height. It ignores
pointers, so taps reach the ball underneath.

```dart
const radius = 40.0;

PingPongBall(
  radius: radius,
  border: Colors.black,
  child: Stack(
    children: [
      const ColoredBox(color: Colors.amber, child: SizedBox.expand()),
      BallCaption(
        diameter: radius * 2,
        header: const Text('Since'),
        banner: const Text('12:34'),
        footer: const Text('today'),
      ),
    ],
  ),
);
```

### `PingPong` parameters

| Parameter       | Type                 | Required | Default                   | Purpose                                                         |
| --------------- | -------------------- | -------- | ------------------------- | --------------------------------------------------------------- |
| `controller`    | `PingPongController` | yes      |                           | Drives the simulation. Owned by the caller.                     |
| `pingpongBall`  | `List<PingPongBall>` | yes      |                           | The balls, in spawn order.                                      |
| `speed`         | `double`             | no       | `120`                     | Speed in logical pixels per second for balls without their own. |
| `spawnInterval` | `Duration`           | no       | one second                | Time between one ball appearing and the next.                   |
| `retryCap`      | `int`                | no       | `25`                      | Random positions tried per spawn before waiting an interval.    |
| `haptic`        | `HapticIntensity`    | no       | `HapticIntensity.primary` | Haptic fired on each eviction.                                  |
| `emptyMessage`  | `String`             | no       | `'No Ping Pong balls'`    | Text shown in place of the arena when the list is empty.        |
| `recycle`       | `bool`               | no       | `true`                    | Whether a ball that cannot spawn evicts the oldest ball.        |
| `onSpawned`     | `ValueChanged<int>?` | no       | `null`                    | Called with the index of each ball as it appears.               |
| `onEvicted`     | `ValueChanged<int>?` | no       | `null`                    | Called with the index of each ball as its eviction begins.      |

`speed` must not be negative and `retryCap` must be at least 1.

### `PingPongBall` parameters

| Parameter       | Type            | Required | Default         | Purpose                                              |
| --------------- | --------------- | -------- | --------------- | ---------------------------------------------------- |
| `radius`        | `double`        | yes      |                 | Radius in logical pixels; also the collision circle. |
| `child`         | `Widget`        | yes      |                 | Content, clipped to the circle.                      |
| `border`        | `Color`         | yes      |                 | Colour of the 2 px circular border.                  |
| `speed`         | `double?`       | no       | `null`          | Overrides the arena's `speed` for this ball.         |
| `onTap`         | `VoidCallback?` | no       | `null`          | Makes the ball tappable.                             |
| `exitDuration`  | `Duration`      | no       | 500 ms          | How long the ball takes to shrink away when evicted. |
| `evictionCurve` | `Curve`         | no       | `Curves.easeIn` | Curve of the shrink.                                 |

`radius` must be positive, `speed` must not be negative, and `exitDuration`
must be between zero and two seconds. Zero removes the ball instantly.

### How the arena behaves

- **Restarts.** A resize or rotation, a change to the ball list, or a change
  to the platform's reduced-motion setting clears the arena and restarts the
  spawn sequence. The restart takes effect at the end of the frame that
  detects the change.
- **Restyling without a restart.** Replacing balls with ones of the same
  radius and speed (a new child, border or tap handler) swaps them in place.
- **An empty list.** The controller is cleared, nothing spawns, no callback
  or haptic fires, and `emptyMessage` is shown. `allSpawned` is `true`.
  Giving the widget balls again restarts the spawn sequence.
- **Recycling off.** A ball that cannot find room waits and tries again at
  the next interval; nothing is evicted.
- **Reduced motion.** Every ball that fits is placed at once, nothing moves,
  and nothing is recycled.
- **A ball that can never fit.** If a ball's diameter exceeds the arena's
  width or height, a `BallTooLargeError` is thrown when the arena is laid
  out. It carries the ball's `index`, its `radius` and the arena `bounds`.
- **Your list is never changed.** The widget keeps its own copy, so changing
  your list afterwards has no effect until you rebuild with it.

## Additional information

### Package layout

| File                                | Contents                                    | Exported |
| ----------------------------------- | ------------------------------------------- | -------- |
| `lib/ping_pong.dart`                | Public library                              |          |
| `lib/src/ping_pong.dart`            | `PingPong`                                  | yes      |
| `lib/src/ping_pong_ball.dart`       | `PingPongBall`                              | yes      |
| `lib/src/ping_pong_controller.dart` | `PingPongController`                        | yes      |
| `lib/src/ball_caption.dart`         | `BallCaption`                               | yes      |
| `lib/src/ball_too_large_error.dart` | `BallTooLargeError`                         | yes      |
| `lib/src/ping_physics.dart`         | `PingPhysics`: spawn, move, bounce, collide | no       |
| `lib/src/arena_config.dart`         | `ArenaConfig`                               | no       |
| `lib/src/ball_spec.dart`            | `BallSpec`                                  | no       |
| `lib/src/ball_state.dart`           | `BallState`                                 | no       |

The controller owns no clock. The widget feeds it elapsed time on every
frame, which keeps the simulation deterministic: tests pass a seeded or
scripted `Random` to `PingPongController` and step time by hand.

### Tests

Test suites live in `test/src/` and are named `*_suite.dart`, not
`*_test.dart`. Each one is registered in `test/ping_pong_test.dart`, which is
the only test entry point. This keeps the whole package in a single test
process for the workspace coverage scripts; see `test/src/_critical_note.md`.

Run them from this package's folder:

```sh
flutter test
```

### Linting

The package uses the workspace lint set, `icodeforyou_lints`.

### License

See `LICENSE`.
