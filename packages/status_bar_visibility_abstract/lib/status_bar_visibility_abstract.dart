// packages/status_bar_visibility_abstract/lib/status_bar_visibility_abstract.dart
/// A platform-agnostic interface for controlling status bar visibility.
///
/// This library defines the abstract contract that platform-specific
/// implementations (e.g., iOS, Android, macOS, Web) must implement.
library;

/// Abstract contract defining methods to initialize, change and query
/// status bar visibility.
///
/// ## Lifecycle
///
/// An implementation starts uninitialized. [initialize] must succeed once
/// before [setStatusBarVisibility] or [isBarHidden] may be used;
/// [isInitialized] reports whether it has.
///
/// ## Unsupported platforms
///
/// Both asynchronous methods return `false` when the platform cannot
/// manipulate the status bar. That is a normal result, not an error. On
/// such a platform [initialize] never succeeds, so [isInitialized] stays
/// `false` and [isBarHidden] keeps throwing: guard queries with
/// [isInitialized].
///
/// ## Errors
///
/// Lifecycle violations and platform failures are programmer or
/// environment faults and are reported by throwing an `Error` from the
/// `custom_errors` package, as described on each member.
abstract class StatusBarVisibilityAbstract {
  /// Applies the initial visibility of the status bar and starts tracking
  /// it.
  ///
  /// Pass `isHidden: true` to start with the status bar hidden, or
  /// `isHidden: false` to start with it visible.
  ///
  /// Returns `true` when the platform applied the value; the
  /// implementation is then initialized. Returns `false` when the platform
  /// is unsupported; the implementation stays uninitialized.
  ///
  /// Throws an `AlreadyInitializedError` when initialization has already
  /// succeeded or is still in progress.
  ///
  /// Throws a `PluginError` when the platform call fails; the
  /// implementation stays uninitialized.
  Future<bool> initialize({required bool isHidden});

  /// Sets the status bar's visibility.
  ///
  /// Pass `isHidden: true` to conceal the status bar, or `isHidden: false`
  /// to make it visible.
  ///
  /// Returns `true` when the platform applied the change, after which
  /// [isBarHidden] reports the new value. Returns `false` when the
  /// platform is unsupported; the tracked value is unchanged.
  ///
  /// Throws a `NotInitializedError` until [initialize] has succeeded.
  ///
  /// Throws a `PluginError` when the platform call fails; the tracked
  /// value is unchanged.
  Future<bool> setStatusBarVisibility({required bool isHidden});

  /// Whether the status bar is currently hidden.
  ///
  /// Reports the value last applied by [initialize] or
  /// [setStatusBarVisibility].
  ///
  /// Throws a `NotInitializedError` until [initialize] has succeeded;
  /// check [isInitialized] first where that is not guaranteed.
  bool isBarHidden();

  /// Whether [initialize] has succeeded.
  ///
  /// Once `true` it stays `true`. Never throws.
  bool isInitialized();
}
