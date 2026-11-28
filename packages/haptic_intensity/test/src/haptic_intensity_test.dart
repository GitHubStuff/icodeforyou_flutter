// packages/haptic_intensity/test/src/haptic_intensity_test.dart

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final log = <MethodCall>[];

  setUp(() {
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          log.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    HapticIntensity.resetPrimaryTarget();
  });

  /// Flushes the microtask queue so fire-and-forget platform messages land.
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  // This group must stay first, and its first test must stay first: the
  // static initialiser of the backing field only runs (and only records an
  // LCOV hit) when the first access in the isolate is a read, not a write.
  group('HapticIntensity.primaryTarget', () {
    test('starts as initialPrimaryTarget', () {
      expect(
        HapticIntensity.primaryTarget,
        HapticIntensity.initialPrimaryTarget,
      );
      expect(HapticIntensity.initialPrimaryTarget, HapticIntensity.light);
    });

    test('stores a concrete intensity', () {
      HapticIntensity.primaryTarget = HapticIntensity.heavy;
      expect(HapticIntensity.primaryTarget, HapticIntensity.heavy);
    });

    test('accepts none', () {
      HapticIntensity.primaryTarget = HapticIntensity.none;
      expect(HapticIntensity.primaryTarget, HapticIntensity.none);
    });

    test('throws an ArgumentError for primary', () {
      expect(
        () => HapticIntensity.primaryTarget = HapticIntensity.primary,
        throwsArgumentError,
      );
    });

    test('keeps the previous value when primary is rejected', () {
      HapticIntensity.primaryTarget = HapticIntensity.medium;
      expect(
        () => HapticIntensity.primaryTarget = HapticIntensity.primary,
        throwsArgumentError,
      );
      expect(HapticIntensity.primaryTarget, HapticIntensity.medium);
    });
  });

  group('HapticIntensity.resetPrimaryTarget', () {
    test('restores initialPrimaryTarget', () {
      HapticIntensity.primaryTarget = HapticIntensity.heavy;
      HapticIntensity.resetPrimaryTarget();
      expect(
        HapticIntensity.primaryTarget,
        HapticIntensity.initialPrimaryTarget,
      );
    });
  });

  group('HapticIntensity.resolve', () {
    test('every concrete value resolves to itself', () {
      final concrete = HapticIntensity.values.where(
        (value) => value != HapticIntensity.primary,
      );
      for (final value in concrete) {
        expect(value.resolve(), value);
      }
    });

    test('primary resolves to the initial target by default', () {
      expect(
        HapticIntensity.primary.resolve(),
        HapticIntensity.initialPrimaryTarget,
      );
    });

    test('primary resolves to the current primaryTarget', () {
      HapticIntensity.primaryTarget = HapticIntensity.selection;
      expect(HapticIntensity.primary.resolve(), HapticIntensity.selection);
    });

    test('never yields primary', () {
      for (final value in HapticIntensity.values) {
        expect(value.resolve(), isNot(HapticIntensity.primary));
      }
    });
  });

  group('HapticIntensity.trigger', () {
    test('light sends a lightImpact haptic', () async {
      HapticIntensity.light.trigger();
      await flush();
      expect(log.single.method, 'HapticFeedback.vibrate');
      expect(log.single.arguments, 'HapticFeedbackType.lightImpact');
    });

    test('medium sends a mediumImpact haptic', () async {
      HapticIntensity.medium.trigger();
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.mediumImpact');
    });

    test('heavy sends a heavyImpact haptic', () async {
      HapticIntensity.heavy.trigger();
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.heavyImpact');
    });

    test('selection sends a selectionClick haptic', () async {
      HapticIntensity.selection.trigger();
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.selectionClick');
    });

    test('vibrate sends a plain vibrate haptic', () async {
      HapticIntensity.vibrate.trigger();
      await flush();
      expect(log.single.method, 'HapticFeedback.vibrate');
    });

    test('none sends nothing', () async {
      HapticIntensity.none.trigger();
      await flush();
      expect(log, isEmpty);
    });

    test('primary sends the initial target by default', () async {
      HapticIntensity.primary.trigger();
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.lightImpact');
    });

    test('primary sends whatever primaryTarget is set to', () async {
      HapticIntensity.primaryTarget = HapticIntensity.heavy;
      HapticIntensity.primary.trigger();
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.heavyImpact');
    });

    test('primary sends nothing when primaryTarget is none', () async {
      HapticIntensity.primaryTarget = HapticIntensity.none;
      HapticIntensity.primary.trigger();
      await flush();
      expect(log, isEmpty);
    });
  });

  group('HapticIntensity.wrap', () {
    test('returns null for a null callback', () {
      expect(HapticIntensity.light.wrap(null), isNull);
    });

    test('fires the haptic then the callback', () async {
      var called = false;
      final wrapped = HapticIntensity.medium.wrap(() => called = true);
      wrapped!();
      await flush();
      expect(called, isTrue);
      expect(log.single.arguments, 'HapticFeedbackType.mediumImpact');
    });

    test('none still runs the callback without a haptic', () async {
      var called = false;
      final wrapped = HapticIntensity.none.wrap(() => called = true);
      wrapped!();
      await flush();
      expect(called, isTrue);
      expect(log, isEmpty);
    });

    test('primary is resolved at invocation, not at creation', () async {
      final wrapped = HapticIntensity.primary.wrap(() {});
      HapticIntensity.primaryTarget = HapticIntensity.medium;
      wrapped!();
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.mediumImpact');
    });
  });

  group('HapticIntensity.wrapValue', () {
    test('returns null for a null callback', () {
      expect(HapticIntensity.selection.wrapValue<int>(null), isNull);
    });

    test('fires the haptic then forwards the value', () async {
      int? received;
      final wrapped = HapticIntensity.selection.wrapValue<int>(
        (value) => received = value,
      );
      wrapped!(42);
      await flush();
      expect(received, 42);
      expect(log.single.arguments, 'HapticFeedbackType.selectionClick');
    });

    test('primary is resolved at invocation, not at creation', () async {
      final wrapped = HapticIntensity.primary.wrapValue<int>((_) {});
      HapticIntensity.primaryTarget = HapticIntensity.heavy;
      wrapped!(1);
      await flush();
      expect(log.single.arguments, 'HapticFeedbackType.heavyImpact');
    });
  });
}
