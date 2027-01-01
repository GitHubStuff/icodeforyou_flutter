# SpinningWidget

Spins any widget into place once, then leaves it still.

While it makes one full turn, the child fades in, dims and brightens again, and
grows past its natural size before settling back to it. The effects come from
`sequenced_animations`.

## Usage

```dart
SpinningWidget(
  duration: const Duration(seconds: 2),
  onCompleted: () => debugPrint('Done spinning'),
  child: const FlutterLogo(size: 120),
);
```

The animation starts as soon as the widget is shown, and all of its effects end
together after `duration`. `onCompleted` is optional and is called once, when
they have ended.

A longer `duration` gives a slower spin, not more turns.
