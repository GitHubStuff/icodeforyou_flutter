// packages/haptic_intensity/test/src/haptic_intensity_test.dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The `arguments` of every `HapticFeedback.vibrate` platform call, in order.
  // The impacts and the selection click send a `HapticFeedbackType.*` string;
  // a plain vibrate sends `null`.
  final hapticCalls = <Object?>[];

  const concreteFeedback = <HapticIntensity, Object?>{
    .lightImpact: 'HapticFeedbackType.lightImpact',
    HapticIntensity.mediumImpact: 'HapticFeedbackType.mediumImpact',
    HapticIntensity.heavyImpact: 'HapticFeedbackType.heavyImpact',
    HapticIntensity.selectionClick: 'HapticFeedbackType.selectionClick',
    HapticIntensity.vibrate: null,
    HapticIntensity.successNotification:
        'HapticFeedbackType.successNotification',
    HapticIntensity.warningNotification:
        'HapticFeedbackType.warningNotification',
    HapticIntensity.errorNotification: 'HapticFeedbackType.errorNotification',
  };

  setUp(() {
    hapticCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            hapticCalls.add(call.arguments);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    HapticIntensity.resetPrimaryTarget();
  });

  group('HapticIntensity', () {
    group('primaryTarget', () {
      test('starts as initialPrimaryTarget, which is light', () {
        expect(
          HapticIntensity.initialPrimaryTarget,
          HapticIntensity.lightImpact,
        );
        expect(
          HapticIntensity.primaryTarget,
          HapticIntensity.initialPrimaryTarget,
        );
      });

      test('holds the value it is set to', () {
        HapticIntensity.primaryTarget = HapticIntensity.heavyImpact;

        expect(HapticIntensity.primaryTarget, HapticIntensity.heavyImpact);
      });

      test('accepts none', () {
        HapticIntensity.primaryTarget = HapticIntensity.none;

        expect(HapticIntensity.primaryTarget, HapticIntensity.none);
      });

      test('throws an ArgumentError for primary and keeps the old value', () {
        HapticIntensity.primaryTarget = HapticIntensity.mediumImpact;

        expect(
          () => HapticIntensity.primaryTarget = HapticIntensity.primary,
          throwsA(
            isA<ArgumentError>()
                .having(
                  (e) => e.invalidValue,
                  'invalidValue',
                  HapticIntensity.primary,
                )
                .having((e) => e.name, 'name', 'value'),
          ),
        );
        expect(HapticIntensity.primaryTarget, HapticIntensity.mediumImpact);
      });
    });

    group('resetPrimaryTarget', () {
      test('restores initialPrimaryTarget', () {
        HapticIntensity.primaryTarget = HapticIntensity.vibrate;

        HapticIntensity.resetPrimaryTarget();

        expect(
          HapticIntensity.primaryTarget,
          HapticIntensity.initialPrimaryTarget,
        );
      });
    });

    group('resolve', () {
      for (final intensity in HapticIntensity.values) {
        if (intensity == HapticIntensity.primary) continue;

        test('${intensity.name} resolves to itself', () {
          expect(intensity.resolve(), intensity);
        });
      }

      test('primary resolves to the current primaryTarget', () {
        expect(
          HapticIntensity.primary.resolve(),
          HapticIntensity.initialPrimaryTarget,
        );

        HapticIntensity.primaryTarget = HapticIntensity.selectionClick;

        expect(
          HapticIntensity.primary.resolve(),
          HapticIntensity.selectionClick,
        );
      });
    });

    group('trigger', () {
      for (final MapEntry(key: intensity, value: arguments)
          in concreteFeedback.entries) {
        test('${intensity.name} fires its own platform feedback once', () {
          intensity.trigger();

          expect(hapticCalls, [arguments]);
        });
      }

      test('none fires nothing', () {
        HapticIntensity.none.trigger();

        expect(hapticCalls, isEmpty);
      });

      for (final MapEntry(key: target, value: arguments)
          in concreteFeedback.entries) {
        test('primary fires as ${target.name} when that is the target', () {
          HapticIntensity.primaryTarget = target;

          HapticIntensity.primary.trigger();

          expect(hapticCalls, [arguments]);
        });
      }

      test('primary fires nothing when the target is none', () {
        HapticIntensity.primaryTarget = HapticIntensity.none;

        HapticIntensity.primary.trigger();

        expect(hapticCalls, isEmpty);
      });
    });

    group('wrap', () {
      test('returns null for a null callback', () {
        for (final intensity in HapticIntensity.values) {
          expect(intensity.wrap(null), isNull);
        }
      });

      test('fires the feedback immediately before the callback', () {
        final callsSeenByCallback = <int>[];

        final wrapped = HapticIntensity.mediumImpact.wrap(
          () => callsSeenByCallback.add(hapticCalls.length),
        );

        expect(hapticCalls, isEmpty);

        wrapped!();

        expect(callsSeenByCallback, [1]);
        expect(hapticCalls, ['HapticFeedbackType.mediumImpact']);
      });

      test('fires on every invocation', () {
        var invocations = 0;
        final wrapped = HapticIntensity.lightImpact.wrap(() => invocations++)!;

        wrapped();
        wrapped();

        expect(invocations, 2);
        expect(hapticCalls, [
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.lightImpact',
        ]);
      });

      test('none still runs the callback but fires nothing', () {
        var invocations = 0;

        HapticIntensity.none.wrap(() => invocations++)!();

        expect(invocations, 1);
        expect(hapticCalls, isEmpty);
      });

      test('primary is resolved at each invocation, not at creation', () {
        final wrapped = HapticIntensity.primary.wrap(() {})!;

        wrapped();
        HapticIntensity.primaryTarget = HapticIntensity.heavyImpact;
        wrapped();

        expect(hapticCalls, [
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.heavyImpact',
        ]);
      });
    });

    group('wrapValue', () {
      test('returns null for a null callback', () {
        for (final intensity in HapticIntensity.values) {
          expect(intensity.wrapValue<bool>(null), isNull);
        }
      });

      test('fires the feedback immediately before the callback and passes '
          'the value through', () {
        final received = <bool>[];
        final callsSeenByCallback = <int>[];

        final wrapped = HapticIntensity.selectionClick.wrapValue((bool value) {
          callsSeenByCallback.add(hapticCalls.length);
          received.add(value);
        });

        expect(hapticCalls, isEmpty);

        wrapped!(true);

        expect(received, [true]);
        expect(callsSeenByCallback, [1]);
        expect(hapticCalls, ['HapticFeedbackType.selectionClick']);
      });

      test('fires on every invocation', () {
        final received = <double>[];
        final wrapped = HapticIntensity.vibrate.wrapValue(received.add)!;

        wrapped(0.25);
        wrapped(0.75);

        expect(received, [0.25, 0.75]);
        expect(hapticCalls, [null, null]);
      });

      test('none still runs the callback but fires nothing', () {
        final received = <String>[];

        HapticIntensity.none.wrapValue(received.add)!('a');

        expect(received, ['a']);
        expect(hapticCalls, isEmpty);
      });

      test('primary is resolved at each invocation, not at creation', () {
        final wrapped = HapticIntensity.primary.wrapValue((int _) {})!;

        wrapped(1);
        HapticIntensity.primaryTarget = HapticIntensity.mediumImpact;
        wrapped(2);

        expect(hapticCalls, [
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.mediumImpact',
        ]);
      });
    });
  });
}
