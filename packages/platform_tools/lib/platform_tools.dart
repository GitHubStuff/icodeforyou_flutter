// packages/platform_tools/lib/platform_tools.dart

/// @docImport 'src/os_platform.dart';
/// @docImport 'src/unsupported_platform_exception.dart';

/// Platform detection for Flutter applications.
///
/// * [OSPlatform] answers "what OS am I running on?" with one exhaustive
///   enum that also covers the browser.
/// * [UnsupportedPlatformException] reports an [OSPlatform] that an
///   operation cannot handle.
library;

export 'src/os_platform.dart' show OSPlatform;
export 'src/unsupported_platform_exception.dart'
    show UnsupportedPlatformException;
