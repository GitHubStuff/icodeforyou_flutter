// packages/custom_errors/test/src/plugin_error_test.dart

import 'package:custom_errors/src/plugin_error.dart';
import 'package:test/test.dart';

void main() {
  group('PluginError', () {
    test('can be instantiated with a message', () {
      final error = PluginError('status_bar_ios.setHidden');

      expect(error.message, equals('status_bar_ios.setHidden'));
      expect(error, isA<Error>());
    });

    test('toString formats correctly with the provided message', () {
      final error = PluginError('status_bar_ios.setHidden');

      expect(
        error.toString(),
        equals('PluginError: status_bar_ios.setHidden faulted on call'),
      );
    });

    test('toString keeps an empty message intact', () {
      final error = PluginError('');

      expect(error.toString(), equals('PluginError:  faulted on call'));
    });

    test('can be thrown and matched by type and message', () {
      expect(
        () => throw PluginError('status_bar_ios.setHidden'),
        throwsA(
          isA<PluginError>().having(
            (PluginError error) => error.message,
            'message',
            'status_bar_ios.setHidden',
          ),
        ),
      );
    });
  });
}
