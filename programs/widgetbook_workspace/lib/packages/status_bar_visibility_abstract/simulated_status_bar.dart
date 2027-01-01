// programs/widgetbook_workspace/lib/packages/status_bar_visibility_abstract/simulated_status_bar.dart

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

/// Follows the contract without touching the device's status bar.
final class SimulatedStatusBar implements StatusBarVisibilityAbstract {
  /// Creates a status bar that has not been initialized.
  new({required this.isSupported});

  static const String _name = 'Simulated status bar';

  /// Whether calls succeed, as they do on Android and iOS.
  final bool isSupported;

  bool? _isHidden;

  @override
  bool isInitialized() => _isHidden != null;

  @override
  bool isBarHidden() => _isHidden ?? (throw NotInitializedError(_name));

  @override
  Future<bool> initialize({required bool isHidden}) async {
    if (isInitialized()) throw AlreadyInitializedError(_name);
    return _apply(isHidden: isHidden);
  }

  @override
  Future<bool> setStatusBarVisibility({required bool isHidden}) async {
    if (!isInitialized()) throw NotInitializedError(_name);
    return _apply(isHidden: isHidden);
  }

  bool _apply({required bool isHidden}) {
    if (isSupported) _isHidden = isHidden;
    return isSupported;
  }
}
