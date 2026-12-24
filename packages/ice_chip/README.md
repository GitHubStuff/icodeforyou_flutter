<!-- packages/ice_chip/README.md -->

# ice_chip

A pill-shaped, tappable chip with a solid fill and an optional border.

## Features

- **Any content.** `IceChip` takes a widget; `IceChip.text` takes a string
  and upper-cases it.
- **Readable label.** Text and icons are black or white, whichever contrasts
  with `backgroundColor`, unless they set their own color.
- **Theme-aware border.** Black in a light theme, white in a dark theme.
- **Stable size.** Hiding the border does not resize the chip.
- **No selection state.** Every tap calls `onPress`; the chip always looks
  the same.

## Getting started

Add `ice_chip` to the `dependencies` of the consuming package's
`pubspec.yaml`, then import it:

```dart
import 'package:ice_chip/ice_chip.dart';
```

`IceChip` needs a `Material` ancestor, such as a `Scaffold`.

## Usage

```dart
IceChip.text(
  'Vanilla',
  backgroundColor: Colors.lightBlue.shade100,
  showBorder: true,
  onPress: () => debugPrint('tapped'),
)
```

```dart
IceChip(
  const Icon(Icons.ac_unit),
  backgroundColor: Colors.indigo,
  showBorder: false,
  onPress: () => debugPrint('tapped'),
)
```

| Parameter          | Meaning                                          |
| ------------------ | ------------------------------------------------ |
| `child` or `label` | the content; an empty `label` fails an assertion |
| `backgroundColor`  | the fill; it wins over a `ChipThemeData.color`   |
| `showBorder`       | whether the 3-pixel border is visible            |
| `onPress`          | called on every tap                              |

## Testing

Run the suite with coverage from `packages/ice_chip`:

```sh
flutter test --coverage
```

The golden test is excluded by default; see `test/golden/GOLDEN.md`.
