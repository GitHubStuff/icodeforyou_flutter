# platform_utils

Form-factor, orientation, spacing, and frame-pacing utilities for Flutter
apps. The package's organizing idea is separation of questions: each type
answers exactly one — *which layout strategy?* (`FormFactor`), *which way
is the window facing?* (`OrientationFactor`), *how far apart?*
(`DipScale`), *how long is a frame?* (`FrameRefreshRate`), *how hard can
this platform be pushed?* (`PlatformOptimizer`). The question *what OS?*
is deliberately not answered here: it belongs to `OSPlatform` in the
`platform_tools` package, which this package consumes. Nothing here holds
state a widget tree must provide; everything resolves from the
framework's own signals, with debug-only overrides for tests and
previews.

## Structure

```
lib/
├── platform_utils.dart              # Public barrel
└── src/
    ├── form_factor.dart             # FormFactor enum — which layout?
    ├── orientation_factor.dart      # OrientationFactor resolver
    ├── dip_scale.dart               # DipScale constants, Spacing typedef
    ├── frame_refresh.dart           # FrameRefreshRate enum
    └── platform_optimizer.dart      # PlatformOptimizer tuning values
test/
├── analysis_options.yaml
└── src/
    ├── form_factor_test.dart
    ├── orientation_factor_test.dart
    ├── dip_scale_test.dart
    ├── frame_refresh_test.dart
    └── platform_optimizer_test.dart
```

The barrel exports `DipScale`, `Spacing`, `FormFactor`,
`FrameRefreshRate`, `OrientationFactor`, and `PlatformOptimizer`. Test
files mirror the `lib/src/` layout and import the barrel.

## FormFactor — which layout strategy?

Describes the *rendering target*, as opposed to the operating system:
`phone`, `tablet`, `desktop`, `web`.

- **`FormFactor.of(context)`** resolves from the ambient `MediaQuery`
  (via `MediaQuery.sizeOf`, so callers rebuild on resize and rotation).
