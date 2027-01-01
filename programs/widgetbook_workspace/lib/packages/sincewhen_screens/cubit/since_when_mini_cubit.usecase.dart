// programs/widgetbook_workspace/lib/packages/sincewhen_screens/cubit/since_when_mini_cubit.usecase.dart

import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show SinceWhenItem;
import 'package:sincewhen_screens/sincewhen_screens.dart'
    show
        SinceWhenMiniAction,
        SinceWhenMiniCubit,
        SinceWhenMiniLoading,
        SinceWhenMiniReady,
        SinceWhenMiniState,
        TimestampDisplay;
import 'package:widgetbook/widgetbook.dart' show KnobsExtension;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_screens/class_stage.dart'
    show ClassStage, FactCard;

final int _stamp = DateTime(2024, 7, 14, 18, 27, 47).microsecondsSinceEpoch;

final SinceWhenItem _item = SinceWhenItem(
  id: 42,
  createdTimestamp: _stamp,
  reviewedTimestamp: _stamp,
  editedTimestamp: _stamp,
  sequenceNumber: 3,
  content: 'Replaced the kitchen tap washer.',
);

/// [SinceWhenMiniCubit] without its screen: a button for every kind of
/// change, above the state it leads to.
@widgetbook.UseCase(name: 'Interactive', type: SinceWhenMiniCubit)
Widget buildSinceWhenMiniCubitInteractive(BuildContext context) {
  final isCreate = context.knobs.boolean(label: 'Create a new record');

  return BlocProvider<SinceWhenMiniCubit>(
    // Another answer to the knob needs another cubit.
    key: ValueKey(isCreate),
    create: (_) => SinceWhenMiniCubit(item: isCreate ? null : _item),
    child: const _CubitView(),
  );
}

/// Every [SinceWhenMiniState]: loading, and ready with each primary action.
@widgetbook.UseCase(name: 'Gallery', type: SinceWhenMiniState)
Widget buildSinceWhenMiniStateGallery(BuildContext context) => ClassStage(
  children: [
    const _StateCard(SinceWhenMiniLoading()),
    for (final action in SinceWhenMiniAction.values)
      _StateCard(_readyFor(action)),
  ],
);

/// Every [SinceWhenMiniAction] with the label its button gets.
@widgetbook.UseCase(name: 'Values', type: SinceWhenMiniAction)
Widget buildSinceWhenMiniActionValues(BuildContext context) => ClassStage(
  children: [
    FactCard(
      title: 'SinceWhenMiniAction',
      facts: {
        for (final action in SinceWhenMiniAction.values)
          action.name: action.label,
      },
    ),
  ],
);

/// A state whose primary action is [action].
SinceWhenMiniReady _readyFor(SinceWhenMiniAction action) => SinceWhenMiniReady(
  original: action == SinceWhenMiniAction.submit ? null : _item,
  createdTimestamp: _stamp,
  reviewedTimestamp: _stamp,
  editedTimestamp: _stamp,
  content: action == SinceWhenMiniAction.update
      ? 'Replaced the whole tap.'
      : _item.content,
  metaData: '',
  tldr: '',
);

class _CubitView extends StatefulWidget {
  const new();

  @override
  State<_CubitView> createState() => _CubitViewState();
}

class _CubitViewState extends State<_CubitView> {
  SinceWhenItem? _completed;

  Future<void> _complete() async {
    final item = await context.read<SinceWhenMiniCubit>().complete();
    if (mounted) setState(() => _completed = item);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SinceWhenMiniCubit>();

    return ClassStage(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () => cubit.contentChanged('Replaced the whole tap.'),
              child: const Text('contentChanged'),
            ),
            FilledButton.tonal(
              onPressed: () => cubit.tldrChanged('New tap'),
              child: const Text('tldrChanged'),
            ),
            FilledButton.tonal(
              onPressed: () => cubit.metaDataChanged('kitchen'),
              child: const Text('metaDataChanged'),
            ),
            OutlinedButton(
              onPressed: () => cubit.eventTimestampChanged(DateTime(2024, 6)),
              child: const Text('eventTimestampChanged'),
            ),
            OutlinedButton(
              onPressed: cubit.eventTimestampCleared,
              child: const Text('eventTimestampCleared'),
            ),
            FilledButton(onPressed: _complete, child: const Text('complete')),
          ],
        ),
        BlocBuilder<SinceWhenMiniCubit, SinceWhenMiniState>(
          builder: (context, state) => _StateCard(state),
        ),
        if (_completed case final item?)
          FactCard(title: 'complete()', facts: {'record': item}),
      ],
    );
  }
}

/// The members of a [state].
class _StateCard extends StatelessWidget {
  const new(this.state);

  final SinceWhenMiniState state;

  @override
  Widget build(BuildContext context) => switch (state) {
    SinceWhenMiniLoading() => const FactCard(
      title: 'SinceWhenMiniLoading',
      facts: {'meaning': 'the new record has no timestamp yet'},
    ),
    final SinceWhenMiniReady ready => FactCard(
      title: 'SinceWhenMiniReady',
      facts: {
        'content': ready.content,
        'tldr': ready.normalizedTldr,
        'metaData': ready.normalizedMetaData,
        'event': TimestampDisplay.formatOrPlaceholder(ready.eventTimestamp),
        'isCreate': ready.isCreate,
        'isDirty': ready.isDirty,
        'primaryAction': ready.primaryAction.name,
        'isPrimaryEnabled': ready.isPrimaryEnabled,
      },
    ),
  };
}
