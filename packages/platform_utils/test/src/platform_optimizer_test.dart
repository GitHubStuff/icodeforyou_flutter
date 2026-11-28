// packages/platform_utils/test/src/platform_optimizer_test.dart

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_tools/platform_tools.dart'
    show OSPlatform, UnsupportedPlatformException;
import 'package:platform_utils/platform_utils.dart'
    show FrameRefreshRate, PlatformOptimizer;

/// The tuning values [PlatformOptimizer] must hand out for one platform.
typedef _Tuning = ({
  int particleCountAt100,
  double particleStep,
  bool isHighPerformance,
});

void main() {
  const mobile = (
    particleCountAt100: 60,
    particleStep: 2.0,
    isHighPerformance: false,
  );
  const web = (
    particleCountAt100: 80,
    particleStep: 2.5,
    isHighPerformance: false,
  );
  const desktop = (
    particleCountAt100: 120,
    particleStep: 1.5,
    isHighPerformance: true,
  );

  /// Every supported platform and the tuning it must resolve to.
  const expectedTuning = <OSPlatform, _Tuning>{
    OSPlatform.android: mobile,
    OSPlatform.iOS: mobile,
    OSPlatform.web: web,
    OSPlatform.linux: desktop,
    OSPlatform.macOS: desktop,
    OSPlatform.windows: desktop,
  };

  /// What every platform-consulting member must throw on Fuchsia.
  final throwsUnsupportedFuchsia = throwsA(
    equals(const UnsupportedPlatformException(OSPlatform.fuchsia)),
  );

  /// Sets the test display's refresh rate to [refreshRate] and has
  /// [optimizer] resolve its frame rate from that display.
  Future<void> resolveAt(
    WidgetTester tester,
    PlatformOptimizer optimizer,
    double refreshRate,
  ) async {
    tester.view.display.refreshRate = refreshRate;
    addTearDown(tester.view.display.resetRefreshRate);

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          optimizer.resolveFrameRate(context);
          return const SizedBox.shrink();
        },
      ),
    );
  }

  group('PlatformOptimizer', () {
    // The platform override is static and outlives a test case; always
    // clear it.
    tearDown(OSPlatform.override);

    test('the expectation table covers every supported platform', () {
      expect(
        expectedTuning.keys.toSet(),
        equals(
          OSPlatform.values.toSet().difference({OSPlatform.fuchsia}),
        ),
      );
    });

    group('with an injected platform', () {
      for (final MapEntry(key: platform, value: tuning)
          in expectedTuning.entries) {
        group('(${platform.name})', () {
          late PlatformOptimizer optimizer;

          setUp(() => optimizer = PlatformOptimizer(platform: platform));

          test('calculateOptimalParticleCount scales with the tier', () {
            expect(
              optimizer.calculateOptimalParticleCount(100),
              equals(tuning.particleCountAt100),
            );
          });

          test('calculateOptimalParticleCount is 0 for a zero width', () {
            expect(optimizer.calculateOptimalParticleCount(0), equals(0));
          });

          test('calculateParticleStep returns the tier step', () {
            expect(
              optimizer.calculateParticleStep(),
              equals(tuning.particleStep),
            );
          });

          test('isHighPerformanceModeEnabled returns the tier flag', () {
            expect(
              optimizer.isHighPerformanceModeEnabled(),
              equals(tuning.isHighPerformance),
            );
          });

          test('getCurrentPlatformName returns the platform name', () {
            expect(optimizer.getCurrentPlatformName(), equals(platform.name));
          });

          test('ignores the ambient platform override', () {
            OSPlatform.override(to: OSPlatform.fuchsia);

            expect(optimizer.getCurrentPlatformName(), equals(platform.name));
            expect(
              optimizer.calculateParticleStep(),
              equals(tuning.particleStep),
            );
          });
        });
      }
    });

    group('calculateOptimalParticleCount rounding', () {
      test('rounds a mobile budget to the nearest whole particle', () {
        final optimizer = PlatformOptimizer(platform: OSPlatform.android);

        // 12 * 0.6 = 7.2 and 13 * 0.6 = 7.8.
        expect(optimizer.calculateOptimalParticleCount(12), equals(7));
        expect(optimizer.calculateOptimalParticleCount(13), equals(8));
      });

      test('rounds a web budget to the nearest whole particle', () {
        final optimizer = PlatformOptimizer(platform: OSPlatform.web);

        // 3 * 0.8 = 2.4 and 2 * 0.8 = 1.6.
        expect(optimizer.calculateOptimalParticleCount(3), equals(2));
        expect(optimizer.calculateOptimalParticleCount(2), equals(2));
      });

      test('rounds a desktop budget to the nearest whole particle', () {
        final optimizer = PlatformOptimizer(platform: OSPlatform.macOS);

        // 2 * 1.2 = 2.4 and 3 * 1.2 = 3.6.
        expect(optimizer.calculateOptimalParticleCount(2), equals(2));
        expect(optimizer.calculateOptimalParticleCount(3), equals(4));
      });

      test('desktop renders more than web, and web more than mobile', () {
        final mobileCount = PlatformOptimizer(
          platform: OSPlatform.iOS,
        ).calculateOptimalParticleCount(500);
        final webCount = PlatformOptimizer(
          platform: OSPlatform.web,
        ).calculateOptimalParticleCount(500);
        final desktopCount = PlatformOptimizer(
          platform: OSPlatform.linux,
        ).calculateOptimalParticleCount(500);

        expect(webCount, greaterThan(mobileCount));
        expect(desktopCount, greaterThan(webCount));
      });
    });

    group('on fuchsia', () {
      late PlatformOptimizer optimizer;

      setUp(() {
        optimizer = PlatformOptimizer(platform: OSPlatform.fuchsia);
      });

      test('calculateOptimalParticleCount throws', () {
        expect(
          () => optimizer.calculateOptimalParticleCount(100),
          throwsUnsupportedFuchsia,
        );
      });

      test('calculateParticleStep throws', () {
        expect(optimizer.calculateParticleStep, throwsUnsupportedFuchsia);
      });

      test('isHighPerformanceModeEnabled throws', () {
        expect(
          optimizer.isHighPerformanceModeEnabled,
          throwsUnsupportedFuchsia,
        );
      });

      test('getCurrentPlatformName throws', () {
        expect(optimizer.getCurrentPlatformName, throwsUnsupportedFuchsia);
      });

      test('the thrown exception names fuchsia', () {
        expect(
          optimizer.getCurrentPlatformName,
          throwsA(
            isA<UnsupportedPlatformException>().having(
              (exception) => exception.platform,
              'platform',
              OSPlatform.fuchsia,
            ),
          ),
        );
      });

      test('calculateOptimalFrameRate does not consult the platform', () {
        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });
    });

    group('without an injected platform', () {
      late PlatformOptimizer optimizer;

      setUp(() => optimizer = PlatformOptimizer());

      test('resolves every supported platform at call time', () {
        for (final MapEntry(key: platform, value: tuning)
            in expectedTuning.entries) {
          OSPlatform.override(to: platform);

          expect(
            optimizer.calculateOptimalParticleCount(100),
            equals(tuning.particleCountAt100),
            reason: '${platform.name} particle count',
          );
          expect(
            optimizer.calculateParticleStep(),
            equals(tuning.particleStep),
            reason: '${platform.name} particle step',
          );
          expect(
            optimizer.isHighPerformanceModeEnabled(),
            equals(tuning.isHighPerformance),
            reason: '${platform.name} high-performance flag',
          );
          expect(
            optimizer.getCurrentPlatformName(),
            equals(platform.name),
            reason: '${platform.name} name',
          );
        }
      });

      test('throws for fuchsia resolved at call time', () {
        OSPlatform.override(to: OSPlatform.fuchsia);

        expect(
          () => optimizer.calculateOptimalParticleCount(100),
          throwsUnsupportedFuchsia,
        );
        expect(optimizer.calculateParticleStep, throwsUnsupportedFuchsia);
        expect(
          optimizer.isHighPerformanceModeEnabled,
          throwsUnsupportedFuchsia,
        );
        expect(optimizer.getCurrentPlatformName, throwsUnsupportedFuchsia);
      });

      test('falls back to the runtime platform when nothing overrides', () {
        expect(
          optimizer.getCurrentPlatformName(),
          equals(OSPlatform.current.name),
        );
      });
    });

    group('calculateOptimalFrameRate', () {
      test('falls back to 60 fps before the display is resolved', () {
        expect(
          PlatformOptimizer(
            platform: OSPlatform.android,
          ).calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });
    });

    group('resolveFrameRate', () {
      late PlatformOptimizer optimizer;

      setUp(() => optimizer = PlatformOptimizer(platform: OSPlatform.iOS));

      testWidgets('caches a 120 Hz display as 8333 microseconds', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 120);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps120.duration),
        );
      });

      testWidgets('caches a 90 Hz display as 11111 microseconds', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 90);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps90.duration),
        );
      });

      testWidgets('caches a 60 Hz display as 16667 microseconds', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 60);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      testWidgets('caches a 24 Hz display as 41667 microseconds', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 24);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps24.duration),
        );
      });

      testWidgets('rounds a fractional refresh rate', (tester) async {
        await resolveAt(tester, optimizer, 59.94);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(const Duration(microseconds: 16683)),
        );
      });

      testWidgets('a later resolution replaces the cached duration', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 120);
        await resolveAt(tester, optimizer, 90);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps90.duration),
        );
      });

      testWidgets('falls back to 60 fps for a zero refresh rate', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 0);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      testWidgets('falls back to 60 fps for a negative refresh rate', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, -60);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      testWidgets('falls back to 60 fps for an infinite refresh rate', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, double.infinity);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      testWidgets('falls back to 60 fps for a NaN refresh rate', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, double.nan);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      testWidgets('an unusable refresh rate clears an earlier resolution', (
        tester,
      ) async {
        await resolveAt(tester, optimizer, 120);
        await resolveAt(tester, optimizer, 0);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      testWidgets('caches per instance', (tester) async {
        final other = PlatformOptimizer(platform: OSPlatform.iOS);

        await resolveAt(tester, optimizer, 120);

        expect(
          optimizer.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps120.duration),
        );
        expect(
          other.calculateOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });
    });

    group('static convenience methods', () {
      test('getOptimalFrameRate returns the 60 fps fallback', () {
        expect(
          PlatformOptimizer.getOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      test('getOptimalParticleCount follows the platform override', () {
        for (final MapEntry(key: platform, value: tuning)
            in expectedTuning.entries) {
          OSPlatform.override(to: platform);

          expect(
            PlatformOptimizer.getOptimalParticleCount(100),
            equals(tuning.particleCountAt100),
            reason: platform.name,
          );
        }
      });

      test('getParticleStep follows the platform override', () {
        for (final MapEntry(key: platform, value: tuning)
            in expectedTuning.entries) {
          OSPlatform.override(to: platform);

          expect(
            PlatformOptimizer.getParticleStep(),
            equals(tuning.particleStep),
            reason: platform.name,
          );
        }
      });

      test('shouldUseHighPerformanceMode follows the platform override', () {
        for (final MapEntry(key: platform, value: tuning)
            in expectedTuning.entries) {
          OSPlatform.override(to: platform);

          expect(
            PlatformOptimizer.shouldUseHighPerformanceMode(),
            equals(tuning.isHighPerformance),
            reason: platform.name,
          );
        }
      });

      test('getPlatformName follows the platform override', () {
        for (final platform in expectedTuning.keys) {
          OSPlatform.override(to: platform);

          expect(
            PlatformOptimizer.getPlatformName(),
            equals(platform.name),
          );
        }
      });

      test('every platform-consulting static throws on fuchsia', () {
        OSPlatform.override(to: OSPlatform.fuchsia);

        expect(
          () => PlatformOptimizer.getOptimalParticleCount(100),
          throwsUnsupportedFuchsia,
        );
        expect(PlatformOptimizer.getParticleStep, throwsUnsupportedFuchsia);
        expect(
          PlatformOptimizer.shouldUseHighPerformanceMode,
          throwsUnsupportedFuchsia,
        );
        expect(PlatformOptimizer.getPlatformName, throwsUnsupportedFuchsia);
      });

      test('getOptimalFrameRate does not throw on fuchsia', () {
        OSPlatform.override(to: OSPlatform.fuchsia);

        expect(
          PlatformOptimizer.getOptimalFrameRate(),
          equals(FrameRefreshRate.fps60.duration),
        );
      });
    });
  });
}
