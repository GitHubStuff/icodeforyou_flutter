# platform_tools

Platform detection for Flutter applications.

## Features

- `OSPlatform`: one exhaustive enum for Android, Fuchsia, iOS, Linux, macOS,
  web and Windows.
- `UnsupportedPlatformException`: reports a platform that an operation cannot
  handle.

## Usage

```dart
import 'package:platform_tools/platform_tools.dart';

String storageName() => switch (OSPlatform.current) {
  OSPlatform.web => 'session',
  OSPlatform.android || OSPlatform.iOS => 'secure',
  OSPlatform.linux || OSPlatform.macOS || OSPlatform.windows => 'file',
  OSPlatform.fuchsia => throw const UnsupportedPlatformException(
    OSPlatform.fuchsia,
  ),
};
```

`OSPlatform.current` returns `OSPlatform.web` in every browser, whatever
operating system hosts it. `OSPlatform.isMobile()` is `true` only for native
Android and iOS.

## Testing

Force a platform with `OSPlatform.override`, and clear it in `tearDown`:

```dart
setUp(() => OSPlatform.override(to: OSPlatform.iOS));
tearDown(OSPlatform.override);
```

The override works only where asserts are enabled (debug builds and
`flutter test`). In profile and release builds it does nothing.
