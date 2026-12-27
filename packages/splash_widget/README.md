<!-- packages/splash_widget/README.md -->

# splash_widget

A Flutter splash that animates a widget of your choice at the center of a
black screen, with the status bar hidden, and tells you when it is done.

## Features

`SplashWidget` runs three animations concurrently, once, over one duration:

| Animation | From      | To                   |
| --------- | --------- | -------------------- |
| Grow      | `0.0`     | `1.0` (full size)    |
| Opacity   | `0.0`     | `1.0` (opaque)       |
| Rotation  | `0` turns | `10` turns clockwise |

The animations come from `sequenced_animations`. The status bar is hidden
through `status_bar_visibility_abstract`, so the package depends on the
abstraction and never on a platform plugin.

## Getting started

Add `splash_widget` to your app's dependencies, along with
`status_bar_visibility`, which provides the service that hides the bar.

## Usage

All four parameters are required.

| Parameter             | Type                          | Purpose                       |
| --------------------- | ----------------------------- | ----------------------------- |
| `splashContent`       | `Widget`                      | The widget to animate         |
| `duration`            | `Duration`                    | Time taken by all animations  |
| `statusBarVisibility` | `StatusBarVisibilityAbstract` | Service that hides the bar    |
| `onCompleted`         | `VoidCallback`                | Called once, at the end       |

`duration` must be greater than `Duration.zero`.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:splash_widget/splash_widget.dart';
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart';

class Launch extends StatefulWidget {
  const Launch({
    required this.statusBarVisibility,
    required this.home,
    super.key,
  });

  final StatusBarVisibilityAbstract statusBarVisibility;
  final Widget home;

  @override
  State<Launch> createState() => _LaunchState();
}

class _LaunchState extends State<Launch> {
  bool _isSplashDone = false;

  @override
  Widget build(BuildContext context) {
    if (_isSplashDone) {
      return widget.home;
    }
    return SplashWidget(
      splashContent: const FlutterLogo(size: 200),
      duration: const Duration(seconds: 2),
      statusBarVisibility: widget.statusBarVisibility,
      onCompleted: () => setState(() => _isSplashDone = true),
    );
  }
}
```

The finished splash stays on screen until the parent replaces it.

### Showing the status bar again

The splash never does this: only the parent knows whether the next screen
needs the bar. Do it from `onCompleted`:

```dart
Future<void> showStatusBar(StatusBarVisibilityAbstract statusBar) async {
  if (statusBar.isInitialized()) {
    await statusBar.setStatusBarVisibility(isHidden: false);
  }
}
```

Keep the `isInitialized` check. On a platform without a status bar the
service never initializes, and `setStatusBarVisibility` would throw.

### Initializing the service

The splash calls `initialize` only when the service is not initialized yet.
If the app initializes the service itself, it must await that before showing
the splash. A second `initialize` call throws an `AlreadyInitializedError`.

### Text content

The splash adds no `Material`. Give a `Text` its own style, or wrap it in a
`Material` or `DefaultTextStyle`.

## Behavior to know about

- **Hiding does not delay the animations.** If it fails, the service's error
  surfaces as an uncaught asynchronous error, and the splash still
  completes.
- **Disabled animations.** When the platform asks for animations to be
  disabled, Flutter shortens them to 5% of `duration`, so `onCompleted`
  fires early. Do not use the splash as a timer for other work.
- **Changing `duration`** while the splash is playing re-times what remains
  without restarting.

## Testing

Run the suite with coverage from `packages/splash_widget`:

```sh
fvm flutter test --coverage
```
