// packages/async_storage/test/async_storage_test.dart

import 'package:test/test.dart';

import '../../lib/async_storage.dart' show AsyncStorage;

void main() {
  group('AsyncStorage', () {
    late AsyncStorage asyncStorage;

    setUp(() {
      asyncStorage = AsyncStorage();
    });

    test('can be instantiated', () {
      expect(asyncStorage, isA<AsyncStorage>());
    });
  });
}
