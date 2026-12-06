// packages/custom_errors/test/src/theme_storage_exception_test.dart

import 'package:custom_errors/src/theme_storage_exception.dart';
import 'package:test/test.dart';

void main() {
  group('ThemeStorageException', () {
    test('can be instantiated with a message', () {
      final exception = ThemeStorageException('ThemeMode write');

      expect(exception.message, equals('ThemeMode write'));
    });

    test('is an Exception and not an Error', () {
      final Object exception = ThemeStorageException('ThemeMode write');

      expect(exception, isA<Exception>());
      expect(exception, isNot(isA<Error>()));
    });

    test('toString formats correctly with the provided message', () {
      final exception = ThemeStorageException('ThemeMode write');

      expect(
        exception.toString(),
        equals('ThemeStorageException: ThemeMode write failed'),
      );
    });

    test('toString keeps an empty message intact', () {
      final exception = ThemeStorageException('');

      expect(
        exception.toString(),
        equals('ThemeStorageException:  failed'),
      );
    });

    test('can be thrown and matched by type and message', () {
      expect(
        () => throw ThemeStorageException('ThemeMode write'),
        throwsA(
          isA<ThemeStorageException>().having(
            (ThemeStorageException exception) => exception.message,
            'message',
            'ThemeMode write',
          ),
        ),
      );
    });

    test('is caught by an on Exception clause', () {
      Object? caught;

      try {
        throw ThemeStorageException('ThemeMode write');
      } on Exception catch (exception) {
        caught = exception;
      }

      expect(caught, isA<ThemeStorageException>());
    });
  });
}
