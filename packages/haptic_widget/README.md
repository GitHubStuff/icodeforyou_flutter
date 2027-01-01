# HapticWidget

A radio-button picker for the app-wide `HapticIntensity.primaryTarget`, plus
the `HapticCubit` that applies the selected intensity and persists it
through an `AsyncStorageAbstract` from `async_storage`.

Every control that declares `HapticIntensity.primary` follows the choice from
its next tap. `HapticIntensity.primary` itself is not offered, because it only
stands for the chosen value.

## Usage

```dart
BlocProvider<HapticCubit>(
  create: (_) => HapticCubit(storage: AsyncStorage())..load(),
  child: const HapticWidget(
    light: HapticLabel.light('Light'),
    medium: HapticLabel.medium('Medium'),
    heavy: HapticLabel.heavy('Heavy'),
    selection: HapticLabel.selection('Tick'),
    vibrate: HapticLabel.vibrate('Buzz'),
    success: HapticLabel.success('Success'),
    warning: HapticLabel.warning('Warning'),
    error: HapticLabel.error('Error'),
    none: HapticLabel.none('Off'),
  ),
);
```

`HapticLabel` pairs your text with an icon for that intensity: a growing dot for
light, medium and heavy, and a distinct icon for each of the others. It is
optional, because each label can be any widget.

`HapticWidget` needs a `BlocProvider<HapticCubit>` and a
`Material` above it; it supplies neither itself.

Call `load` at start-up, not when the settings screen opens. Until it has run,
`.primary` controls use the default intensity instead of the saved one.
