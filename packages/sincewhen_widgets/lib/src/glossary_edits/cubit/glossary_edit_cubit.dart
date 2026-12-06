// packages/sincewhen_widgets/lib/src/glossary_edits/cubit/glossary_edit_cubit.dart
import 'package:extensions/extensions.dart' show ColorExt;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:random_color_generator/random_color_generator.dart'
    show RandomColorGenerator;
import 'package:sincewhen_models/sincewhen_models.dart'
    show GlossaryItem, GlossaryRepository;
import 'package:sincewhen_widgets/src/glossary_edits/cubit/glossary_edit_state.dart'
    show
        GlossaryEditColorList,
        GlossaryEditColorRequest,
        GlossaryEditInitial,
        GlossaryEditPopover,
        GlossaryEditSaveFailure,
        GlossaryEditSaving,
        GlossaryEditState;

/// Cubit for handling database queries needed when doing CRUD on glossary
/// table of colors/tags
class GlossaryEditCubit extends Cubit<GlossaryEditState> {
  /// Constructor
  GlossaryEditCubit({
    required this._glossaryRepo,
    required this._uniqueTime,
    Color Function()? colorGenerator,
  }) : _generateColor = colorGenerator ?? RandomColorGenerator.generate,
       super(const GlossaryEditInitial());

  /// To keep items de-coupled a resolver (like get_it) is used to access the
  /// database DAOs.
  final GlossaryRepository _glossaryRepo;

  /// Function used to generate a random color.
  /// Defaults to [RandomColorGenerator.generate] if none is provided.
  final Color Function() _generateColor;

  /// Function used to generate a unique, monotonically increasing timestamp.
  /// Synchronous: `DateTimeExt.unique` never touches the clock asynchronously.
  final DateTime Function() _uniqueTime;

  /// Request a number of random colors
  Future<void> requestRandomColors({required int count}) async {
    emit(const GlossaryEditColorRequest());

    final Set<int> colorSet = await _glossaryRepo.allColorArgbValues();
    final List<Color> colorList = [];

    while (colorList.length < count) {
      // Use the injected function here
      final randomColor = _generateColor();

      if (!colorSet.contains(randomColor.toInt()) &&
          !colorList.contains(randomColor)) {
        colorList.add(randomColor);
      }
    }

    emit(GlossaryEditColorList(colorList));
  }

  /// If the user has selected a color then emit state where they can complete
  /// the content of the Glossary Edit
  void requestNewId({required int usingColor}) {
    final int ts = _uniqueTime().microsecondsSinceEpoch;
    emit(GlossaryEditPopover(usingColor, ts));
  }

  /// Finishes the edit the user started from [GlossaryEditPopover].
  ///
  /// A `null` [glossaryItem] means the user cancelled: nothing is stored and
  /// the cubit returns to [GlossaryEditInitial].
  ///
  /// Otherwise the cubit emits [GlossaryEditSaving] and inserts the item:
  /// * on success it emits [GlossaryEditInitial];
  /// * when the repository rejects the item (its tag, description and color
  ///   must each be unique) it emits [GlossaryEditSaveFailure] carrying the
  ///   rejected item, so the user can correct it and call this method again.
  ///
  /// The returned future never completes with a repository [Exception].
  Future<void> editComplete({GlossaryItem? glossaryItem}) async {
    if (glossaryItem == null) {
      emit(const GlossaryEditInitial());
      return;
    }

    // Emitted for every attempt, so that a retry which fails with the very
    // same item still produces a new [GlossaryEditSaveFailure] emission.
    emit(const GlossaryEditSaving());

    try {
      await _glossaryRepo.insertItem(glossaryItem);
    } on Exception {
      emit(GlossaryEditSaveFailure(glossaryItem));
      return;
    }

    emit(const GlossaryEditInitial());
  }
}
