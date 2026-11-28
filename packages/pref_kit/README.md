# PrefKit

A small key-value preference wrapper. It puts a storage contract,
`StorageAbstract`, in front of `shared_preferences`, so application code
depends on an abstraction instead of on the plugin.

## Features

- `StorageAbstract`: the contract for persistent key-value storage, with
  `initialize`, `getString` and `setString`.
- `AsyncStorage`: an implementation of `StorageAbstract` backed by
  `SharedPreferencesAsync`.
- `getString` takes an optional `defaultValue`, returned when the key has no
  stored value.
- Misuse fails loudly: reading or writing before initialization, or
  initializing twice, throws a typed error from `custom_errors`.

## Getting started

PrefKit is a private workspace package (`publish_to: none`,
`resolution: workspace`). It is not on pub.dev.

Prerequisites:

- A Flutter project. `shared_preferences` is a Flutter plugin, so PrefKit
  cannot run in a pure Dart program.
- Membership in the same pub workspace as `packages/pref_kit`.

Add the package to the consuming package's `pubspec.yaml`:

```yaml
dependencies:
  pref_kit:
```

Then import the root library:

```dart
import 'package:pref_kit/pref_kit.dart';
```

## Usage

Create the storage once at startup and initialize it before any read or
write. Pass it on as a `StorageAbstract`, so callers never name the
implementation.

```dart
import 'package:pref_kit/pref_kit.dart' show AsyncStorage, StorageAbstract;

Future<StorageAbstract> createStorage() async {
  final storage = AsyncStorage();
  await storage.initialize();
  return storage;
}

Future<void> saveSessionToken(StorageAbstract storage, String token) async {
  await storage.setString('session_token', string: token);
}

Future<String?> readSessionToken(StorageAbstract storage) {
  return storage.getString('session_token');
}

Future<String?> readTheme(StorageAbstract storage) {
  return storage.getString('theme', defaultValue: 'system');
}
```

In a Flutter app, call `WidgetsFlutterBinding.ensureInitialized()` before
`createStorage()` when it runs ahead of `runApp`.

### Initialization rules

`AsyncStorage` keeps one `SharedPreferencesAsync` instance in a static
field, shared by every `AsyncStorage` object in the process.

| Call                                    | Result                           |
| --------------------------------------- | -------------------------------- |
| `initialize()`, first call in a process | Returns `true`                   |
| `initialize()`, any later call          | Throws `AlreadyInitializedError` |
| `getString()` before `initialize()`     | Throws `NotInitializedError`     |
| `setString()` before `initialize()`     | Throws `NotInitializedError`     |
| `getString()` for a missing key         | Returns `defaultValue` or `null` |
| `setString()` after `initialize()`      | Returns `true`                   |

Two consequences follow from the shared field:

- Call `initialize()` exactly once per process. A second call throws, even
  on a different `AsyncStorage` object.
- Once any `AsyncStorage` object has been initialized, every other
  `AsyncStorage` object can read and write without its own `initialize()`
  call.

`AlreadyInitializedError` and `NotInitializedError` come from the
`custom_errors` package.

### Writing another implementation

Implement `StorageAbstract` to put a different storage mechanism behind the
same contract:

```dart
import 'package:pref_kit/pref_kit.dart' show StorageAbstract;

class InMemoryStorage implements StorageAbstract {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<bool> initialize() async => true;

  @override
  Future<String?> getString(
    String stringKey, {
    String? defaultValue,
  }) async {
    return _data[stringKey] ?? defaultValue;
  }

  @override
  Future<bool> setString(
    String stringKey, {
    required String string,
  }) async {
    _data[stringKey] = string;
    return true;
  }
}
```

## Additional information

- Tests: `test/src/domain/storage_abstract_test.dart` holds
  `testStorageContract`, a reusable suite that checks any `StorageAbstract`
  implementation against the contract. Run a new implementation through it.
- Changes: see [CHANGELOG.md](CHANGELOG.md).
- License: MIT, copyright icodeforyou.com. See [LICENSE](LICENSE).
