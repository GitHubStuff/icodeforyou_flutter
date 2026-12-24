<!-- packages/async_storage/README.md -->

# AsyncStorage

Asynchronous key-value storage of atomic values, behind one contract.

| Class                  | Backed by                     | Values survive a restart |
| ---------------------- | ----------------------------- | ------------------------ |
| `AsyncStorage`         | `SharedPreferencesAsync`      | Yes                      |
| `AsyncStorageInMemory` | A `Map` owned by the instance | No                       |

Both implement `AsyncStorageAbstract`. Depend on that contract and choose the
implementation where the app, or the test, is composed.

## Usage

```dart
import 'package:async_storage/async_storage.dart';

Future<void> saveTheme(AsyncStorageAbstract storage) =>
    storage.setString('theme', value: 'dark');
```

On a device:

```dart
await saveTheme(AsyncStorage());
```

In a test, with no platform plugin to register:

```dart
final storage = AsyncStorageInMemory();

await saveTheme(storage);

expect(await storage.getString('theme'), 'dark');
```

`getString` completes with `null` when nothing is stored under the key.
