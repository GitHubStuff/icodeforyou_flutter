// programs/widgetbook_workspace/lib/packages/counter_ring/counter_ring_cubit.usecase.dart

import 'package:counter_ring/counter_ring.dart'
    show CounterRing, CounterRingCubit, CounterRingState, CounterRingStatus;
import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/counter_ring/class_stage.dart'
    show ClassStage, FactCard;

const double _start = 0;
const double _finish = 10;
const double _step = 1;

/// [CounterRingCubit] with a button for every call it has, above the state
/// it is in.
@widgetbook.UseCase(name: 'Interactive', type: CounterRingCubit)
Widget buildCounterRingCubitInteractive(BuildContext context) =>
    BlocProvider<CounterRingCubit>(
      create: (_) => CounterRingCubit(
        // The ring's start is spelled out to match its finish.
        // ignore: avoid_redundant_argument_values
        start: _start,
        finish: _finish,
        step: _step,
      ),
      child: BlocBuilder<CounterRingCubit, CounterRingState>(
        builder: (context, state) {
          final cubit = context.read<CounterRingCubit>();

          return ClassStage(
            children: [
              CounterRing(ringCubit: cubit),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: cubit.start,
                    child: const Text('start'),
                  ),
                  FilledButton.tonal(
                    onPressed: cubit.stop,
                    child: const Text('stop'),
                  ),
                  OutlinedButton(
                    onPressed: cubit.cancel,
                    child: const Text('cancel'),
                  ),
                ],
              ),
              _StateCard(title: 'CounterRingState', state: state),
            ],
          );
        },
      ),
    );

/// A [CounterRingState] as it starts, and one on its way down.
@widgetbook.UseCase(name: 'Directions', type: CounterRingState)
Widget buildCounterRingStateDirections(BuildContext context) =>
    const ClassStage(
      children: [
        _StateCard(
          title: 'Counting up',
          state: CounterRingState.initial(
            start: _start,
            finish: _finish,
            step: _step,
          ),
        ),
        _StateCard(
          title: 'Counting down',
          state: CounterRingState.initial(
            start: _finish,
            finish: _start,
            step: _step,
          ),
        ),
      ],
    );

/// The same state in each [CounterRingStatus].
@widgetbook.UseCase(name: 'Values', type: CounterRingStatus)
Widget buildCounterRingStatusValues(BuildContext context) {
  const initial = CounterRingState.initial(
    start: _start,
    finish: _finish,
    step: _step,
  );

  return ClassStage(
    children: [
      for (final status in CounterRingStatus.values)
        _StateCard(
          title: status.name,
          state: initial.copyWith(
            currentValue: switch (status) {
              CounterRingStatus.idle => _start,
              CounterRingStatus.running ||
              CounterRingStatus.stopped => _finish / 2,
              CounterRingStatus.finished => _finish,
            },
            status: status,
          ),
        ),
    ],
  );
}

/// The members of a [state].
class _StateCard extends StatelessWidget {
  const new({required this.title, required this.state});

  final String title;
  final CounterRingState state;

  @override
  Widget build(BuildContext context) => FactCard(
    title: title,
    facts: {
      'start': state.start,
      'finish': state.finish,
      'step': state.step,
      'currentValue': state.currentValue,
      'status': state.status.name,
      'direction': state.direction,
      'isRunning': state.isRunning,
      'isFinished': state.isFinished,
    },
  );
}
