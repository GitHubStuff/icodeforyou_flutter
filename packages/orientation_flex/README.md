<!-- packages/orientation_flex/README.md -->

# orientation_flex

A `Flex` that switches between row and column with the shape of the viewport.

## Features

- **`OrientationFlex`** lays its children out in a column in portrait and in a
  row in landscape. Each direction can be changed.
- **One signal for rotation and resizing.** It follows `MediaQuery.sizeOf`, so
  it updates when a device rotates and when a window is resized.
- **Square viewports** have a direction of their own, with an adjustable
  tolerance.
- **`AspectShape`** classifies any `Size` as `landscape`, `portrait` or
  `square`, for layout decisions outside the widget.

## Getting started

Add `orientation_flex` to the `dependencies` of the consuming package's
`pubspec.yaml`, then import it:

```dart
import 'package:orientation_flex/orientation_flex.dart';
```

## Usage

```dart
const OrientationFlex(
  spacing: 16,
  children: [
    Expanded(child: Preview()),
    Expanded(child: Controls()),
  ],
)
```

### Choosing the directions

| Parameter      | Used when the viewport is | Default           |
| -------------- | ------------------------- | ----------------- |
| `forPortrait`  | taller than wide          | `Axis.vertical`   |
| `forLandscape` | wider than tall           | `Axis.horizontal` |
| `forSquare`    | square                    | `Axis.vertical`   |

`squareTolerance` is how far the long side may exceed the short side and still
count as square, as a fraction: `0.05` allows 5%. The default, `0`, accepts
only an exact square.

The other parameters are those of `Flex`. `mainAxisAlignment` and
`crossAxisAlignment` follow the chosen direction, so the physical axis they act
on swaps with it.

The shape is that of the whole viewport, not of the space the widget is given.
Use a `LayoutBuilder` with `AspectShape.fromSize` for the latter.

### Classifying a size

```dart
AspectShape.fromSize(const Size(800, 600)); // landscape
AspectShape.fromSize(
  const Size(1000, 997),
  squareTolerance: 0.05,
); // square
```

## Testing

Run the suite with coverage from `packages/orientation_flex`:

```sh
flutter test --coverage
```

The golden tests are excluded by default; see `test/golden/GOLDEN.md`.
