# {{name.pascalCase()}}

A radio-button picker for the app-wide `HapticIntensity.primaryTarget`, plus
the `PrimaryHapticCubit` that applies the selected intensity and persists it
through an `AsyncStorageAbstract` from `async_storage`.

Every control that declares `HapticIntensity.primary` follows the choice from
its next tap. `HapticIntensity.primary` itself is not offered, because it only
stands for the chosen value.

## Usage

```dart
BlocProvider<PrimaryHapticCubit>(
  create: (_) => PrimaryHapticCubit(storage: AsyncStorage())..load(),
  child: const {{name.pascalCase()}}(
    light: Text('Light'),
    medium: Text('Medium'),
    heavy: Text('Heavy'),
    selection: Text('Selection'),
    vibrate: Text('Vibrate'),
    none: Text('Off'),
  ),
);
```

`{{name.pascalCase()}}` needs a `BlocProvider<PrimaryHapticCubit>` and a
`Material` above it; it supplies neither itself.

Call `load` at start-up, not when the settings screen opens. Until it has run,
`.primary` controls use the default intensity instead of the saved one.
