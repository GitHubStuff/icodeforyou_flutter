// programs/{{name.snakeCase()}}/test/startup/startup_gate_test.dart

import 'package:bloc_test/bloc_test.dart' show MockCubit, whenListen;
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:{{name.snakeCase()}}/startup/startup_cubit.dart' show StartupCubit;
import 'package:{{name.snakeCase()}}/startup/startup_gate.dart' show StartupGate;
import 'package:{{name.snakeCase()}}/startup/startup_state.dart';

class _MockStartupCubit extends MockCubit<StartupState> implements StartupCubit;

void main() {
  final cases = <StartupState, Finder>{
    const StartupSplash(): find.byType(FlutterLogo),
    const StartupSpinner(): find.byType(CircularProgressIndicator),
    const StartupReady(): find.text('app'),
    const StartupTimedOut(): find.text('Starting the app took too long.'),
    const StartupFailed(taskName: 'Load settings'): find.text(
      'The app could not start. Failed step: Load settings.',
    ),
  };

  for (final MapEntry(key: state, value: finder) in cases.entries) {
    testWidgets('shows only the screen for ${state.runtimeType}', (
      tester,
    ) async {
      final cubit = _MockStartupCubit();
      whenListen(
        cubit,
        const Stream<StartupState>.empty(),
        initialState: state,
      );
      await tester.pumpWidget(
        BlocProvider<StartupCubit>.value(
          value: cubit,
          child: const MaterialApp(home: StartupGate(child: Text('app'))),
        ),
      );
      for (final other in cases.values) {
        expect(other, other == finder ? findsOneWidget : findsNothing);
      }
    });
  }
}
