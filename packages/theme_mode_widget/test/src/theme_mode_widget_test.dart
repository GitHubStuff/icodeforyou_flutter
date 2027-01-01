// packages/theme_mode_widget/test/src/theme_mode_widget_test.dart

import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;
import 'package:material_ui/material_ui.dart';
import 'package:theme_mode_widget/theme_mode_widget.dart'
    show ThemeModeCubit, ThemeModeWidget;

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

  /// Shows the picker with [ThemeMode.dark] selected.
  Future<ThemeModeCubit> pumpPicker(WidgetTester tester) async {
    haptics = [];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final cubit = ThemeModeCubit(storage: _MemoryStorage());
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider<ThemeModeCubit>.value(
        value: cubit,
        child: const MaterialApp(
          home: Scaffold(
            body: ThemeModeWidget(
              dark: Text('Dark'),
              light: Text('Light'),
              system: Text('System'),
            ),
          ),
        ),
      ),
    );
    return cubit;
  }

  group('ThemeModeWidget', () {
    for (final (label, themeMode) in [
      ('Light', ThemeMode.light),
      ('System', ThemeMode.system),
    ]) {
      testWidgets('tapping $label selects it and plays primary', (
        tester,
      ) async {
        final cubit = await pumpPicker(tester);
        HapticIntensity.primaryTarget = HapticIntensity.heavyImpact;

        await tester.tap(find.text(label));
        await tester.pump();

        expect(cubit.state, themeMode);
        expect(haptics, ['HapticFeedbackType.heavyImpact']);
      });
    }

    testWidgets('tapping the selected row plays primary and keeps it', (
      tester,
    ) async {
      final cubit = await pumpPicker(tester);

      await tester.tap(find.text('Dark'));
      await tester.pump();

      expect(cubit.state, ThemeMode.dark);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('is silent when primary is none', (tester) async {
      final cubit = await pumpPicker(tester);
      HapticIntensity.primaryTarget = HapticIntensity.none;

      await tester.tap(find.text('Light'));
      await tester.pump();

      expect(cubit.state, ThemeMode.light);
      expect(haptics, isEmpty);
    });
  });
}
