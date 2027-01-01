// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking_settings/settings_cubit.usecase.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageInMemory;
import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:infinite_scroll_picking_settings/infinite_scroll_picking_settings.dart'
    show
        AppPreferencesSettingsRepository,
        PickerVisualSettings,
        SettingsCubit,
        SettingsHolder,
        SettingsLoaded,
        SettingsState;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/class_stage.dart'
    show ClassStage, FactCard;

/// [SettingsCubit] without its screen: a button for every call it has,
/// above its state and the value in its [SettingsHolder].
@widgetbook.UseCase(name: 'Interactive', type: SettingsCubit)
Widget buildSettingsCubitInteractive(BuildContext context) =>
    const _CubitDemo();

/// Every [SettingsState] there is.
@widgetbook.UseCase(name: 'Gallery', type: SettingsState)
Widget buildSettingsStateGallery(BuildContext context) {
  const states = <String, SettingsState>{
    'initial': SettingsState.initial(),
    'loading': SettingsState.loading(),
    'loaded': SettingsState.loaded(settings: PickerVisualSettings()),
    'loaded, with changes': SettingsState.loaded(
      settings: PickerVisualSettings(startingIndex: 1),
      isDirty: true,
    ),
    'loaded, after a failed save': SettingsState.loaded(
      settings: PickerVisualSettings(startingIndex: 1),
      isDirty: true,
      errorMessage: 'Failed to save settings',
    ),
    'error': SettingsState.error(message: 'Failed to load settings'),
  };

  return ClassStage(
    children: [
      for (final MapEntry(key: title, value: state) in states.entries)
        FactCard(title: title, facts: {'state': state}),
    ],
  );
}

class _CubitDemo extends StatefulWidget {
  const new();

  @override
  State<_CubitDemo> createState() => _CubitDemoState();
}

class _CubitDemoState extends State<_CubitDemo> {
  final SettingsHolder _holder = SettingsHolder(const PickerVisualSettings());

  @override
  void dispose() {
    _holder.dispose();
    super.dispose();
  }

  void _moveStart(SettingsCubit cubit) {
    final state = cubit.state;
    if (state is! SettingsLoaded) return;
    final settings = state.settings;
    cubit.updateSettings(
      settings.copyWith(startingIndex: settings.startingIndex + 1),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider<SettingsCubit>(
    create: (_) => SettingsCubit(
      holder: _holder,
      repository: AppPreferencesSettingsRepository(AsyncStorageInMemory()),
    ),
    child: BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final cubit = context.read<SettingsCubit>();

        return ClassStage(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => _moveStart(cubit),
                  child: const Text('updateSettings'),
                ),
                FilledButton.tonal(
                  onPressed: cubit.save,
                  child: const Text('save'),
                ),
                OutlinedButton(
                  onPressed: cubit.reset,
                  child: const Text('reset'),
                ),
                OutlinedButton(
                  onPressed: cubit.clearPersisted,
                  child: const Text('clearPersisted'),
                ),
              ],
            ),
            FactCard(title: 'SettingsCubit', facts: {'state': state}),
            FactCard(title: 'SettingsHolder', facts: {'value': _holder.value}),
          ],
        );
      },
    ),
  );
}
