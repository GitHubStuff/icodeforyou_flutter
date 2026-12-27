// packages/sincewhen_widgets/lib/src/glossary_edits/widgets/glossary_edit_view.dart

import 'dart:async';

import 'package:color_grid/color_grid.dart' show ColorGrid;
import 'package:flutter_bloc/flutter_bloc.dart';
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
        GlossaryItemCreateDialog;

// Number of colors in the grid
const int _kDefaultColorCount = 15;

// Shown in the editor when the glossary rejects the item.
const String _kSaveFailureMessage =
    'Not saved. The tag, description and color must each be unique.';

/// {@template glossary_edit_view}
/// Presentational view for editing glossary colors and tags.
///
/// Reacts to [GlossaryEditState] emitted by [GlossaryEditCubit]:
/// * [GlossaryEditInitial]: Displays a button to trigger color generation.
/// * [GlossaryEditColorRequest]: Displays a loading indicator while colors
///   are generated.
/// * [GlossaryEditColorList]: Displays a [ColorGrid] with the generated
///   color palette.
/// * [GlossaryEditPopover]: Opens the [GlossaryItemCreateDialog] while
///   keeping the underlying presentation stable.
/// * [GlossaryEditSaving]: Keeps the underlying presentation stable while
///   the item is stored.
/// * [GlossaryEditSaveFailure]: Reopens the [GlossaryItemCreateDialog] with
///   the rejected input and an error message, so nothing the user typed is
///   lost.
/// {@endtemplate}
class GlossaryEditView extends StatelessWidget {
  /// {@macro glossary_edit_view}
  const GlossaryEditView({super.key});

  /// Whether [state] belongs to the dialog flow, which is drawn on top of
  /// whatever the view already shows.
  static bool _isDialogFlow(GlossaryEditState state) =>
      state is GlossaryEditPopover ||
      state is GlossaryEditSaving ||
      state is GlossaryEditSaveFailure;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Glossary'),
      ),
      body: Center(
        child: BlocConsumer<GlossaryEditCubit, GlossaryEditState>(
          listenWhen: (previous, current) =>
              current is GlossaryEditPopover ||
              current is GlossaryEditSaveFailure,
          listener: (context, state) {
            if (state is GlossaryEditPopover) {
              unawaited(
                _handlePopoverRequest(
                  context,
                  colorArgb: state.colorArgb,
                  timestamp: state.timestamp,
                ),
              );
            }
            if (state is GlossaryEditSaveFailure) {
              unawaited(
                _handlePopoverRequest(
                  context,
                  colorArgb: state.glossaryItem.colorArgb,
                  timestamp: state.glossaryItem.createdTimestamp,
                  rejected: state.glossaryItem,
                ),
              );
            }
          },
          buildWhen: (previous, current) => !_isDialogFlow(current),
          builder: (context, state) {
            return switch (state) {
              //
              GlossaryEditInitial() => ElevatedButton(
                onPressed: () => context
                    .read<GlossaryEditCubit>()
                    .requestRandomColors(count: _kDefaultColorCount),
                child: const Text('Load Color Grid'),
              ),
              //
              GlossaryEditColorRequest() => const CircularProgressIndicator(),
              //
              GlossaryEditColorList(:final colorList) => ColorGrid(
                colors: colorList
                    .map((color) => color.toARGB32())
                    .toList(growable: false),
                onRefreshRequested: () => context
                    .read<GlossaryEditCubit>()
                    .requestRandomColors(count: _kDefaultColorCount),
                onColorTapped: (index, colorValue) => context
                    .read<GlossaryEditCubit>()
                    .requestNewId(usingColor: colorValue),
              ),
              // Fallback if the first state was part of the dialog flow
              GlossaryEditPopover() ||
              GlossaryEditSaving() ||
              GlossaryEditSaveFailure() => const SizedBox.shrink(),
            };
          },
        ),
      ),
    );
  }

  /// Opens the editor and hands its result to the cubit.
  ///
  /// When [rejected] is given, the editor starts with that item's text and
  /// explains that it was not saved.
  Future<void> _handlePopoverRequest(
    BuildContext context, {
    required int colorArgb,
    required int timestamp,
    GlossaryItem? rejected,
  }) async {
    final cubit = context.read<GlossaryEditCubit>();

    final GlossaryItem? item = await GlossaryItemCreateDialog.show(
      context,
      createdTimestamp: timestamp,
      colorArgb: colorArgb,
      initialTag: rejected?.tag ?? '',
      initialDescr: rejected?.descr ?? '',
      errorText: rejected == null ? null : _kSaveFailureMessage,
    );

    await cubit.editComplete(glossaryItem: item);
  }
}
