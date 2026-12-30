// plugins/status_bar_android/lib/src/status_bar.dart
// Version: 0.0.1-a StatusBarAndroid

import 'package:status_bar_android/src/status_bar_android_platform_interface.dart'
    show StatusBarAndroidPlatform;

/// Shows or hides the Android system status bar.
///
/// Delegates to [StatusBarAndroidPlatform.instance]. This class does not
/// check which platform it is running on: that is the caller's job. On a
/// platform where the Android plugin is not registered, the call completes
/// with a `MissingPluginException`.
abstract final class StatusBar {
  /// Hides the status bar when [isHidden] is `true`, shows it otherwise.
  ///
  /// Completes with a `PlatformException` when the native side cannot
  /// change the status bar.
  static Future<void> setVisibility({required bool isHidden}) {
    return StatusBarAndroidPlatform.instance.setVisibility(isHidden: isHidden);
  }
}
