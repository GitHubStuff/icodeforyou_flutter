// packages/custom_errors/test/src/already_initialized_error_test.dart

import 'package:custom_errors/src/already_initialized_error.dart';
import 'package:test/test.dart';

void main() {
  group('AlreadyInitializedError', () {
    test('can be instantiated with a message', () {
      final error = AlreadyInitializedError('ThemeModeRegistry');

      expect(error.message, equals('ThemeModeRegistry'));
      expect(error, isA<Error>());
    });

    test('toString formats correctly with the provided message', () {
      final error = AlreadyInitializedError('ThemeModeRegistry');

      expect(
        error.toString(),
        equals(
          'AlreadyInitializedError: ThemeModeRegistry has been initialized '
          'already',
        ),
      );
    });

    test('toString keeps an empty message intact', () {
      final error = AlreadyInitializedError('');

      expect(
        error.toString(),
        equals('AlreadyInitializedError:  has been initialized already'),
      );
    });

    test('can be thrown and matched by type and message', () {
      expect(
        () => throw AlreadyInitializedError('ThemeModeRegistry'),
        throwsA(
          isA<AlreadyInitializedError>().having(
            (AlreadyInitializedError error) => error.message,
            'message',
            'ThemeModeRegistry',
          ),
        ),
      );
    });
  });
}
