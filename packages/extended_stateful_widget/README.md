<!-- packages/extended_stateful_widget/README.md -->

# extended_stateful_widget

A `State` base class that registers itself as a `WidgetsBindingObserver` and
exposes the callbacks as overridable hooks.

## Features

`ExtendedStatefulWidget<T>` replaces `State<T>`. It adds the observer in
`initState`, removes it in `dispose`, and provides these hooks:

| Hook                          | When it is called                               |
| ----------------------------- | ----------------------------------------------- |
| `afterFirstLayout`            | at most once, after the first frame is painted  |
| `didChangeAppLifecycleState`  | the app is resumed, hidden, paused and so on    |
| `didChangeMetrics`            | the window size, orientation or insets change   |
| `didChangePlatformBrightness` | the OS switches between light and dark mode     |
| `didChangeTextScaleFactor`    | the system font scale changes                   |
| `reportTextScaleFactor`       | in `initState`, then on every font scale change |

Every hook is optional. The other `WidgetsBindingObserver` callbacks, such
as `didChangeLocales`, can be overridden as well.

## Getting started

Add `extended_stateful_widget` to the `dependencies` of the consuming
package's `pubspec.yaml`, then import it:

```dart
import 'package:extended_stateful_widget/extended_stateful_widget.dart';
```

## Usage

Extend `ExtendedStatefulWidget` where you would extend `State`. The widget
itself is still an ordinary `StatefulWidget`.

```dart
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ExtendedStatefulWidget<HomePage> {
  double? _textScaleFactor;

  @override
  void afterFirstLayout(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Welcome')),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Persist unsaved work.
    }
  }

  @override
  void reportTextScaleFactor(double? textScaleFactor) {
    setState(() => _textScaleFactor = textScaleFactor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Text('Text scale: $_textScaleFactor'));
  }
}
```

### Calling super

| Member                     | `super` call    |
| -------------------------- | --------------- |
| `initState`                | required, first |
| `dispose`                  | required, last  |
| `didChangeTextScaleFactor` | required        |
| every other hook           | not needed      |

### afterFirstLayout

Not called when the state is disposed before its first frame ends. Check
`mounted` after any `await` inside an override.

The `context` belongs to the state, so lookups start above it:
`Scaffold.of(context)` does not find a `Scaffold` returned by the state's own
`build`. `ScaffoldMessenger.of(context)` and `Navigator.of(context)` work.

### reportTextScaleFactor

The first call arrives during `super.initState()`, before the rest of the
subclass's `initState` has run. An override must not read `late` fields
assigned there, nor use inherited lookups such as `MediaQuery.of(context)`.
Calling `setState` is allowed.

The value comes from the platform, so a `MediaQuery` that overrides the text
scaler further down the tree has no effect on it.

## Testing

Run the suite with coverage from `packages/extended_stateful_widget`:

```sh
flutter test --coverage
```
