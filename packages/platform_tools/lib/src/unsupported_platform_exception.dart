// packages/platform_tools/lib/src/unsupported_platform_exception.dart

import 'package:flutter/foundation.dart' show immutable;
import 'package:platform_tools/src/os_platform.dart' show OSPlatform;

/// Thrown when an operation is requested on an [OSPlatform] that the
/// operation does not support.
///
/// Carries the offending [platform] so callers can branch on it, log it, or
/// surface it to the user without parsing a message string.
///
/// ```dart
/// Directory cacheDirectory() => switch (OSPlatform.current) {
///   OSPlatform.web => throw const UnsupportedPlatformException(
///     OSPlatform.web,
///   ),
///   _ => Directory.systemTemp,
/// };
/// ```
///
/// Two instances are equal when they carry the same [platform].
@immutable
class UnsupportedPlatformException implements Exception {
  /// Creates an [UnsupportedPlatformException] for [platform].
  const UnsupportedPlatformException(this.platform);

  /// The platform that was requested but is not supported.
  final OSPlatform platform;

  /// Whether [other] is an [UnsupportedPlatformException] for the same
  /// [platform].
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnsupportedPlatformException && other.platform == platform;

  /// A hash code derived from [platform], consistent with [operator ==].
  @override
  int get hashCode => platform.hashCode;

  /// A log-friendly message naming the unsupported [platform], such as
  /// `UnsupportedPlatformException: web is not supported`.
  @override
  String toString() =>
      'UnsupportedPlatformException: ${platform.name} is not supported';
}
