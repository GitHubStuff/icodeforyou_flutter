// packages/status_bar_visibility/lib/src/status_bar_visibility.dart

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError, PluginError;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:status_bar_android/status_bar_android.dart'
    as android
    show StatusBar;
import 'package:status_bar_ios/status_bar_ios.dart' as ios show StatusBar;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

/// Default implementation of [StatusBarVisibilityAbstract] that delegates
/// visibility changes to the host platform.
///
/// The status bar belongs to the process, not to an instance, so the
/// tracked state is shared: every [StatusBarVisibility] reports and changes
/// the same values.
class StatusBarVisibility implements StatusBarVisibilityAbstract {
  /// Creates a new [StatusBarVisibility] instance.
  StatusBarVisibility();

  /// The name reported by every error this class throws.
  static const String _name = 'StatusBarVisibility';

  /// The visibility last applied by the platform, or `null` until
  /// [initialize] has succeeded. The single source of truth for
  /// [isInitialized] and [isBarHidden].
  static bool? _isHidden;

  /// Whether an [initialize] call is waiting on the platform.
  static bool _isInitializing = false;

  /// Whether [initialize] has succeeded.
  ///
  /// Stays `true` from then on: a later [setStatusBarVisibility] call that
  /// fails or reports an unsupported platform does not undo it.
  @override
  bool isInitialized() => _isHidden != null;

  /// Whether the status bar is currently hidden.
  ///
  /// Throws a [NotInitializedError] until [initialize] has succeeded; check
  /// [isInitialized] first where that is not guaranteed.
  @override
  bool isBarHidden() {
    final isHidden = _isHidden;
    if (isHidden == null) throw NotInitializedError(_name);
    return isHidden;
  }

  /// Applies the initial visibility of the status bar and starts tracking
  /// it.
  ///
  /// Returns `true` when the platform applied [isHidden]. Returns `false`
  /// when the platform does not support status bar manipulation; the
  /// instance then stays uninitialized and [initialize] may be called
  /// again.
  ///
  /// Throws an [AlreadyInitializedError] when initialization has already
  /// succeeded or another [initialize] call is still in flight.
  ///
  /// Throws a [PluginError] if the underlying platform call fails; the
  /// instance then stays uninitialized.
  @override
  Future<bool> initialize({required bool isHidden}) async {
    if (_isInitializing || isInitialized()) {
      throw AlreadyInitializedError(_name);
    }

    _isInitializing = true;
    try {
      final isSupported = await _dispatchPlatformSetVisibility(
        isHidden: isHidden,
      );
      if (isSupported) _isHidden = isHidden;
      return isSupported;
    } finally {
      _isInitializing = false;
    }
  }

  /// Sets the visibility of the status bar.
  ///
  /// Returns `true` and records [isHidden] when the platform applied the
  /// change. Returns `false`, leaving the recorded value untouched, when
  /// the platform does not support status bar manipulation.
  ///
  /// Throws a [NotInitializedError] until [initialize] has succeeded.
  ///
  /// Throws a [PluginError] if the underlying platform call fails; the
  /// recorded value is left untouched.
  @override
  Future<bool> setStatusBarVisibility({required bool isHidden}) async {
    if (!isInitialized()) throw NotInitializedError(_name);

    final isSupported = await _dispatchPlatformSetVisibility(
      isHidden: isHidden,
    );
    if (isSupported) _isHidden = isHidden;
    return isSupported;
  }

  /// Dispatches the visibility update to the active platform's status bar
  /// implementation.
  ///
  /// Returns `true` if the platform is supported and executed the call,
  /// or `false` if the platform does not support status bar manipulation.
  ///
  /// Throws a [PluginError] if the platform invocation throws an
  /// [Exception]. The error's message carries the original exception and
  /// it is thrown with the original stack trace, so the cause is not lost.
  Future<bool> _dispatchPlatformSetVisibility({required bool isHidden}) async {
    try {
      switch (OSPlatform.current) {
        case .android:
          await android.StatusBar.setVisibility(isHidden: isHidden);
          return true;
        case .iOS:
          await ios.StatusBar.setVisibility(isHidden: isHidden);
          return true;
        case .fuchsia:
        case .linux:
        case .macOS:
        case .web:
        case .windows:
          return false;
      }
    } on Exception catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        PluginError('$_name ($exception)'),
        stackTrace,
      );
    }
  }

  /// Resets the internal state of [StatusBarVisibility] to uninitialized.
  ///
  /// Intended strictly for unit and integration testing.
  @visibleForTesting
  void reset() {
    _isHidden = null;
    _isInitializing = false;
  }
}
