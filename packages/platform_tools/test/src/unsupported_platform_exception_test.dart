// packages/platform_tools/test/src/unsupported_platform_exception_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_tools/platform_tools.dart'
    show OSPlatform, UnsupportedPlatformException;

void main() {
  group('UnsupportedPlatformException', () {
    // The loop variable keeps these instances non-const, so equality is
    // decided by value rather than by canonicalised identity.
    for (final platform in OSPlatform.values) {
      group('for $platform', () {
        test('carries the platform', () {
          expect(
            UnsupportedPlatformException(platform).platform,
            equals(platform),
          );
        });

        test('names the platform in toString', () {
          expect(
            UnsupportedPlatformException(platform).toString(),
            equals(
              'UnsupportedPlatformException: ${platform.name} is not supported',
            ),
          );
        });

        test('equals a separate instance with the same hashCode', () {
          final first = UnsupportedPlatformException(platform);
          final second = UnsupportedPlatformException(platform);

          expect(identical(first, second), isFalse);
          expect(first, equals(second));
          expect(first.hashCode, equals(second.hashCode));
        });
      });
    }

    test('equals itself', () {
      const exception = UnsupportedPlatformException(OSPlatform.android);

      expect(exception == exception, isTrue);
    });

    test('differs from an exception for another platform', () {
      expect(
        const UnsupportedPlatformException(OSPlatform.android),
        isNot(equals(const UnsupportedPlatformException(OSPlatform.iOS))),
      );
    });

    test('differs from an object of another type', () {
      const Object exception = UnsupportedPlatformException(OSPlatform.android);

      expect(exception == OSPlatform.android, isFalse);
    });

    test('can be caught as an Exception', () {
      expect(
        () => throw const UnsupportedPlatformException(OSPlatform.web),
        throwsA(isA<Exception>()),
      );
    });
  });
}
