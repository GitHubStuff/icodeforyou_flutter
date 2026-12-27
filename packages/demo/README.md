<!-- packages/demo/README.md -->

# demo

Ready-made demo widgets for the more complex packages in the
`icodeforyou_flutter` monorepo.

Each demo is a self-contained widget that wires up one package's public
API with buttons and live readouts, so the package can be exercised by
hand on a device, dropped into a program as a screen body, or shown in
Widgetbook.

## Features

| Widget                    | Demonstrates            | Needs from its host    |
| ------------------------- | ----------------------- | ---------------------- |
| `SpinWidgetDemo`          | `spinners`              | a `Scaffold`           |
| `SequencedAnimationsDemo` | `sequenced_animations`  | bounded height         |
| `ToastButton`             | `popover_toast`         | a `Navigator`          |
| `StaticChildDemo`         | `popover_toast`         | nothing (owns its app) |
| `StatusBarVisibilityDemo` | `status_bar_visibility` | a `Scaffold`           |
| `MakeStatusBarReady`      | `status_bar_visibility` | a `Scaffold`           |

## Getting started

Add `demo` to the `dependencies` of the consuming program's
`pubspec.yaml`, then import the barrel:

```dart
import 'package:demo/demo.dart';
```

Every demo except `StaticChildDemo` is Scaffold-less: it renders only
its own content and expects the host to supply the app shell.

## Usage

### SpinWidgetDemo

A scrolling page that shows a row of `PlatformSpinner`s, a controlled
`SpinWidget` driven by a `SpinController`, and an uncontrolled
`SpinWidget` seeded with `rpm` and `autoStart`.

The controlled section has a button for each controller call —
`start()`, `start(angle: 90)`, `resume()`, `stop()`, `reset()`,
`reset(angle: 180)` and reverse direction — plus an rpm slider (1–120)
and a live readout of the angle, the rpm and the value last returned by
`stop()`.

```dart
import 'package:demo/demo.dart';
import 'package:material_ui/material_ui.dart';

class SpinnersScreen extends StatelessWidget {
  const SpinnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SpinWidgetDemo());
  }
}
```

The demo is a `ListView`, so give it the full body; do not put it
inside another vertical scrollable.

### SequencedAnimationsDemo

A `FlutterLogo` wrapped in `SequencedOpacity`, `SequencedRotation` and
`SequencedGrow`, all driven by one shared `AnimationController` over a
three-second timeline. A transport bar under the logo offers Play,
Rewind, Pause and Loop.

```dart
import 'package:demo/demo.dart';
import 'package:material_ui/material_ui.dart';

class AnimationsScreen extends StatelessWidget {
  const AnimationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: SequencedAnimationsDemo()),
    );
  }
}
```

The demo is a `Column` with an `Expanded` stage, so its parent must give
it a bounded height.

### ToastButton

A single button that presents a `PopoverToast` reading "Saved": 750 ms,
barrier-dismissible, a `Colors.black87` barrier, positioned slightly
below centre, with a light haptic.

```dart
import 'package:demo/demo.dart';
import 'package:material_ui/material_ui.dart';

class ToastScreen extends StatelessWidget {
  const ToastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: ToastButton()));
  }
}
```

### StaticChildDemo

`ToastButton` centred in its own `MaterialApp` and `Scaffold`. Use it
only as an app root; inside an existing app use `ToastButton`.

```dart
import 'package:demo/demo.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const StaticChildDemo());
```

### StatusBarVisibilityDemo

A hand-driven test panel for any `StatusBarVisibilityAbstract`
implementation. It shows a derived status line (Not Initialized, Not
Supported, Status Bar Hidden or Status Bar Visible), the raw results of
`isInitialized()` and `isBarHidden()`, and three buttons: Initialize,
Show Status Bar and Hide Status Bar.

Feedback is shown in a `SnackBar`, so the demo must sit under a
`Scaffold`.

```dart
import 'package:demo/demo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility/status_bar_visibility.dart';

class StatusBarScreen extends StatefulWidget {
  const StatusBarScreen({super.key});

  @override
  State<StatusBarScreen> createState() => _StatusBarScreenState();
}

class _StatusBarScreenState extends State<StatusBarScreen> {
  final StatusBarVisibility _controller = StatusBarVisibility();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: StatusBarVisibilityDemo(controller: _controller),
      ),
    );
  }
}
```

Keep the controller in `State` (or resolve it from GetIt) so the same
instance survives rebuilds.

### MakeStatusBarReady

Creates the `StatusBarVisibility` instance itself and hands it to a
centred `StatusBarVisibilityDemo`. Use it when the host has no
controller of its own to pass in.

```dart
import 'package:demo/demo.dart';
import 'package:material_ui/material_ui.dart';

class StatusBarScreen extends StatelessWidget {
  const StatusBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: MakeStatusBarReady());
  }
}
```

## Testing

Run the suite with coverage from `packages/demo`:

```sh
flutter test --coverage
```

## Additional information

- Widgetbook use cases live in
  `programs/widgetbook_workspace/lib/packages/demo/`.
- Each demo covers one package. Add a new demo in its own folder under
  `lib/` and export it from `lib/demo.dart`.