- **`FormFactor.from(size)`** is the pure-geometry core, unit-testable
  without a widget tree. Resolution order: debug override → `web` when
  compiled for the browser → `desktop` for native desktop OSes (Linux,
  macOS, Windows) → `desktop` for any native window ≥ 1024 logical pixels
  wide (the Material 3 "expanded" boundary) → `tablet` when the shortest
  side is ≥ 600 logical pixels (Android's `sw600dp` convention) →
  `phone`.
- **`FormFactor.setFormFactor({to})`** — debug-only override,
  assert-stripped in release. It beats every runtime signal *including*
  `kIsWeb`, so the phone/tablet/desktop paths can be previewed inside a
  debug web build. Call with no argument to clear.
- Convenience getters: `isPhone`, `isTablet`, `isDesktop`, `isWeb`.
  Exactly one is true for any value.

`web` is its own factor: browser deployments get one rendering path
regardless of window geometry; the breakpoints apply only to native
platforms. The desktop breakpoint reads *width*, so a tall, narrow window
on a mobile platform never resolves as `desktop`.

```dart
if (FormFactor.of(context).isTablet) {
  return const TwoPaneLayout();
}
```

## OrientationFactor — which way is the window facing?

Resolves Flutter's own `Orientation` enum rather than defining a parallel
one, so results plug directly into `OrientationBuilder`, `MediaQuery`,
and every other framework API without conversion. Because `Orientation`
is a framework type, the resolver statics live on this holder class
instead of the enum itself — otherwise the same shape as `FormFactor`.

- **`OrientationFactor.of(context)`** — from the ambient `MediaQuery`.
- **`OrientationFactor.from(size)`** — pure geometry: landscape iff the
  window is wider than it is tall; a square window is portrait, matching
  `MediaQueryData.orientation`. Reflects the *window*, not the device
  sensor — a tall desktop window is portrait.
- **`OrientationFactor.setOrientation({to})`** — debug-only override,
  assert-stripped in release. Call with no argument to clear.

```dart
if (OrientationFactor.of(context) == Orientation.landscape) {
  return const SideBySideLayout();
}
```

## DipScale — how far apart?

The app's spacing scale in logical pixels, on an 8pt grid with 4pt
half-steps and a 12pt comfortable mid-step for the common "8 is tight, 16
is loose" case:

| Constant | Value | Use |
| --- | --- | --- |
| `none` | 0 | No space |
| `xs` | 4 | Hairline / tight nudges |
| `sm` | 8 | Compact spacing |
| `smd` | 12 | Comfortable mid-step |
| `md` | 16 | Standard spacing |
| `lg` | 24 | Group separation |
| `xl` | 32 | Section separation |
| `xxl` | 48 | Large section separation |

Every value is divisible by 4, so spacing stays whole across 1.5x/2x/3x
display densities with no subpixel rounding, and the scale is strictly
ascending. Use these instead of literal numbers so the whole app's rhythm
can be retuned from one place. The `Spacing` typedef (an alias of
`double`) documents intent at call sites.

`DipScale` is a namespace: `abstract final` already prevents it from
being instantiated, extended, or implemented, so it declares no
constructor.

```dart
const Spacing gap = DipScale.md;
```

## FrameRefreshRate — how long is a frame?

Common display refresh rates paired with precomputed per-frame budgets,
so animation code never divides per frame: `fps24` (~41.667 ms), `fps60`
(~16.667 ms), `fps90` (~11.111 ms), `fps120` (~8.333 ms). Each value
carries `fps`, `microseconds` (one second divided by `fps`, rounded to
the nearest whole microsecond), and a `duration` getter.
`FrameRefreshRate.preset` is the default 60fps interval.

```dart
Timer.periodic(FrameRefreshRate.fps120.duration, (_) => advanceFrame());
```

## PlatformOptimizer — how hard can this platform be pushed?

Centralizes the per-platform decisions that affect rendering cost.
Instance methods operate against an injectable `OSPlatform` for
deterministic unit tests; static counterparts (`getOptimalFrameRate`,
`getOptimalParticleCount`, `getParticleStep`,
`shouldUseHighPerformanceMode`, `getPlatformName`) delegate to a shared
default instance that resolves the platform at call time — which means
the statics also honor `OSPlatform.override`.

```dart
final optimizer = PlatformOptimizer();
final count = optimizer.calculateOptimalParticleCount(width);
final step = optimizer.calculateParticleStep();
```

**Frame pacing** is two-phase: call `resolveFrameRate(context)` once the
tree is attached to a view (`didChangeDependencies` is the canonical
site) to read and cache the display's actual refresh rate; until then,
`calculateOptimalFrameRate()` falls back to `FrameRefreshRate.fps60`. A
display that cannot report a usable rate (zero, negative, or non-finite)
clears the cache and restores the fallback. Frame pacing is a property of
the display, not of the operating system, so it never consults the
platform. The cache is per instance, and the shared default instance is
private — so the static `getOptimalFrameRate()` always returns the 60fps
fallback; hold your own instance when the real refresh rate matters.

**Particle tuning** scales with rendering headroom. Every supported
platform maps onto one of three tiers, in a single exhaustive `switch`:

| Tier | Platforms | Particle count | Step (px/frame) |
| --- | --- | --- | --- |
| Desktop | Linux, macOS, Windows | 1.2 × width | 1.5 (finest) |
| Web | Any browser | 0.8 × width | 2.5 (coarsest) |
| Mobile | Android, iOS | 0.6 × width | 2.0 |

**`isHighPerformanceModeEnabled()`** is true only for the desktop tier —
web is excluded even when the browser runs on a desktop OS.

**`fuchsia`** is recognized but unsupported: every member that consults
the platform — particle count, particle step, high-performance mode, and
platform name, in both instance and static form — throws
`UnsupportedPlatformException` (from `platform_tools`) carrying
`OSPlatform.fuchsia`, deliberately, so adding real Fuchsia behavior is a
conscious decision rather than a silent default.

## Testing conventions

Three pieces of static override state can leak between test cases, so
every test file that touches one clears it in `tearDown` —
`FormFactor.setFormFactor()`, `OrientationFactor.setOrientation()`,
`OSPlatform.override()`, and `debugDefaultTargetPlatformOverride = null`.
Setting `debugDefaultTargetPlatformOverride` directly is safe only in
plain `test()` bodies; `testWidgets` bodies must use
`variant: TargetPlatformVariant.only(...)` instead, because the binding
verifies all foundation debug variables are null when the test body ends
— before `tearDown` runs.

`PlatformOptimizer` needs neither mechanism for most tests: inject the
platform through the constructor. `OSPlatform.override` is reserved for
the statics and for the no-injection path. Display refresh rates are
driven through `tester.view.display.refreshRate`.

Three places are excluded from coverage:

- One `// coverage:ignore-line` on the `kIsWeb` early return in
  `FormFactor.from` — const-false in VM test runs, real code on web
  builds.
- Two `// coverage:ignore-start` / `// coverage:ignore-end` fences, around
  the `const` constructors of `FrameRefreshRate` and the private
  `_RenderTier` enum. Enum values are canonicalized at compile time, so
  those constructors never execute at runtime and record zero hits.

`DipScale` and `OrientationFactor` need no fence: they declare no
constructor at all. With those markers honored by the coverage tooling,
every remaining line is exercised by the suite.

## Dependencies

Flutter (`foundation` and `widgets`) and the workspace package
`platform_tools` (`OSPlatform`, `UnsupportedPlatformException`). No
third-party dependencies. Dev dependencies are `flutter_test` and
`icodeforyou_lints`.
