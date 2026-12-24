// packages/platform_tools/test/src/os_platform_test.dart

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_tools/platform_tools.dart' show OSPlatform;

const Map<TargetPlatform, OSPlatform> _osPlatformByTarget = {
  TargetPlatform.android: OSPlatform.android,
  TargetPlatform.fuchsia: OSPlatform.fuchsia,
  TargetPlatform.iOS: OSPlatform.iOS,
  TargetPlatform.linux: OSPlatform.linux,
  TargetPlatform.macOS: OSPlatform.macOS,
  TargetPlatform.windows: OSPlatform.windows,
};

const Set<OSPlatform> _mobilePlatforms = {OSPlatform.android, OSPlatform.iOS};

void main() {
  group('OSPlatform', () {
    tearDown(() {
      OSPlatform.override();
      debugDefaultTargetPlatformOverride = null;
    });

    group('current', () {
      test('the expected mapping covers every TargetPlatform', () {
        expect(
          _osPlatformByTarget.keys,
          unorderedEquals(TargetPlatform.values),
        );
      });

      for (final MapEntry(key: target, value: expected)
          in _osPlatformByTarget.entries) {
        test('resolves TargetPlatform.${target.name} to $expected', () {
          debugDefaultTargetPlatformOverride = target;

          expect(OSPlatform.current, equals(expected));
        });
      }
    });

    group('override', () {
      for (final platform in OSPlatform.values) {
        test('forces current to $platform', () {
          OSPlatform.override(to: platform);

          expect(OSPlatform.current, equals(platform));
        });
      }

      test('takes precedence over the target platform', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.linux;

        OSPlatform.override(to: OSPlatform.iOS);

        expect(OSPlatform.current, equals(OSPlatform.iOS));
      });

      test('replaces a previous override', () {
        OSPlatform.override(to: OSPlatform.web);

        OSPlatform.override(to: OSPlatform.windows);

        expect(OSPlatform.current, equals(OSPlatform.windows));
      });

      test('restores runtime resolution when called without an argument', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        OSPlatform.override(to: OSPlatform.fuchsia);

        OSPlatform.override();

        expect(OSPlatform.current, equals(OSPlatform.macOS));
      });
    });

    group('isMobile', () {
      for (final platform in OSPlatform.values) {
        final expected = _mobilePlatforms.contains(platform);

        test('returns $expected for $platform', () {
          OSPlatform.override(to: platform);

          expect(OSPlatform.isMobile(), equals(expected));
        });
      }

      test('follows the target platform when no override is set', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        expect(OSPlatform.isMobile(), isTrue);

        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        expect(OSPlatform.isMobile(), isFalse);
      });
    });
  });
}
