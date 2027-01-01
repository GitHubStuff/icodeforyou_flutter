// packages/haptic_widget/test/src/haptic_widget_test.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter/services.dart' show MethodCall, SystemChannels;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:haptic_widget/haptic_widget.dart'
    show HapticCubit, HapticWidget;
import 'package:material_ui/material_ui.dart';

/// Each row's label, the value it selects, and the haptic it plays.
const _rows = <(String, HapticIntensity, List<String?>)>[
  ('Light', .lightImpact, ['HapticFeedbackType.lightImpact']),
  ('Medium', .mediumImpact, ['HapticFeedbackType.mediumImpact']),
  ('Heavy', .heavyImpact, ['HapticFeedbackType.heavyImpact']),
  ('Selection', .selectionClick, ['HapticFeedbackType.selectionClick']),
  ('Vibrate', HapticIntensity.vibrate, [null]),
  (
    'Success',
    .successNotification,
    ['HapticFeedbackType.successNotification'],
  ),
  (
    'Warning',
    .warningNotification,
    ['HapticFeedbackType.warningNotification'],
  ),
  ('Error', .errorNotification, ['HapticFeedbackType.errorNotification']),
  ('Off', HapticIntensity.none, []),
];

final class _MemoryStorage implements AsyncStorageAbstract {
  final Map<String, String> values = {};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, {required String value}) async =>
      values[key] = value;

  @override
  Future<void> clear(String key) async => values.remove(key);
}

void main() {
  /// The argument of every haptic call the platform received.
  late List<Object?> haptics;

  setUp(HapticIntensity.resetPrimaryTarget);
  tearDown(HapticIntensity.resetPrimaryTarget);

  Future<HapticCubit> pumpPicker(WidgetTester tester) async {
    haptics = [];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall call,
    ) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final cubit = HapticCubit(storage: _MemoryStorage());
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider<HapticCubit>.value(
        value: cubit,
        child: const MaterialApp(
          home: Scaffold(
            body: HapticWidget(
              light: Text('Light'),
              medium: Text('Medium'),
              heavy: Text('Heavy'),
              selection: Text('Selection'),
              vibrate: Text('Vibrate'),
              success: Text('Success'),
              warning: Text('Warning'),
              error: Text('Error'),
              none: Text('Off'),
            ),
          ),
        ),
      ),
    );
    return cubit;
  }

  HapticIntensity? selectedRadio(WidgetTester tester) => tester
      .widget<RadioGroup<HapticIntensity>>(
        find.byType(RadioGroup<HapticIntensity>),
      )
      .groupValue;

  group('HapticWidget', () {
    testWidgets('offers every intensity except primary, in order', (
      tester,
    ) async {
      await pumpPicker(tester);

      final tiles = tester.widgetList<RadioListTile<HapticIntensity>>(
        find.byType(RadioListTile<HapticIntensity>),
      );
      expect(tiles.map((tile) => tile.value), _rows.map((row) => row.$2));
      expect(
        tiles.map((tile) => tile.value).toSet(),
        HapticIntensity.values.toSet()..remove(HapticIntensity.primary),
      );
    });

    for (final (label, intensity, expectedHaptics) in _rows) {
      testWidgets('tapping $label plays and selects it', (tester) async {
        final cubit = await pumpPicker(tester);
        // Start elsewhere, so that the tap has to change the selection.
        await cubit.setPrimaryHaptic(
          intensity == HapticIntensity.heavyImpact
              ? .lightImpact
              : HapticIntensity.heavyImpact,
        );
        await tester.pump();

        await tester.tap(find.text(label));
        await tester.pump();

        expect(haptics, expectedHaptics);
        expect(cubit.state, intensity);
        expect(HapticIntensity.primaryTarget, intensity);
        expect(selectedRadio(tester), intensity);
      });
    }

    for (final (label, intensity, expectedHaptics) in _rows) {
      testWidgets('tapping $label again plays it and keeps it', (tester) async {
        final cubit = await pumpPicker(tester);
        await cubit.setPrimaryHaptic(intensity);
        await tester.pump();

        await tester.tap(find.text(label));
        await tester.pump();

        expect(haptics, expectedHaptics);
        expect(HapticIntensity.primaryTarget, intensity);
        expect(selectedRadio(tester), intensity);
      });
    }

    testWidgets('follows a change made outside the widget', (tester) async {
      final cubit = await pumpPicker(tester);
      expect(selectedRadio(tester), HapticIntensity.lightImpact);

      await cubit.setPrimaryHaptic(HapticIntensity.none);
      await tester.pump();

      expect(selectedRadio(tester), HapticIntensity.none);
      expect(haptics, isEmpty);
    });

    testWidgets('gives every row at least 48 pixels of height', (tester) async {
      await pumpPicker(tester);

      for (final (label, _, _) in _rows) {
        final row = find.ancestor(
          of: find.text(label),
          matching: find.byType(RadioListTile<HapticIntensity>),
        );
        expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
