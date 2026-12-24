// packages/json_converts/lib/src/duration_json_converter.dart

import 'package:json_annotation/json_annotation.dart';

/// Serializes a [Duration] as its [Duration.inMicroseconds] value.
///
/// Microseconds are used (rather than milliseconds) so sub-millisecond
/// values round-trip exactly. Stored as a JSON `int`, which is portable
/// across platforms and storage backends.
///
/// `json_serializable` already stores a [Duration] this way by default. The
/// converter states the format explicitly, and makes it usable without code
/// generation.
///
/// Apply it to a `json_serializable` class so every [Duration] field picks it
/// up:
///
/// ```dart
/// @JsonSerializable()
/// @DurationJsonConverter()
/// class MyConfig { ... }
/// ```
///
/// On a freezed class, put it on the factory constructor. Freezed does not
/// copy annotations from the class to the code it generates, so there it
/// would have no effect:
///
/// ```dart
/// @freezed
/// abstract class MyConfig with _$MyConfig {
///   @DurationJsonConverter()
///   const factory MyConfig({required Duration timeout}) = _MyConfig;
///
///   factory MyConfig.fromJson(Map<String, dynamic> json) =>
///       _$MyConfigFromJson(json);
/// }
/// ```
class DurationJsonConverter implements JsonConverter<Duration, int> {
  /// Creates a [DurationJsonConverter].
  const DurationJsonConverter();

  /// Converts a number of microseconds into a [Duration].
  @override
  Duration fromJson(int json) => Duration(microseconds: json);

  /// Converts a [Duration] into its whole number of microseconds.
  @override
  int toJson(Duration object) => object.inMicroseconds;
}
