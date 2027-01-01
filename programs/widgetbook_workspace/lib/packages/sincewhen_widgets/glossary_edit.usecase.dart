// programs/widgetbook_workspace/lib/packages/sincewhen_widgets/glossary_edit.usecase.dart

import 'dart:async' show unawaited;

import 'package:flutter_bloc/flutter_bloc.dart'
    show BlocBuilder, BlocProvider, ReadContext;
import 'package:material_ui/material_ui.dart';
import 'package:sincewhen_models/sincewhen_models.dart' show GlossaryItem;
import 'package:sincewhen_widgets/sincewhen_widgets.dart'
    show
        GlossaryEditColorList,
        GlossaryEditColorRequest,
        GlossaryEditCubit,
        GlossaryEditInitial,
        GlossaryEditPopover,
        GlossaryEditSaveFailure,
        GlossaryEditSaving,
        GlossaryEditState,
        GlossaryEditView;
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/packages/sincewhen_models/memory_repositories.dart'
    show MemoryGlossaryRepository;
import 'package:widgetbook_workspace/packages/sincewhen_widgets/class_stage.dart'
    show ClassStage, FactCard;

const int _colorCount = 5;

const GlossaryItem _item = GlossaryItem(
  id: 0,
  createdTimestamp: 1,
  tag: 'Home',
  colorArgb: 0xFF2196F3,
  descr: 'Around the house',
);

/// [GlossaryEditView] on a glossary that is kept in memory.
///
/// Saving the same tag twice shows how the editor reports a failure.
@widgetbook.UseCase(name: 'In Memory', type: GlossaryEditView)
Widget buildGlossaryEditViewInMemory(BuildContext context) =>
    const _ProvidedCubit(child: GlossaryEditView());

/// [GlossaryEditCubit] without its view: a button for every call it has,
/// above the state it leads to.
@widgetbook.UseCase(name: 'Interactive', type: GlossaryEditCubit)
Widget buildGlossaryEditCubitInteractive(BuildContext context) =>
    const _ProvidedCubit(child: _CubitView());

/// Every [GlossaryEditState] and what it stands for.
@widgetbook.UseCase(name: 'Gallery', type: GlossaryEditState)
Widget buildGlossaryEditStateGallery(BuildContext context) {
  const states = <GlossaryEditState>[
    GlossaryEditInitial(),
    GlossaryEditColorRequest(),
    GlossaryEditColorList([Colors.blue, Colors.amber]),
    GlossaryEditPopover(0xFF2196F3, 1),
    GlossaryEditSaving(),
    GlossaryEditSaveFailure(_item),
  ];

  return ClassStage(children: [for (final state in states) _StateCard(state)]);
}

/// Gives [child] a cubit with a glossary of its own.
class _ProvidedCubit extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_ProvidedCubit> createState() => _ProvidedCubitState();
}

class _ProvidedCubitState extends State<_ProvidedCubit> {
  final MemoryGlossaryRepository _repository = MemoryGlossaryRepository();

  @override
  void dispose() {
    unawaited(_repository.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<GlossaryEditCubit>(
    create: (_) =>
        GlossaryEditCubit(glossaryRepo: _repository, uniqueTime: DateTime.now),
    child: widget.child,
  );
}

class _CubitView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GlossaryEditCubit>();

    return ClassStage(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () => cubit.requestRandomColors(count: _colorCount),
              child: const Text('requestRandomColors'),
            ),
            FilledButton.tonal(
              onPressed: () => cubit.requestNewId(usingColor: _item.colorArgb),
              child: const Text('requestNewId'),
            ),
            OutlinedButton(
              onPressed: () => cubit.editComplete(glossaryItem: _item),
              child: const Text('editComplete (fails the second time)'),
            ),
            OutlinedButton(
              onPressed: cubit.editComplete,
              child: const Text('editComplete without an item'),
            ),
          ],
        ),
        BlocBuilder<GlossaryEditCubit, GlossaryEditState>(
          builder: (context, state) => _StateCard(state),
        ),
      ],
    );
  }
}

/// The members of a [state].
class _StateCard extends StatelessWidget {
  const new(this.state);

  final GlossaryEditState state;

  @override
  Widget build(BuildContext context) => switch (state) {
    GlossaryEditInitial() => const FactCard(
      title: 'GlossaryEditInitial',
      facts: {'meaning': 'nothing is being edited'},
    ),
    GlossaryEditColorRequest() => const FactCard(
      title: 'GlossaryEditColorRequest',
      facts: {'meaning': 'free colors are being looked up'},
    ),
    GlossaryEditColorList(:final colorList) => FactCard(
      title: 'GlossaryEditColorList',
      facts: {'colorList': '${colorList.length} colors'},
    ),
    GlossaryEditPopover(:final colorArgb, :final timestamp) => FactCard(
      title: 'GlossaryEditPopover',
      facts: {'colorArgb': colorArgb, 'timestamp': timestamp},
    ),
    GlossaryEditSaving() => const FactCard(
      title: 'GlossaryEditSaving',
      facts: {'meaning': 'the item is being stored'},
    ),
    GlossaryEditSaveFailure(:final glossaryItem) => FactCard(
      title: 'GlossaryEditSaveFailure',
      facts: {'glossaryItem': glossaryItem},
    ),
  };
}
