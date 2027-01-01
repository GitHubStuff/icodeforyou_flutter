// programs/widgetbook_workspace/lib/packages/async_storage/async_storage_abstract.usecase.dart

import 'package:async_storage/async_storage.dart'
    show AsyncStorageAbstract, AsyncStorageInMemory;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/async_storage/class_stage.dart'
    show ClassStage, FactCard;

const String _key = 'greeting';

/// An [AsyncStorageAbstract] of one's own: it passes every call on to
/// another storage and keeps a log of them.
@widgetbook.UseCase(name: 'Custom', type: AsyncStorageAbstract)
Widget buildAsyncStorageAbstractCustom(BuildContext context) =>
    const _LoggingDemo();

class _LoggingDemo extends StatefulWidget {
  const new();

  @override
  State<_LoggingDemo> createState() => _LoggingDemoState();
}

class _LoggingDemoState extends State<_LoggingDemo> {
  final ValueNotifier<List<String>> _log = ValueNotifier(const []);

  late final AsyncStorageAbstract _storage = _LoggingStorage(
    AsyncStorageInMemory(),
    onCall: (call) => _log.value = [..._log.value, call],
  );

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClassStage(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: () => _storage.setString(_key, value: 'Hello'),
            child: const Text('setString'),
          ),
          FilledButton.tonal(
            onPressed: () => _storage.getString(_key),
            child: const Text('getString'),
          ),
          OutlinedButton(
            onPressed: () => _storage.clear(_key),
            child: const Text('clear'),
          ),
        ],
      ),
      ValueListenableBuilder<List<String>>(
        valueListenable: _log,
        builder: (context, log, _) => FactCard(
          title: 'Calls',
          facts: {
            for (final (index, call) in log.indexed) '${index + 1}': call,
          },
        ),
      ),
    ],
  );
}

/// Reports each call to [onCall] before it reaches the wrapped storage.
final class _LoggingStorage implements AsyncStorageAbstract {
  const new(this._storage, {required this.onCall});

  final AsyncStorageAbstract _storage;
  final ValueChanged<String> onCall;

  @override
  Future<void> clear(String key) {
    onCall('clear($key)');
    return _storage.clear(key);
  }

  @override
  Future<String?> getString(String key) {
    onCall('getString($key)');
    return _storage.getString(key);
  }

  @override
  Future<void> setString(String key, {required String value}) {
    onCall('setString($key, value: $value)');
    return _storage.setString(key, value: value);
  }
}
