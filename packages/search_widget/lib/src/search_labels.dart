// packages/search_widget/lib/src/search_labels.dart
import 'package:flutter/foundation.dart' show immutable;

/// The texts of a `SearchWidget`, replaceable for localization.
@immutable
final class SearchLabels {
  // coverage:ignore-start
  /// Creates labels, in English unless given.
  const SearchLabels({
    this.hint = 'Search',
    this.searchIcon = 'Search or clear',
    this.startDictation = 'Start dictation',
    this.stopDictation = 'Stop dictation',
  });
  // coverage:ignore-end

  /// Shown while the field is empty.
  final String hint;

  /// Describes the magnify icon to assistive technology.
  final String searchIcon;

  /// Describes the microphone icon while it is idle.
  final String startDictation;

  /// Describes the microphone icon while it is listening.
  final String stopDictation;
}
