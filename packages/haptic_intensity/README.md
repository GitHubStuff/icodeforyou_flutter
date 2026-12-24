<!-- packages/haptic_intensity/README.md -->

# haptic_intensity

Declarative haptic feedback for Flutter controls.

`HapticIntensity` is a single enum that lets a widget expose _which_ haptic it
gives as an ordinary constructor parameter, and lets the caller wire that
haptic into any callback with one method call. No `HapticFeedback` imports
scattered through widget code, no `if (enabled) { vibrate(); callback(); }`
boilerplate, and a disabled control stays disabled for free.

## Features

- **One value, one platform call.** `light`, `medium`, `heavy`, `selection`
  and `vibrate` map one-to-one onto `HapticFeedback`; `none` switches
  feedback off without changing any wiring.
- **One app-wide setting.** Controls that declare `primary` all follow
  `HapticIntensity.primaryTarget`.
- **Callback decorators.** `wrap` for `VoidCallback`, `wrapValue<T>` for
  `ValueChanged<T>`. Each fires the haptic immediately before the wrapped
  callback runs.
- **Disabled state preserved.** Both decorators return `null` for a `null`
  callback, so Material's "null callback means disabled" convention passes
  straight through and no haptic fires on a dead button.
- **Fire-and-forget.** `trigger()` never awaits the platform; it is safe to
  call from a gesture handler or a `setState` path.
- **Safe on every platform.** Where haptics are not supported the calls do
  nothing, so the same code ships everywhere.

## Getting started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  haptic_intensity:
```

Then import it:

```dart
import 'package:haptic_intensity/haptic_intensity.dart';
```

The package depends only on the Flutter SDK. Haptics are produced by the
platform, so a physical iOS or Android device is required to feel them. On
the web the browser's vibration API is used, which vibrates a phone whose
browser supports it. On desktop and in the iOS simulator nothing is felt.

## Usage

### Expose the haptic as a widget parameter

The intended pattern: the widget takes a `HapticIntensity`, defaults it, and
hands its callback through `wrap`. The caller decides the strength; the
widget never touches `HapticFeedback` directly.

```dart
class StepButton extends StatelessWidget {
  const StepButton({
    required this.icon,
    this.onTap,
    this.haptic = .light,
    super.key,
  });

  final Widget icon;
  final VoidCallback? onTap;
  final HapticIntensity haptic;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: icon,
      onPressed: haptic.wrap(onTap),
    );
  }
}
```

A `null` `onTap` yields a `null` `onPressed`, so the `IconButton` renders
disabled and gives no feedback.

### Wrap a callback that takes a value

`wrapValue` is the counterpart for `ValueChanged<T>` signatures. `T` is
inferred from the callback.

```dart
Switch(
  value: isOn,
  onChanged: HapticIntensity.selection.wrapValue(onToggled),
)
```

```dart
SegmentedButton<Unit>(
  segments: segments,
  selected: {unit},
  onSelectionChanged: HapticIntensity.light.wrapValue(onUnitChanged),
)
```

`CupertinoSwitch` and `CupertinoSlider` already fire their own haptics on
iOS. Do not wrap their callbacks, or the user feels two.

### Fire a haptic directly

When there is no callback to decorate, call `trigger()`.

```dart
void _onThresholdCrossed() {
  HapticIntensity.heavy.trigger();
  // ...
}
```

### Silence feedback without rewiring

Pass `none` for controls that fire continuously, such as a slider reporting
on every pointer move, or to honour a user preference. The callback is still
wrapped, so the call site does not change.

```dart
StepButton(
  icon: const Icon(Icons.add),
  haptic: settings.hapticsEnabled ? .light : .none,
  onTap: increment,
)
```

### Follow one app-wide setting

Declare `primary` on controls that should share a strength, then set
`primaryTarget` once, at start-up or from a settings screen.

```dart
HapticIntensity.primaryTarget = .medium;

StepButton(
  icon: const Icon(Icons.add),
  haptic: .primary,
  onTap: increment,
)
```

- `primaryTarget` starts as `initialPrimaryTarget`, which is `light`.
- It is process-wide. A change applies from the next trigger onward, also to
  callbacks that are already wrapped.
- Set it to `none` to silence every `primary` control at once.
- Setting it to `primary` throws an `ArgumentError`.
- `resolve()` returns the concrete value that `primary` stands for right now.
- Call `HapticIntensity.resetPrimaryTarget()` in a test's `tearDown`, so its
  setting does not leak into the next test.

### Choosing a level

| Value       | Platform call                   | Typical use                                  |
| ----------- | ------------------------------- | -------------------------------------------- |
| `light`     | `HapticFeedback.lightImpact`    | Frequent, low-stakes taps: stepping a value  |
| `medium`    | `HapticFeedback.mediumImpact`   | Deliberate actions: confirm, submit          |
| `heavy`     | `HapticFeedback.heavyImpact`    | Rare, significant actions: finish a flow     |
| `selection` | `HapticFeedback.selectionClick` | Moving through a picker or segmented control |
| `vibrate`   | `HapticFeedback.vibrate`        | Alerts rather than acknowledgements          |
| `primary`   | that of `primaryTarget`         | Controls that follow the app-wide setting    |
| `none`      | —                               | Continuous controls; user has haptics off    |

iOS and Android interpret the impact strengths in their own way, so treat the
levels as relative intent rather than a guaranteed sensation.

## Additional information

This package is part of the `icodeforyou_flutter` monorepo and is consumed by
the UI packages there (`sliders`, `dual_selection`, `ping_pong`, among
others). It is intentionally tiny: one enum, no dependencies beyond Flutter,
and it is expected to stay that way.

- **API reference:** every member carries dartdoc; run `dart doc` in the
  package directory to generate it locally.
- **Tests:** `flutter test` from the package directory. The package targets
  100% line coverage.
- **Issues and contributions:** open an issue or pull request in the
  monorepo. Changes must keep the one-to-one mapping between the strengths
  and `HapticFeedback` calls, preserve the `null`-in / `null`-out contract of
  `wrap` and `wrapValue`, and ship with tests.
