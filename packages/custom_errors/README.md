<!-- packages/custom_errors/README.md -->

# custom_errors

Shared `Error` and `Exception` types for the `icodeforyou_flutter` monorepo.

The package holds two kinds of type, and the base class says which is which:

- **`Error` types** report **programmer faults** — a lifecycle rule was
  broken or a plugin call faulted. They are meant to surface during
  development and be fixed at the call site, not caught and recovered from
  at runtime.
- **`Exception` types** report **recoverable runtime failures** — an
  operation that can legitimately fail in a correct program. Callers are
  expected to catch them.

## Features

| Type                      | Kind        | Throw it when                                      |
| ------------------------- | ----------- | -------------------------------------------------- |
| `AlreadyInitializedError` | `Error`     | something is initialized a second time             |
| `NotInitializedError`     | `Error`     | something is used before it has been initialized   |
| `PluginError`             | `Error`     | a plugin call fails in a way that is unrecoverable |
| `ThemeStorageException`   | `Exception` | persisted theme state cannot be read or written    |

- Pure Dart: no Flutter dependency, usable from any package or program.
- One `message` field per type, naming the entity or call at fault.
- A fixed, predictable `toString()` for logs and test assertions.

## Getting started

Add `custom_errors` to the `dependencies` of the consuming package's
`pubspec.yaml`, then import the barrel:

```dart
import 'package:custom_errors/custom_errors.dart';
```

## Usage

In every type the `message` is the **name** of the thing at fault — a
field, a service, or a call — and `toString()` builds the sentence around
it. Pass `'_isHidden'`, not `'_isHidden was not initialized'`.

### NotInitializedError

Throw it from a guard when state is read before it has been set up.

```dart
import 'package:custom_errors/custom_errors.dart';

class StatusBarState {
  bool? _isHidden;

  bool get isHidden {
    final isHidden = _isHidden;
    if (isHidden == null) {
      throw NotInitializedError('_isHidden');
    }
    return isHidden;
  }

  void initialize({required bool isHidden}) => _isHidden = isHidden;
}
```

```text
NotInitializedError: _isHidden must be initialized before use.
```

### AlreadyInitializedError

Throw it when a one-shot initializer is called again.

```dart
import 'package:custom_errors/custom_errors.dart';

class ThemeModeRegistry {
  bool _isInitialized = false;

  void initialize() {
    if (_isInitialized) {
      throw AlreadyInitializedError('ThemeModeRegistry');
    }
    _isInitialized = true;
  }
}
```

```text
AlreadyInitializedError: ThemeModeRegistry has been initialized already
```

### PluginError

Throw it when a platform call fails and there is nothing sensible the
caller can do about it. The `message` names the call that faulted.

```dart
import 'package:custom_errors/custom_errors.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('status_bar_ios');

Future<void> setHidden({required bool isHidden}) async {
  try {
    await _channel.invokeMethod<void>('setHidden', isHidden);
  } on PlatformException {
    throw PluginError('status_bar_ios.setHidden');
  }
}
```

```text
PluginError: status_bar_ios.setHidden faulted on call
```

### ThemeStorageException

Throw it when theme persistence fails. The `message` names the storage
operation that failed. Unlike the three errors above, this one is meant to
be caught.

```dart
import 'package:custom_errors/custom_errors.dart';
import 'package:material_ui/material_ui.dart';

Future<void> saveThemeMode(ThemeStorage storage, ThemeMode mode) async {
  try {
    await storage.write(mode);
  } on ThemeStorageException {
    // Keep the in-memory mode; the choice is simply not persisted.
  }
}
```

```text
ThemeStorageException: ThemeMode write failed
```

A test fake states the same failure contract in its type:

```dart
class FakeThemeStorage implements ThemeStorage {
  ThemeStorageException? writeError;

  final List<ThemeMode> writes = <ThemeMode>[];

  @override
  Future<void> write(ThemeMode newMode) async {
    final error = writeError;
    if (error != null) {
      throw error;
    }
    writes.add(newMode);
  }
}
```

### Reading the message

`message` is public on all four types, so the raw name is available
without parsing `toString()`:

```dart
final error = NotInitializedError('_isHidden');

print(error.message); // _isHidden
print(error); // NotInitializedError: _isHidden must be initialized before use.
```

### Asserting in tests

```dart
import 'package:custom_errors/custom_errors.dart';
import 'package:test/test.dart';

void main() {
  test('reading isHidden before initialize throws', () {
    expect(
      () => StatusBarState().isHidden,
      throwsA(
        isA<NotInitializedError>().having(
          (error) => error.message,
          'message',
          '_isHidden',
        ),
      ),
    );
  });
}
```

## Output reference

| Constructor call               | `toString()`                                              |
| ------------------------------ | --------------------------------------------------------- |
| `NotInitializedError('x')`     | `NotInitializedError: x must be initialized before use.`  |
| `AlreadyInitializedError('x')` | `AlreadyInitializedError: x has been initialized already` |
| `PluginError('x')`             | `PluginError: x faulted on call`                          |
| `ThemeStorageException('x')`   | `ThemeStorageException: x failed`                         |

## Testing

Run the suite with coverage from `packages/custom_errors`:

```sh
dart test --coverage-path=coverage/lcov.info
```

## Additional information

- Widgetbook use cases live in
  `programs/widgetbook_workspace/lib/packages/custom_errors/`.
- Catching the `Error` types in production code hides the bug they
  report; fix the call order or the plugin call instead.
- Catching `ThemeStorageException` is the intended use: handle it where
  the storage call is made.
