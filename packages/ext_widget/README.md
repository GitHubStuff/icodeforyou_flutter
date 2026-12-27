<!-- packages/ext_widget/README.md -->

# ext_widget

Extensions on `Widget` for composing common wrappers, plus a `State` base
class that surfaces the app-level observer callbacks as overridable hooks.

## Features

`ExtWidget` — every member returns a new widget wrapping the receiver.
Nothing is mutated, no `BuildContext` is needed, and members chain.

| Member                 | What it does                                          |
| ---------------------- | ----------------------------------------------------- |
| `hide`                 | makes the widget invisible but keeps its space        |
| `remove`               | collapses the widget to zero size                     |
| `removeAnimated`       | the same collapse, with the gap closing over time     |
| `squareFit`            | scales the widget to fit a square box                 |
| `withBackground`       | paints a colour behind the widget                     |
| `withBorder`           | draws a border in front of the widget                 |
| `withOpacity`          | renders the widget at a given opacity                 |
| `withPadding`          | pads each side independently                          |
| `withPaddingAll`       | pads all four sides equally                           |
| `withSymmetricPadding` | pads horizontally and vertically                      |
| `withWrap`             | pads each side and paints a colour behind the padding |
| `withWrapAll`          | pads all sides and paints a colour behind the padding |

`ExtendedStatefulWidget` — a `State` base class that registers itself as a
`WidgetsBindingObserver` and exposes first-layout, lifecycle, brightness
and text-scale hooks.

## Getting started

Add `ext_widget` to the `dependencies` of the consuming package's
`pubspec.yaml`, then import the barrel:

```dart
import 'package:ext_widget/ext_widget.dart';
```

## Usage

### Chaining

```dart
const Text('Hello')
    .withPaddingAll(8)
    .withBorder(const Color(0xFF000000))
    .hide(isBusy);
```

### hide, remove and removeAnimated

All three take a `bool` and keep the widget in the tree whichever value it
has, so its element and state survive the toggle: a `TextField` keeps its
text and a running animation is not restarted. While hidden or removed the
widget is not painted, receives no pointer events and is left out of the
semantics tree.

| Member           | Space while `true`     | Animations while `true` |
| ---------------- | ---------------------- | ----------------------- |
| `hide`           | kept                   | keep running            |
| `remove`         | released at once       | paused                  |
| `removeAnimated` | released over a period | paused                  |

```dart
// Invisible, but the layout does not move.
saveButton.hide(isSaving);

// Gone from the layout immediately.
errorBanner.remove(!hasError);

// Gone from the layout, with the gap closing over 300 ms.
detailsPanel.removeAnimated(!isExpanded);
```

`removeAnimated` accepts `duration`, `curve`, `alignment` and
`clipBehavior`. The content disappears the instant the flag flips; only the
gap animates. Use `AnimatedCrossFade` if the content itself should fade.

```dart
detailsPanel.removeAnimated(
  !isExpanded,
  duration: const Duration(milliseconds: 500),
  curve: Curves.easeOut,
  alignment: Alignment.topLeft,
);
```

### squareFit

Scales the widget, up or down, until it is as large as possible inside a
square of `side` logical pixels. The aspect ratio is preserved, so the
widget is never distorted. When it is not square, `alignment` positions it
in the space left over; it is centred by default.

```dart
// A 200 x 100 logo becomes 100 x 50, centred in a 100 x 100 box.
logo.squareFit(side: 100);

// The same logo, sitting at the bottom of the box.
logo.squareFit(side: 100, alignment: Alignment.bottomCenter);
```

### withBackground and withBorder

```dart
label.withBackground(const Color(0xFFEEEEEE));

avatar.withBorder(
  const Color(0xFF2196F3),
  width: 2,
  radius: 8,
);
```

`withBorder` paints in front of the widget and inside its bounds. It stays
visible over an opaque child and does not change the widget's size, but it
covers the outer `width` pixels of the content. Pad first if the content
must stay clear of the stroke:

```dart
label.withPaddingAll(4).withBorder(const Color(0xFF000000), width: 2);
```

### withOpacity

```dart
watermark.withOpacity(0.25);
```

Throws an `ArgumentError` if the value is outside `0.0`–`1.0` or is not a
number.

### Padding

```dart
title.withPadding(left: 16, top: 8);
title.withPaddingAll(12);
title.withSymmetricPadding(horizontal: 16, vertical: 8);
```

### withWrap and withWrapAll

Padding and a background colour in one call; the colour fills the padding
as well as the widget.

```dart
message.withWrap(left: 12, right: 12, color: const Color(0xFFFFF3E0));
message.withWrapAll(12, color: const Color(0xFFFFF3E0));
```

### ExtendedStatefulWidget

Despite its name this is a `State` base class. Extend it instead of
`State` to receive framework events without writing the
`addObserver`/`removeObserver` boilerplate.

| Hook                          | Called                                          |
| ----------------------------- | ----------------------------------------------- |
| `afterFirstLayout`            | once, after the first frame                     |
| `reportTextScaleFactor`       | in `initState`, then on every text-scale change |
| `didChangeAppLifecycleState`  | when the app is paused, resumed, hidden, …      |
| `didChangePlatformBrightness` | when the OS switches light and dark mode        |
| `didChangeMetrics`            | when the window size, insets or padding change  |

```dart
import 'package:ext_widget/ext_widget.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ExtendedStatefulWidget<HomePage> {
  @override
  void afterFirstLayout(BuildContext context) {
    // The first frame has rendered, so inherited lookups are reliable.
    final size = MediaQuery.sizeOf(context);
    debugPrint('First layout: $size');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Persist unsaved work, pause timers, and so on.
    }
  }

  @override
  void reportTextScaleFactor(double? textScaleFactor) {
    debugPrint('Text scale factor: $textScaleFactor');
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
```

Things to know:

- `afterFirstLayout` is skipped if the state was disposed before its first
  frame ended, so `context` is always safe to use on entry. Re-check
  `mounted` after any `await` inside it.
- `reportTextScaleFactor` is first called from `initState`, before a
  subclass's own `initState` body has run. Do not read fields there that
  the subclass initializes in `initState`.
- An override of `initState`, `dispose` or `didChangeTextScaleFactor` must
  call `super`.

## Testing

Run the suite with coverage from `packages/ext_widget`:

```sh
flutter test --coverage
```
