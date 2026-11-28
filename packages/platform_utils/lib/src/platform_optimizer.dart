// packages/platform_utils/lib/src/platform_optimizer.dart

import 'package:flutter/widgets.dart' show BuildContext, View;
import 'package:platform_tools/platform_tools.dart'
    show OSPlatform, UnsupportedPlatformException;
import 'package:platform_utils/src/frame_refresh.dart' show FrameRefreshRate;

/// Provides platform-aware tuning values for animation-heavy widgets.
///
/// [PlatformOptimizer] centralizes the per-platform decisions that affect
/// rendering cost: frame pacing, particle density, and particle step
/// size. Instance methods operate against an injectable [OSPlatform],
/// enabling deterministic unit tests; the static convenience methods
/// delegate to a shared default instance that resolves the platform at
/// call time, so they honor [OSPlatform.override].
///
/// Frame-rate resolution is a two-phase operation. Call
/// [resolveFrameRate] from a widget with access to a [BuildContext]
/// (typically in `didChangeDependencies`) to cache the display's actual
/// refresh rate. Until that happens, [calculateOptimalFrameRate] falls
/// back to [FrameRefreshRate.fps60].
///
/// [OSPlatform.fuchsia] is recognized but unsupported: every member that
/// consults the platform throws an [UnsupportedPlatformException] for
/// it, so adding real Fuchsia behavior is a conscious decision rather
/// than a silent default.
class PlatformOptimizer {
  /// Creates a [PlatformOptimizer].
  ///
  /// `platform` overrides runtime platform detection and exists
  /// primarily for testing. When omitted, every calculation resolves the
  /// platform lazily via [OSPlatform.current].
  PlatformOptimizer({this._platform});

  /// Shared instance backing the static convenience methods.
  static final _default = PlatformOptimizer();

  /// Injected platform override, or `null` to detect at call time.
  final OSPlatform? _platform;

  /// Frame duration cached by [resolveFrameRate], or `null` if the
  /// display refresh rate has not yet been resolved.
  Duration? _cachedFrameRate;

  /// The effective platform: the injected override when present,
  /// otherwise the platform detected at call time.
  OSPlatform get _current => _platform ?? OSPlatform.current;

  /// The rendering tier of the effective platform.
  ///
  /// The single place that maps an [OSPlatform] onto its tuning values.
  /// The `switch` is exhaustive, so a new [OSPlatform] value stops this
  /// getter compiling until it is assigned a tier.
  ///
  /// Throws an [UnsupportedPlatformException] for [OSPlatform.fuchsia].
  _RenderTier get _tier => switch (_current) {
    OSPlatform.android || OSPlatform.iOS => _RenderTier.mobile,
    OSPlatform.fuchsia => throw const UnsupportedPlatformException(
      OSPlatform.fuchsia,
    ),
    OSPlatform.linux ||
    OSPlatform.macOS ||
    OSPlatform.windows => _RenderTier.desktop,
    OSPlatform.web => _RenderTier.web,
  };

  /// Resolves and caches the frame duration from the display hosting
  /// [context].
  ///
  /// Reads the refresh rate of the [View] associated with [context] and
  /// stores the corresponding per-frame [Duration]. Call this once the
  /// widget tree is attached to a view — `didChangeDependencies` is the
  /// canonical site — and before relying on [calculateOptimalFrameRate]
  /// for anything other than the 60fps fallback.
  ///
  /// A display that cannot report a usable refresh rate (zero, negative,
  /// or non-finite) clears the cache, restoring the 60fps fallback.
  void resolveFrameRate(BuildContext context) {
    final refreshRate = View.of(context).display.refreshRate;
    final isUsable = refreshRate.isFinite && refreshRate > 0;
    _cachedFrameRate = isUsable
        ? Duration(
            microseconds: (Duration.microsecondsPerSecond / refreshRate)
                .round(),
          )
        : null;
  }

