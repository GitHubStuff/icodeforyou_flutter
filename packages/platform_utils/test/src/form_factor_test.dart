// packages/platform_utils/test/src/form_factor_test.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_utils/platform_utils.dart' show FormFactor;

void main() {
  const phoneSize = Size(400, 800);
  const tabletSize = Size(800, 1280);
  const wideSize = Size(1280, 800);

  const nativeMobilePlatforms = <TargetPlatform>[
    TargetPlatform.android,
    TargetPlatform.iOS,
  ];

  const nativeDesktopPlatforms = <TargetPlatform>[
    TargetPlatform.linux,
    TargetPlatform.macOS,
    TargetPlatform.windows,
  ];

  /// Pumps a [MediaQuery] reporting [size] and returns what
  /// [FormFactor.of] resolves beneath it.
  Future<FormFactor> pumpAndResolve(WidgetTester tester, Size size) async {
    late FormFactor resolved;

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: size),
        child: Builder(
          builder: (context) {
            resolved = FormFactor.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    return resolved;
  }

  group('FormFactor', () {
    // Both pieces of state are static and outlive a test case; always
    // clear them. Plain `test` bodies set
    // `debugDefaultTargetPlatformOverride` directly; `testWidgets` bodies
    // use a `TargetPlatformVariant` instead, because the binding verifies
    // the foundation debug variables before `tearDown` runs.
    tearDown(() {
      FormFactor.setFormFactor();
      debugDefaultTargetPlatformOverride = null;
    });

    group('values', () {
      test('declares phone, tablet, desktop, and web', () {
        expect(
          FormFactor.values,
          equals(const <FormFactor>[
            FormFactor.phone,
            FormFactor.tablet,
            FormFactor.desktop,
            FormFactor.web,
          ]),
        );
      });
    });

    group('from on native mobile platforms', () {
      for (final platform in nativeMobilePlatforms) {
        group('(${platform.name})', () {
          setUp(() => debugDefaultTargetPlatformOverride = platform);

          test('resolves phone for a handset in portrait', () {
            expect(FormFactor.from(phoneSize), equals(FormFactor.phone));
          });

          test('resolves phone for a handset in landscape', () {
            expect(
              FormFactor.from(const Size(800, 400)),
              equals(FormFactor.phone),
            );
          });

          test('resolves phone just under the tablet breakpoint', () {
            expect(
              FormFactor.from(const Size(599.9, 900)),
              equals(FormFactor.phone),
            );
          });

          test('resolves phone for an empty window', () {
            expect(FormFactor.from(Size.zero), equals(FormFactor.phone));
          });

          test('resolves tablet at exactly the tablet breakpoint', () {
            expect(
              FormFactor.from(const Size(600, 900)),
              equals(FormFactor.tablet),
            );
          });

          test('resolves tablet for a tablet in portrait', () {
            expect(FormFactor.from(tabletSize), equals(FormFactor.tablet));
          });

          test('resolves tablet when the shortest side is the height', () {
            expect(
              FormFactor.from(const Size(1000, 600)),
              equals(FormFactor.tablet),
            );
          });

          test('resolves tablet just under the desktop breakpoint', () {
            expect(
              FormFactor.from(const Size(1023.9, 768)),
              equals(FormFactor.tablet),
            );
          });

          test('resolves desktop at exactly the desktop breakpoint', () {
            expect(
              FormFactor.from(const Size(1024, 768)),
              equals(FormFactor.desktop),
            );
          });

          test('resolves desktop for a wide window', () {
            expect(FormFactor.from(wideSize), equals(FormFactor.desktop));
          });

          test('resolves desktop for a wide window with a short side '
              'under the tablet breakpoint', () {
            expect(
              FormFactor.from(const Size(1024, 400)),
              equals(FormFactor.desktop),
            );
          });

          test('does not resolve desktop from height alone', () {
            expect(
              FormFactor.from(const Size(400, 1400)),
              equals(FormFactor.phone),
            );
          });
        });
      }
    });

    group('from on fuchsia', () {
      setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia);

      test('applies the geometry breakpoints like a mobile platform', () {
        expect(FormFactor.from(phoneSize), equals(FormFactor.phone));
        expect(FormFactor.from(tabletSize), equals(FormFactor.tablet));
        expect(FormFactor.from(wideSize), equals(FormFactor.desktop));
      });
    });

    group('from on native desktop platforms', () {
      for (final platform in nativeDesktopPlatforms) {
        group('(${platform.name})', () {
          setUp(() => debugDefaultTargetPlatformOverride = platform);

          test('resolves desktop for a phone-sized window', () {
            expect(FormFactor.from(phoneSize), equals(FormFactor.desktop));
          });

          test('resolves desktop for a tablet-sized window', () {
            expect(FormFactor.from(tabletSize), equals(FormFactor.desktop));
          });

          test('resolves desktop for a wide window', () {
            expect(FormFactor.from(wideSize), equals(FormFactor.desktop));
          });

          test('resolves desktop for an empty window', () {
            expect(FormFactor.from(Size.zero), equals(FormFactor.desktop));
          });
        });
      }
    });

    group('setFormFactor', () {
      test('every value wins over phone geometry on a mobile platform', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;

        for (final formFactor in FormFactor.values) {
          FormFactor.setFormFactor(to: formFactor);

          expect(FormFactor.from(phoneSize), equals(formFactor));
        }
      });

      test('every value wins over a native desktop platform', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;

        for (final formFactor in FormFactor.values) {
          FormFactor.setFormFactor(to: formFactor);

          expect(FormFactor.from(wideSize), equals(formFactor));
        }
      });

      test('a later override replaces an earlier one', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;

        FormFactor.setFormFactor(to: FormFactor.web);
        FormFactor.setFormFactor(to: FormFactor.tablet);

        expect(FormFactor.from(phoneSize), equals(FormFactor.tablet));
      });

      test('calling with no argument clears the override', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;

        FormFactor.setFormFactor(to: FormFactor.desktop);
        FormFactor.setFormFactor();

        expect(FormFactor.from(phoneSize), equals(FormFactor.phone));
      });

      test('passing null clears the override', () {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;

        FormFactor.setFormFactor(to: FormFactor.web);
        // Explicit null is the behaviour under test.
        // ignore: avoid_redundant_argument_values
        FormFactor.setFormFactor(to: null);

        expect(FormFactor.from(tabletSize), equals(FormFactor.tablet));
      });
    });

    group('of', () {
      testWidgets(
        'resolves phone from the ambient MediaQuery',
        (tester) async {
          expect(
            await pumpAndResolve(tester, phoneSize),
            equals(FormFactor.phone),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );

      testWidgets(
        'resolves tablet from the ambient MediaQuery',
        (tester) async {
          expect(
            await pumpAndResolve(tester, tabletSize),
            equals(FormFactor.tablet),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );

      testWidgets(
        'resolves desktop for a wide window on a mobile platform',
        (tester) async {
          expect(
            await pumpAndResolve(tester, wideSize),
            equals(FormFactor.desktop),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );

      testWidgets(
        'resolves desktop on every native desktop platform',
        (tester) async {
          expect(
            await pumpAndResolve(tester, phoneSize),
            equals(FormFactor.desktop),
          );
        },
        variant: TargetPlatformVariant.desktop(),
      );

      testWidgets(
        'resolves again when the MediaQuery size changes',
        (tester) async {
          expect(
            await pumpAndResolve(tester, phoneSize),
            equals(FormFactor.phone),
          );
          expect(
            await pumpAndResolve(tester, tabletSize),
            equals(FormFactor.tablet),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );

      testWidgets(
        'honors the override over the ambient MediaQuery',
        (tester) async {
          FormFactor.setFormFactor(to: FormFactor.web);

          expect(
            await pumpAndResolve(tester, phoneSize),
            equals(FormFactor.web),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.android),
      );
    });

    group('convenience getters', () {
      test('isPhone is true only for phone', () {
        for (final formFactor in FormFactor.values) {
          expect(
            formFactor.isPhone,
            equals(formFactor == FormFactor.phone),
            reason: '${formFactor.name}.isPhone',
          );
        }
      });

      test('isTablet is true only for tablet', () {
        for (final formFactor in FormFactor.values) {
          expect(
            formFactor.isTablet,
            equals(formFactor == FormFactor.tablet),
            reason: '${formFactor.name}.isTablet',
          );
        }
      });

      test('isDesktop is true only for desktop', () {
        for (final formFactor in FormFactor.values) {
          expect(
            formFactor.isDesktop,
            equals(formFactor == FormFactor.desktop),
            reason: '${formFactor.name}.isDesktop',
          );
        }
      });

      test('isWeb is true only for web', () {
        for (final formFactor in FormFactor.values) {
          expect(
            formFactor.isWeb,
            equals(formFactor == FormFactor.web),
            reason: '${formFactor.name}.isWeb',
          );
        }
      });

      test('exactly one getter is true for every value', () {
        for (final formFactor in FormFactor.values) {
          final flags = <bool>[
            formFactor.isPhone,
            formFactor.isTablet,
            formFactor.isDesktop,
            formFactor.isWeb,
          ];

          expect(
            flags.where((flag) => flag),
            hasLength(1),
            reason: '${formFactor.name} must match exactly one getter',
          );
        }
      });
    });
  });
}
