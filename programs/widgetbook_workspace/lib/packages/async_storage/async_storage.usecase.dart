// programs/widgetbook_workspace/lib/packages/async_storage/async_storage.usecase.dart

import 'package:async_storage/async_storage.dart'
    show AsyncStorage, AsyncStorageAbstract, AsyncStorageInMemory;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The key the use cases start with. The prefix keeps the on-device use
/// case away from the preferences that other use cases may store.
const String _defaultKey = 'widgetbook.async_storage.demo';

/// [AsyncStorageInMemory], whose values are gone when the use case closes.
@widgetbook.UseCase(name: 'Interactive', type: AsyncStorageInMemory)
Widget buildAsyncStorageInMemoryInteractive(BuildContext context) =>
    _buildDemo(context, createStorage: AsyncStorageInMemory.new);

/// [AsyncStorage], whose values are still there after a restart.
///
/// It writes to the device's preferences, but only when a button is pressed.
@widgetbook.UseCase(name: 'On Device', type: AsyncStorage)
Widget buildAsyncStorageOnDevice(BuildContext context) =>
    _buildDemo(context, createStorage: AsyncStorage.new);

Widget _buildDemo(
  BuildContext context, {
  required AsyncStorageAbstract Function() createStorage,
}) {
  final storageKey = context.knobs.string(
    label: 'Key',
    initialValue: _defaultKey,
  );
  final value = context.knobs.string(label: 'Value', initialValue: 'Hello');

  return _StorageDemo(
    createStorage: createStorage,
    storageKey: storageKey,
    value: value,
  );
}

/// Buttons for each [AsyncStorageAbstract] call, above the last result.
class _StorageDemo extends StatefulWidget {
  const new({
    required this.createStorage,
    required this.storageKey,
    required this.value,
  });

  /// Called once, so that the storage outlives a change of knob.
  final AsyncStorageAbstract Function() createStorage;

  final String storageKey;
  final String value;

  @override
  State<_StorageDemo> createState() => _StorageDemoState();
}

class _StorageDemoState extends State<_StorageDemo> {
  late final AsyncStorageAbstract _storage = widget.createStorage();

  String _result = 'Press a button';

  Future<void> _set() async {
    await _storage.setString(widget.storageKey, value: widget.value);
    _report('setString: stored "${widget.value}"');
  }

  Future<void> _get() async {
    final value = await _storage.getString(widget.storageKey);
    _report('getString: ${value == null ? 'null' : '"$value"'}');
  }

  Future<void> _clear() async {
    await _storage.clear(widget.storageKey);
    _report('clear: done');
  }

  void _report(String result) {
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) => _Stage(
    children: [
      Text('Key: ${widget.storageKey}', textAlign: TextAlign.center),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(onPressed: _set, child: const Text('setString')),
          FilledButton.tonal(onPressed: _get, child: const Text('getString')),
          OutlinedButton(onPressed: _clear, child: const Text('clear')),
        ],
      ),
      Text(_result, style: Theme.of(context).textTheme.titleMedium),
    ],
  );
}

/// Scrolling backdrop that supplies the [Material] ancestor and a bounded
/// width.
class _Stage extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}
