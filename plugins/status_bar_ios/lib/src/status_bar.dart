// plugins/status_bar_ios/lib/src/status_bar.dart

import 'package:status_bar_ios/src/status_bar_ios_platform_interface.dart'
    show StatusBarIosPlatform;

/// Shows or hides the iOS system status bar.
///
/// Delegates to [StatusBarIosPlatform.instance]. This class does not
/// check which platform it is running on: that is the caller's job. On a
/// platform where the iOS plugin is not registered, the call completes
/// with a `MissingPluginException`.
abstract final class StatusBar {
  /// Hides the status bar when [isHidden] is `true`, shows it otherwise.
  ///
  /// Completes with a `PlatformException` when the native side cannot
  /// change the status bar.
  static Future<void> setVisibility({required bool isHidden}) =>
      StatusBarIosPlatform.instance.setVisibility(isHidden: isHidden);
}
