<!-- packages/popover_toast/README.md -->

# popover_toast

A transient popover shown over a dark barrier: a toast that needs no
`Scaffold`, can sit anywhere on screen, can hold interactive content, and
can hand a value back to its caller.

![PopoverToast shown over a host screen](test/golden/goldens/popover_toast_shown.png)

## Features

- **One call.** `PopoverToast.show` presents the popover above the current
  route and returns a `Future` that completes when it closes.
- **Always ends.** The popover dismisses itself after `duration`, even if
  another route is covering it at the time.
- **Interactive content.** Taps on the `child` never dismiss the popover;
  only taps on the barrier around it do. Buttons and text fields inside it
  work normally.
- **Returns a value.** The `child` can pop with a result, which becomes the
  value of the returned `Future`.
- **Lockable.** With `barrierDismissible: false`, barrier taps and the
  system back action are both blocked, so only `duration` or the `child`
  can close it.
- **Haptic on show.** Fires a `HapticIntensity` when presented.

## Getting started

Add `popover_toast` to the `dependencies` of the consuming package's
`pubspec.yaml`. To pass a `haptic`, also add `haptic_intensity`.

```dart
import 'package:popover_toast/popover_toast.dart';
```

`PopoverToast.show` is the only way to create a popover. It needs a
`BuildContext` that has a `Navigator` above it.

## Usage

### A simple toast

```dart
import 'package:material_ui/material_ui.dart';
import 'package:popover_toast/popover_toast.dart';

Future<void> showSaved(BuildContext context) {
  return PopoverToast.show<void>(
    context,
    child: const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Saved'),
      ),
    ),
  );
}
```

It stays for 750 ms, or until the user taps the barrier.

### Parameters

| Parameter            | Default                   | Effect                                         |
| -------------------- | ------------------------- | ---------------------------------------------- |
| `child`              | required                  | the content shown on top of the barrier        |
| `duration`           | 750 ms                    | how long the popover stays before it closes    |
| `barrierDismissible` | `true`                    | whether a barrier tap or back action closes it |
| `alignment`          | `Alignment.center`        | where the `child` sits within the screen       |
| `barrierColor`       | `Colors.black87`          | the colour painted over the screen behind it   |
| `haptic`             | `HapticIntensity.primary` | the haptic fired when the popover is presented |

The defaults for `duration` and `barrierColor` are also available as
`PopoverToast.defaultDuration` and `PopoverToast.defaultBarrierColor`.

### Position, colour and haptic

```dart
import 'package:material_ui/material_ui.dart';
import 'package:haptic_intensity/haptic_intensity.dart';
import 'package:popover_toast/popover_toast.dart';

Future<void> showCopied(BuildContext context) {
  return PopoverToast.show<void>(
    context,
    duration: const Duration(seconds: 2),
    alignment: const Alignment(0, 0.6),
    barrierColor: Colors.black54,
    haptic: HapticIntensity.light,
    child: const Chip(label: Text('Copied')),
  );
}
```

`alignment` runs from `-1` to `1` on each axis: `Alignment(0, 0.6)` is
horizontally centred and below the middle of the screen. Pass
`HapticIntensity.none` for a silent popover.

### A popover that must run its course

```dart
await PopoverToast.show<void>(
  context,
  barrierDismissible: false,
  duration: const Duration(seconds: 3),
  child: const Text('Syncing…'),
);
```

Barrier taps and the system back button or gesture do nothing. The popover
closes when `duration` elapses.

### Returning a value

The `child` closes the popover by popping its route. The value it pops with
completes the `Future`; every other way of closing completes it with
`null`.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:popover_toast/popover_toast.dart';

Future<bool> confirmUndo(BuildContext context) async {
  final undo = await PopoverToast.show<bool>(
    context,
    duration: const Duration(seconds: 4),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Undo'),
          ),
        ),
      ),
    ),
  );
  return undo ?? false;
}
```

The `Builder` gives the button a `BuildContext` inside the popover's route,
so `Navigator.of(context).pop` closes the popover and not the screen
beneath it.

| Closed by                   | `Future` completes with |
| --------------------------- | ----------------------- |
| `duration` elapsing         | `null`                  |
| a barrier tap               | `null`                  |
| the system back action      | `null`                  |
| the `child` popping `value` | `value`                 |

### When something covers the popover

If another route is on top when `duration` elapses — a second popover, or a
dialog or menu the `child` opened — the popover is removed from underneath
and the covering route is left in place. Its `Future` still completes with
`null`.

## Testing

Run the suite with coverage from `packages/popover_toast`:

```sh
flutter test --coverage
```

Golden tests are excluded from that run. See `test/golden/GOLDEN.md` for
how to regenerate the render shown at the top of this page.

## Additional information

- A demo lives in `packages/demo` (`ToastButton` and `StaticChildDemo`).
