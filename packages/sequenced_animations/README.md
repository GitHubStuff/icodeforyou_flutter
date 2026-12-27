<!-- packages/sequenced_animations/README.md -->

# sequenced_animations

Keyframe-style animation widgets. Each one drives a single property of its
child — opacity, scale or rotation — through an ordered list of ranges,
each with its own start value, end value, duration and curve.

## Features

| Type                  | What it is                                                  |
| --------------------- | ----------------------------------------------------------- |
| `AnimationRange`      | one segment: `begin`, `end`, `duration`, `curve`, `onEnd`   |
| `SequencedOpacity`    | fades its child through the ranges                          |
| `SequencedGrow`       | scales its child through the ranges                         |
| `SequencedRotation`   | rotates its child through the ranges                        |
| `RangeSequenceWidget` | the base class, for building a sequenced widget of your own |

- **Self-playing or controlled.** Without a controller a widget plays its
  sequence once. With an `AnimationController` the caller plays, pauses,
  reverses and loops it.
- **Composable.** Several widgets can share one controller and stay in
  step along a single timeline.
- **Callbacks.** `onEnd` fires as each range finishes; `onFinally` fires
  when the whole sequence completes.
- **Rebuild-safe.** A parent rebuild never restarts a sequence.

## Getting started

Add `sequenced_animations` to the `dependencies` of the consuming
package's `pubspec.yaml`, then import the barrel:

```dart
import 'package:sequenced_animations/sequenced_animations.dart';
```

## Usage

### A range

An `AnimationRange` runs from `begin` to `end` over `duration`. What the
values mean depends on the widget that consumes them:

| Widget              | Values are | Examples                                     |
| ------------------- | ---------- | -------------------------------------------- |
| `SequencedOpacity`  | opacity    | `0.0` transparent, `1.0` opaque              |
| `SequencedGrow`     | scale      | `1.0` natural size, `0.5` half, `2.0` double |
| `SequencedRotation` | turns      | `0.25` is 90°, `1.0` one full clockwise turn |

Every `duration` must be greater than `Duration.zero`, and a widget needs
at least one range. `curve` defaults to `Curves.linear`.

### Play once, on its own

Leave out `controller` and the widget plays from the first range to the
last as soon as it is built, then stops.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart';

class PopIn extends StatelessWidget {
  const PopIn({super.key});

  static const _ranges = <AnimationRange>[
    AnimationRange(
      begin: 0,
      end: 1.5,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOut,
    ),
    AnimationRange(
      begin: 1.5,
      end: 1,
      duration: Duration(milliseconds: 200),
      curve: Curves.easeIn,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SequencedGrow(
      ranges: _ranges,
      child: const FlutterLogo(size: 100),
    );
  }
}
```

`SequencedGrow` and `SequencedRotation` also take an `alignment`, the point
the child scales or rotates about; it defaults to `Alignment.center`.

### Callbacks

`onEnd` belongs to a range and fires when forward playback passes the end
of that range. `onFinally` belongs to the widget and fires when the
sequence completes.

```dart
SequencedOpacity(
  ranges: [
    AnimationRange(
      begin: 0,
      end: 1,
      duration: const Duration(milliseconds: 400),
      onEnd: () => debugPrint('faded in'),
    ),
    const AnimationRange(
      begin: 1,
      end: 0.4,
      duration: Duration(milliseconds: 400),
    ),
  ],
  onFinally: () => debugPrint('sequence complete'),
  child: const Text('Hello'),
)
```

`onEnd` does not fire while playing in reverse.

### Drive it with a controller

Pass an `AnimationController` to take over playback. The controller's
`0.0`–`1.0` progress spans the whole sequence, so give it the sequence's
total duration with `RangeSequenceWidget.totalDuration`.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart';

class Pulse extends StatefulWidget {
  const Pulse({super.key});

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  static const _ranges = <AnimationRange>[
    AnimationRange(begin: 1, end: 0.3, duration: Duration(seconds: 1)),
    AnimationRange(begin: 0.3, end: 1, duration: Duration(seconds: 1)),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: RangeSequenceWidget.totalDuration(_ranges),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SequencedOpacity(
          controller: _controller,
          ranges: _ranges,
          child: const FlutterLogo(size: 100),
        ),
        FilledButton(
          onPressed: () => _controller.forward(from: 0),
          child: const Text('Play'),
        ),
      ],
    );
  }
}
```

With a controller the widget never starts on its own. The owner creates and
disposes the controller.

### Several properties on one timeline

Nest the widgets and give them the same controller. Each has its own
ranges; keep their totals equal so they finish together.

```dart
SequencedOpacity(
  controller: controller,
  ranges: fadeRanges,
  child: SequencedRotation(
    controller: controller,
    ranges: rotateRanges,
    child: SequencedGrow(
      controller: controller,
      ranges: growRanges,
      child: const FlutterLogo(size: 120),
    ),
  ),
)
```

### Rebuilding and replaying

- **A rebuild does not restart playback.** Supplying different `ranges` on
  a rebuild re-times the sequence in place and keeps the current position.
- **To replay from the start**, give the widget a new `Key`, or with a
  controller call `forward(from: 0)`.

### Looping

`controller.repeat()` loops a sequence. While looping, the controller never
rests on its end value and never reports completion, so the last range's
`onEnd` and the widget's `onFinally` do not fire.

### A sequenced widget of your own

Extend `RangeSequenceWidget` and `RangeSequenceState`, and apply the
state's `animation` to the child in `build`.

```dart
import 'package:flutter/widgets.dart';
import 'package:sequenced_animations/sequenced_animations.dart';

/// Slides its child horizontally; range values are fractions of its width.
class SequencedSlide extends RangeSequenceWidget {
  const SequencedSlide({
    required super.ranges,
    required super.child,
    super.onFinally,
    super.controller,
    super.key,
  });

  @override
  State<SequencedSlide> createState() => _SequencedSlideState();
}

class _SequencedSlideState extends RangeSequenceState<SequencedSlide> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => FractionalTranslation(
        translation: Offset(animation.value, 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}
```

The base class handles the controller, the sequence, the `onEnd` and
`onFinally` callbacks, and disposal.

## Testing

Run the suite with coverage from `packages/sequenced_animations`:

```sh
flutter test --coverage
```

Golden tests are excluded from that run. See `test/golden/GOLDEN.md`.

## Additional information

- A demo lives in `packages/demo` (`SequencedAnimationsDemo`): a logo
  driven by all three widgets on one controller, with Play, Rewind, Pause
  and Loop.
