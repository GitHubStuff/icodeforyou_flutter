<!-- packages/json_converts/README.md -->

# json_converts

`JsonConverter`s for use with `json_serializable` and `freezed`.

## Features

| Converter                | Dart type  | JSON type | Stored as             |
| ------------------------ | ---------- | --------- | --------------------- |
| `DurationJsonConverter`  | `Duration` | `int`     | microseconds          |
| `NullableColorConverter` | `Color?`   | `int?`    | 32-bit ARGB or `null` |

## Getting started

Add `json_converts` to the `dependencies` of the consuming package's
`pubspec.yaml`, then import it:

```dart
import 'package:json_converts/json_converts.dart';
```

## Usage

### With json_serializable

Annotate a field, or the class to cover every field of the matching type.

```dart
@JsonSerializable()
@DurationJsonConverter()
class Settings {
  const Settings({required this.timeout, this.accentColor});

  factory Settings.fromJson(Map<String, dynamic> json) =>
      _$SettingsFromJson(json);

  final Duration timeout;

  @NullableColorConverter()
  final Color? accentColor;

  Map<String, dynamic> toJson() => _$SettingsToJson(this);
}
```

### With freezed

Annotate a constructor parameter, or the factory constructor to cover every
parameter of the matching type. An annotation on the class itself has no
effect, because freezed does not copy it to the code it generates.

```dart
@freezed
abstract class Settings with _$Settings {
  @DurationJsonConverter()
  const factory Settings({
    required Duration timeout,
    @NullableColorConverter() Color? accentColor,
  }) = _Settings;

  factory Settings.fromJson(Map<String, dynamic> json) =>
      _$SettingsFromJson(json);
}
```

### Without code generation

```dart
const DurationJsonConverter().toJson(const Duration(seconds: 1)); // 1000000
const NullableColorConverter().fromJson(null); // null
```

## Precision

- `DurationJsonConverter` is exact.
- `NullableColorConverter` is exact for colors made from 8-bit channels, such
  as `Color(0xFF112233)`. Finer channel values, for example from
  `withValues(alpha: 0.5)`, come back rounded to 8 bits. The result is always
  in the sRGB color space.

## Testing

Run the suite with coverage from `packages/json_converts`:

```sh
flutter test --coverage
```
