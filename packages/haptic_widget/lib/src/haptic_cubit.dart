// packages/haptic_widget/lib/src/haptic_cubit.dart
import 'package:async_storage/async_storage.dart' show AsyncStorageAbstract;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haptic_intensity/haptic_intensity.dart' show HapticIntensity;

// Storage key under which the selected intensity's name is persisted.
const String _key = 'PrimaryHaptic.cubit.storage.key';

/// Holds the app-wide primary haptic, applies it to
/// [HapticIntensity.primaryTarget], and persists the user's choice
/// through an [AsyncStorageAbstract].
///
/// [HapticIntensity.primaryTarget] is a plain static that notifies
/// nobody when it changes. Change it through this cubit, so the state
/// and the static stay equal and listening widgets rebuild.
///
/// The state is never [HapticIntensity.primary].
///
/// Declared `final`: it cannot be extended or implemented outside
/// this library, so its behavior cannot be overridden.
final class HapticCubit extends Cubit<HapticIntensity> {
  /// Creates a cubit seeded with the current
  /// [HapticIntensity.primaryTarget].
  ///
  /// The `storage` argument is where the selected intensity is read
  /// from and written to.
  new({required this._storage}) : super(HapticIntensity.primaryTarget);

  final AsyncStorageAbstract _storage;

  /// Whether [setPrimaryHaptic] has been given a choice to apply.
  bool _hasChosen = false;

  /// Reads the persisted intensity, then applies and emits it.
  ///
  /// Changes nothing when no intensity is stored, when the stored name
  /// is not a concrete [HapticIntensity], or when the cubit was closed
  /// while the read was in flight. A choice already made through
  /// [setPrimaryHaptic] also wins, so a slow read cannot undo it.
  Future<void> load() async {
    final storedName = await _storage.getString(_key);
    if (isClosed || _hasChosen) return;
    final stored = HapticIntensity.values.asNameMap()[storedName];
    if (stored == null || stored == .primary) return;
    _apply(stored);
  }

  /// Applies and emits [intensity], then persists it.
  ///
  /// The new intensity takes effect at once, before the write starts, so
  /// a slow or failed write cannot leave the old haptic playing. The
  /// returned future completes with the write, and with its error if it
  /// fails; the choice then lasts only until the app closes.
  ///
  /// Throws an [ArgumentError], and changes nothing, when [intensity] is
  /// [HapticIntensity.primary]. Does nothing once the cubit is closed.
  Future<void> setPrimaryHaptic(HapticIntensity intensity) async {
    if (intensity == .primary) {
      throw ArgumentError.value(
        intensity,
        'intensity',
        'must be a concrete intensity, not primary',
      );
    }
    if (isClosed) return;
    _hasChosen = true;
    _apply(intensity);
    await _storage.setString(_key, value: intensity.name);
  }

  void _apply(HapticIntensity intensity) {
    HapticIntensity.primaryTarget = intensity;
    emit(intensity);
  }
}
