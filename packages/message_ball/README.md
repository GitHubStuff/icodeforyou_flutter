<!-- packages/message_ball/README.md -->

# message_ball

A solid, tappable circle that shows three centered lines of content.

## Getting started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  message_ball:
```

Then import it:

```dart
import 'package:message_ball/message_ball.dart';
```

## Usage

```dart
MessageBall(
  topLine: const Text('You have'),
  middleLine: const Text('12'),
  bottomLine: const Text('messages'),
  color: Colors.indigo,
  radius: 80,
  haptic: .light,
  onTap: openMessages,
)
```

| Parameter    | Type              | Default  | Purpose                              |
| ------------ | ----------------- | -------- | ------------------------------------ |
| `topLine`    | `Widget`          | required | Content of the top band              |
| `middleLine` | `Widget`          | required | Content of the middle band           |
| `bottomLine` | `Widget`          | required | Content of the bottom band           |
| `color`      | `Color`           | required | Fill of the ball                     |
| `radius`     | `double`          | required | Center to edge; greater than zero    |
| `haptic`     | `HapticIntensity` | `.none`  | Feedback fired just before `onTap`   |
| `onTap`      | `VoidCallback?`   | `null`   | Called on a tap inside the circle    |

## Layout

Each line is centered in its own band. The maximum width is the width of the
circle at the narrowest edge of the band, so a line never crosses the edge of
the ball.

| Line         | Band from the top | Maximum width (of the diameter) |
| ------------ | ----------------- | ------------------------------- |
| `topLine`    | 20% - 30%         | 80%                             |
| `middleLine` | 40% - 60%         | 98%                             |
| `bottomLine` | 65% - 75%         | 86.6%                           |

- A line keeps its natural size and is scaled down, never up, when it does
  not fit its band.
- A `Text` stays on one line; it shrinks instead of wrapping.
- A widget that expands to fill its parent must be given a size of its own.
- The caller styles the lines. `MessageBall` sets no text color.
- A parent that forces a size on its children overrides `radius`. Wrap the
  ball in a `Center` or an `Align` there.

## Tapping

- Only the circle responds, not the corners of its bounding square.
- The haptic fires first, then `onTap`.
- A `null` `onTap` disables the ball: no callback and no haptic.
- Assistive technology announces the ball as a button when `onTap` is set.

## Additional information

This package is part of the `icodeforyou_flutter` monorepo. Run its tests with
`flutter test` from the package directory.
