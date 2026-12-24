# ThemeModeWidget

A radio-button picker for the app's `ThemeMode`, plus the `ThemeModeCubit`
that holds the selected mode and persists it through an
`AsyncStorageAbstract` from `async_storage`.

## Usage

```dart
BlocProvider<ThemeModeCubit>(
  create: (_) => ThemeModeCubit(storage: AsyncStorage())..load(),
  child: const ThemeModeWidget(
    dark: Text('Dark'),
    light: Text('Light'),
    system: Text('System'),
  ),
);
```

`ThemeModeWidget` needs a `BlocProvider<ThemeModeCubit>` and a `Material`
above it; it supplies neither itself.
