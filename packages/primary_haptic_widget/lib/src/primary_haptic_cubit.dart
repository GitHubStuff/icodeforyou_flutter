// packages/primary_haptic_widget/lib/src/primary_haptic_cubit.dart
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
final class PrimaryHapticCubit extends Cubit<HapticIntensity> {
  /// Creates a cubit seeded with the current
  /// [HapticIntensity.primaryTarget].
  ///
  /// The `storage` argument is where the selected intensity is read
  /// from and written to.
  new({required this._storage}) : super(HapticIntensity.primaryTarget);

  final AsyncStorageAbstract _storage;

  /// Reads the persisted intensity, then applies and emits it.
  ///
  /// Changes nothing when no intensity is stored, when the stored name
  /// is not a concrete [HapticIntensity], or when the cubit was closed
  /// while the read was in flight.
  Future<void> load() async {
    final storedName = await _storage.getString(_key);
    if (isClosed) return;
    final stored = HapticIntensity.values.asNameMap()[storedName];
    if (stored == null || stored == .primary) return;
    _apply(stored);
  }

  /// Persists [intensity], then applies and emits it.
  ///
  /// The new intensity takes effect only after the write completes.
  /// Applies and emits nothing if the cubit was closed while the write
  /// was in flight.
  ///
  /// Throws an [ArgumentError], and persists nothing, when [intensity]
  /// is [HapticIntensity.primary].
  Future<void> setPrimaryHaptic(HapticIntensity intensity) async {
    if (intensity == .primary) {
      throw ArgumentError.value(
        intensity,
        'intensity',
        'must be a concrete intensity, not primary',
      );
    }
    await _storage.setString(_key, value: intensity.name);
    if (isClosed) return;
    _apply(intensity);
  }

  void _apply(HapticIntensity intensity) {
    HapticIntensity.primaryTarget = intensity;
    emit(intensity);
  }
}
