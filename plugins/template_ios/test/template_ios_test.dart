// plugins/template_ios/test/template_ios_test.dart

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart'
    show MockPlatformInterfaceMixin;
import 'package:template_ios/template_ios.dart' show TemplateIos;
import 'package:template_ios/template_ios_platform_interface.dart'
    show TemplateIosPlatform;

class _FakeTemplateIosPlatform
    with MockPlatformInterfaceMixin
    implements TemplateIosPlatform {
  _FakeTemplateIosPlatform(this._onGetPlatformVersion);

  final Future<String?> Function() _onGetPlatformVersion;

  int callCount = 0;

  @override
  Future<String?> getPlatformVersion() {
    callCount++;
    return _onGetPlatformVersion();
  }
}

void main() {
  late TemplateIosPlatform originalPlatform;

  setUp(() {
    originalPlatform = TemplateIosPlatform.instance;
  });

  tearDown(() {
    TemplateIosPlatform.instance = originalPlatform;
  });

  _FakeTemplateIosPlatform registerFake(
    Future<String?> Function() onGetPlatformVersion,
  ) {
    final fake = _FakeTemplateIosPlatform(onGetPlatformVersion);
    TemplateIosPlatform.instance = fake;
    return fake;
  }

  group('TemplateIos', () {
    test('implements TemplateIosPlatform', () {
      expect(TemplateIos(), isA<TemplateIosPlatform>());
    });

    group('getPlatformVersion', () {
      test('returns the version from the registered platform', () async {
        final fake = registerFake(() async => 'iOS 26.0');

        final version = await TemplateIos().getPlatformVersion();

        expect(version, 'iOS 26.0');
        expect(fake.callCount, 1);
      });

      test('returns null when the platform reports no value', () async {
        final fake = registerFake(() async => null);

        final version = await TemplateIos().getPlatformVersion();

        expect(version, isNull);
        expect(fake.callCount, 1);
      });

      test('propagates errors thrown by the platform', () async {
        final error = PlatformException(code: 'unavailable');
        final fake = registerFake(() async => throw error);

        await expectLater(
          TemplateIos().getPlatformVersion(),
          throwsA(same(error)),
        );
        expect(fake.callCount, 1);
      });
    });
  });
}