  /// Returns the optimal per-frame [Duration] for animation ticking.
  ///
  /// Returns the duration cached by [resolveFrameRate] when available,
  /// otherwise falls back to [FrameRefreshRate.fps60]. Frame pacing is a
  /// property of the display, not of the operating system, so this
  /// never consults the platform.
  Duration calculateOptimalFrameRate() =>
      _cachedFrameRate ?? FrameRefreshRate.fps60.duration;

  /// Returns the particle count budget for a widget of [widgetWidth]
  /// logical pixels.
  ///
  /// Density scales with platform rendering headroom: desktop renders
  /// the most particles (1.2× width), web renders fewer (0.8× width),
  /// and mobile renders the fewest (0.6× width).
  ///
  /// Throws an [UnsupportedPlatformException] on [OSPlatform.fuchsia].
  int calculateOptimalParticleCount(double widgetWidth) =>
      (widgetWidth * _tier.particleDensity).round();

  /// Returns the per-frame movement step, in logical pixels, for
  /// particle animation.
  ///
  /// Larger steps trade smoothness for lower cost: web uses the coarsest
  /// step (2.5), mobile a moderate step (2.0), and desktop the finest
  /// step (1.5).
  ///
  /// Throws an [UnsupportedPlatformException] on [OSPlatform.fuchsia].
  double calculateParticleStep() => _tier.particleStep;

  /// Whether the current platform qualifies for high-performance
  /// rendering.
  ///
  /// Returns `true` only for native desktop platforms; web is excluded
  /// even when the browser runs on a desktop operating system.
  ///
  /// Throws an [UnsupportedPlatformException] on [OSPlatform.fuchsia].
  bool isHighPerformanceModeEnabled() => _tier.isHighPerformance;

  /// Returns the display name of the effective platform.
  ///
  /// Throws an [UnsupportedPlatformException] on [OSPlatform.fuchsia].
  String getCurrentPlatformName() => switch (_current) {
    OSPlatform.fuchsia => throw const UnsupportedPlatformException(
      OSPlatform.fuchsia,
    ),
    final supported => supported.name,
  };

  /// Static counterpart of [calculateOptimalFrameRate] using the shared
  /// default instance.
  static Duration getOptimalFrameRate() => _default.calculateOptimalFrameRate();

  /// Static counterpart of [calculateOptimalParticleCount] for a widget
  /// of width [w], using the shared default instance.
  static int getOptimalParticleCount(double w) =>
      _default.calculateOptimalParticleCount(w);

  /// Static counterpart of [calculateParticleStep] using the shared
  /// default instance.
  static double getParticleStep() => _default.calculateParticleStep();

  /// Static counterpart of [isHighPerformanceModeEnabled] using the
  /// shared default instance.
  static bool shouldUseHighPerformanceMode() =>
      _default.isHighPerformanceModeEnabled();

  /// Static counterpart of [getCurrentPlatformName] using the shared
  /// default instance.
  static String getPlatformName() => _default.getCurrentPlatformName();
}

/// The rendering headroom class of a supported platform, carrying the
/// tuning values [PlatformOptimizer] hands out for it.
enum _RenderTier {
  /// Native Android and iOS: the least headroom.
  mobile(particleDensity: 0.6, particleStep: 2, isHighPerformance: false),

  /// Any browser, regardless of the operating system hosting it.
  web(particleDensity: 0.8, particleStep: 2.5, isHighPerformance: false),

  /// Native Linux, macOS, and Windows: the most headroom.
  desktop(particleDensity: 1.2, particleStep: 1.5, isHighPerformance: true),
  ;

  // Enum values are canonicalized at compile time, so this constructor
  // never executes at runtime and records zero LCOV hits.
  // coverage:ignore-start
  const _RenderTier({
    required this.particleDensity,
    required this.particleStep,
    required this.isHighPerformance,
  });
  // coverage:ignore-end

  /// Particles rendered per logical pixel of widget width.
  final double particleDensity;

  /// Per-frame particle movement, in logical pixels.
  final double particleStep;

  /// Whether the tier qualifies for high-performance rendering.
  final bool isHighPerformance;
}
