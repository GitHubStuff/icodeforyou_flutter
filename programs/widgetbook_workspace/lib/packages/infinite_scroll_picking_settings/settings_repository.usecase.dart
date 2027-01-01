// programs/widgetbook_workspace/lib/packages/infinite_scroll_picking_settings/settings_repository.usecase.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageInMemory;
import 'package:infinite_scroll_picking_settings/infinite_scroll_picking_settings.dart'
    show
        AppPreferencesSettingsRepository,
        PickerVisualSettings,
        SettingsLoader,
        SettingsRepository;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/infinite_scroll_picking_settings/class_stage.dart'
    show ClassStage, FactCard;

/// [AppPreferencesSettingsRepository] on storage that is kept in memory.
@widgetbook.UseCase(name: 'Interactive', type: AppPreferencesSettingsRepository)
Widget buildAppPreferencesSettingsRepository(BuildContext context) =>
    _RepositoryDemo(
      create: () => AppPreferencesSettingsRepository(AsyncStorageInMemory()),
    );

/// A [SettingsRepository] of one's own, which keeps the settings in a field.
@widgetbook.UseCase(name: 'Custom', type: SettingsRepository)
Widget buildSettingsRepositoryCustom(BuildContext context) =>
    const _RepositoryDemo(create: _FieldRepository.new);

/// [SettingsLoader] with a repository that works and one that fails.
///
/// A failure is logged and answered with the default settings.
@widgetbook.UseCase(name: 'Outcomes', type: SettingsLoader)
Widget buildSettingsLoaderOutcomes(BuildContext context) => const ClassStage(
  children: [
    _LoaderCard(title: 'load() succeeds', create: _storedRepository),
    _LoaderCard(title: 'load() fails', create: _BrokenRepository.new),
  ],
);

SettingsRepository _storedRepository() =>
    _FieldRepository(const PickerVisualSettings(startingIndex: 7));

/// Buttons for each [SettingsRepository] call, above the last result.
class _RepositoryDemo extends StatefulWidget {
  const new({required this.create});

  final SettingsRepository Function() create;

  @override
  State<_RepositoryDemo> createState() => _RepositoryDemoState();
}

class _RepositoryDemoState extends State<_RepositoryDemo> {
  late final SettingsRepository _repository = widget.create();

  String _result = 'press a button';

  Future<void> _save() async {
    await _repository.save(const PickerVisualSettings(startingIndex: 3));
    _report('saved startingIndex 3');
  }

  Future<void> _load() async {
    final settings = await _repository.load();
    _report(
      settings == null
          ? 'nothing stored'
          : 'loaded startingIndex ${settings.startingIndex}',
    );
  }

  Future<void> _clear() async {
    await _repository.clear();
    _report('cleared');
  }

  void _report(String result) {
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(onPressed: _save, child: const Text('save')),
          FilledButton.tonal(onPressed: _load, child: const Text('load')),
          OutlinedButton(onPressed: _clear, child: const Text('clear')),
        ],
      ),
      FactCard(title: '${_repository.runtimeType}', facts: {'result': _result}),
    ],
  );
}

/// What [SettingsLoader] makes of a repository.
class _LoaderCard extends StatefulWidget {
  const new({required this.title, required this.create});

  final String title;
  final SettingsRepository Function() create;

  @override
  State<_LoaderCard> createState() => _LoaderCardState();
}

class _LoaderCardState extends State<_LoaderCard> {
  late final Future<Map<String, Object?>> _facts = _load();

  Future<Map<String, Object?>> _load() async {
    final log = <String>[];
    final holder = await SettingsLoader.load(
      repository: widget.create(),
      log: log.add,
    );
    final startingIndex = holder.value.startingIndex;
    holder.dispose();
    return {'startingIndex': startingIndex, 'messages logged': log.length};
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, Object?>>(
    future: _facts,
    builder: (context, snapshot) => FactCard(
      title: widget.title,
      facts: snapshot.data ?? const {'loading': true},
    ),
  );
}

/// Keeps the settings for as long as it lives.
final class _FieldRepository implements SettingsRepository {
  new([this._settings]);

  PickerVisualSettings? _settings;

  @override
  Future<PickerVisualSettings?> load() async => _settings;

  @override
  Future<void> save(PickerVisualSettings settings) async =>
      _settings = settings;

  @override
  Future<void> clear() async => _settings = null;
}

/// Cannot load anything.
final class _BrokenRepository extends _FieldRepository {
  @override
  Future<PickerVisualSettings?> load() async =>
      throw const FormatException('Simulated failure');
}
