// programs/widgetbook_workspace/lib/packages/theme_mode_widget/theme_mode_widget.usecase.dart
import 'dart:async' show unawaited;

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:material_ui/material_ui.dart';
import 'package:theme_mode_widget/theme_mode_widget.dart'
    show ThemeModeCubit, ThemeModeWidget;
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Interactive [ThemeModeWidget] with knobs for the three labels and
/// the mode selected when the use case opens.
@widgetbook.UseCase(name: 'Interactive', type: ThemeModeWidget)
Widget buildThemeModeWidgetInteractive(BuildContext context) {
  final initial = context.knobs.object.dropdown<ThemeMode>(
    label: 'Initial mode',
    options: ThemeMode.values,
    initialOption: ThemeMode.dark,
    labelBuilder: (mode) => mode.name,
  );
  final dark = context.knobs.string(label: 'Dark label', initialValue: 'Dark');
  final light = context.knobs.string(
    label: 'Light label',
    initialValue: 'Light',
  );
  final system = context.knobs.string(
    label: 'System label',
    initialValue: 'System',
  );

  return _Stage(
    children: [
      _Provided(
        initial: initial,
        child: ThemeModeWidget(
          dark: Text(dark),
          light: Text(light),
          system: Text(system),
        ),
      ),
    ],
  );
}

/// Gallery of three [ThemeModeWidget]s, one preselected to each
/// [ThemeMode], each backed by its own cubit.
@widgetbook.UseCase(name: 'Gallery', type: ThemeModeWidget)
Widget buildThemeModeWidgetGallery(BuildContext context) {
  return _Stage(
    children: [
      for (final mode in ThemeMode.values)
        _Provided(
          initial: mode,
          child: const ThemeModeWidget(
            dark: Text('Dark'),
            light: Text('Light'),
            system: Text('System'),
          ),
        ),
    ],
  );
}

/// Backdrop that supplies the `Material` ancestor and a bounded width.
final class _Stage extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Gives [child] its own [ThemeModeCubit], backed by in-memory
/// storage and started at [initial].
final class _Provided extends StatelessWidget {
  const new({required this.initial, required this.child});

  final ThemeMode initial;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeModeCubit>(
      key: ValueKey(initial),
      create: (_) {
        final cubit = ThemeModeCubit(storage: _MemoryStorage());
        unawaited(cubit.setTheme(initial));
        return cubit;
      },
      child: child,
    );
  }
}

/// In-memory [AsyncStorageAbstract], so use cases never touch the
/// device's preferences.
final class _MemoryStorage implements AsyncStorageAbstract {
  final Map<String, String> _values = {};

  @override
  Future<void> clear(String key) async => _values.remove(key);
  
  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, {required String value}) async {
    _values[key] = value;
  }
}
