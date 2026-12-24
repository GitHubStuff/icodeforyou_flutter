<!-- packages/length_colored_border_field/README.md -->

# length_colored_border_field

A `TextField` whose border changes color with the length of its text.

## Features

- **Color ramp.** `ColorPointRamp` maps text lengths to border colors.
- **Optional limit.** With `maxLength` set, input is capped and a
  `current/max` counter sits on the top-right of the border.
- **Characters as the user sees them.** An emoji counts as one, both for the
  color and for the limit.
- **Optional controller.** Pass your own `TextEditingController`, or let the
  widget create and dispose one.

## Getting started

Add `length_colored_border_field` to the `dependencies` of the consuming
package's `pubspec.yaml`, then import it:

```dart
import 'package:length_colored_border_field/length_colored_border_field.dart';
```

The field needs a `Material` ancestor, such as a `Scaffold`.

## Usage

```dart
LengthColoredBorderField(
  maxLength: 20,
  ramp: ColorPointRamp(const [
    ColorPoint(point: 0, color: Colors.red),
    ColorPoint(point: 8, color: Colors.orange),
    ColorPoint(point: 12, color: Colors.green),
  ]),
)
```

Here the border is red up to 7 characters, orange from 8, and green from 12.

### Ramp rules

Each `ColorPoint` applies from its `point` until the next one. A ramp needs at
least one point, the first must be at `0`, and the points must strictly
ascend. Breaking a rule is an assertion error in debug builds.

### Parameters

| Parameter    | Meaning                                                      |
| ------------ | ------------------------------------------------------------ |
| `ramp`       | the border color for each text length                        |
| `controller` | your own controller, which you dispose; optional             |
| `style`      | the text style; optional                                     |
| `maxLength`  | the limit, greater than zero; `null` for no limit or counter |

The counter overhangs the top of the field by 8 pixels, so leave room for it.

## Testing

Run the suite with coverage from `packages/length_colored_border_field`:

```sh
flutter test --coverage
```

The golden tests are excluded by default; see `test/golden/GOLDEN.md`.
