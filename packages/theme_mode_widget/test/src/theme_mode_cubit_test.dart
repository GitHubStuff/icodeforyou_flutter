// packages/theme_mode_widget/test/src/theme_mode_cubit_test.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:test/test.dart';

import '../../lib/theme_mode_widget.dart' show ThemeModeCubit;

final class _MemoryStorage implements AsyncStorageAbstract {
  final Map<String, String> _values = {};

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, {required String value}) async {
    _values[key] = value;
  }
}

void main() {
  group('ThemeModeCubit', () {
    late ThemeModeCubit cubit;

    setUp(() {
      cubit = ThemeModeCubit(storage: _MemoryStorage());
    });

    tearDown(() => cubit.close());

    test('can be instantiated', () {
      expect(cubit, isA<ThemeModeCubit>());
    });
  });
}
