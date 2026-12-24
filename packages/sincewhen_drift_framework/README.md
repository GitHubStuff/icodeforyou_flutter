<!-- packages/sincewhen_drift_framework/README.md -->

# sincewhen_drift_framework

The Drift (SQLite) persistence layer for SinceWhen. It stores the records,
glossary entries and tag links defined in `sincewhen_models`, and registers
everything an app needs to reach them with one startup call.

## Features

- **One-call startup.** `SinceWhenStartup.start` registers the database, the
  DAOs and the repositories on a `GetIt` instance, then opens the database so
  it is ready before the user acts.
- **Three storage modes.** Application support folder, application documents
  folder, or in memory, chosen with a `SinceWhenConfiguration`.
- **Contracts, not Drift.** Repositories are registered against the
  interfaces from `sincewhen_models` (`SinceWhenRepository`,
  `GlossaryRepository`, `TagRepository`), so feature code never imports Drift.
- **Reactive queries.** Every list and count has a `watch…` stream that
  re-emits when the data changes.
- **Enforced foreign keys.** A tag link can only point at an existing record
  and glossary entry, and deleting either one deletes its tag links with it.
- **Unused colours on request.** `ColorCollector` returns random colours that
  no glossary entry is using yet.

## Getting started

This is a workspace package (`publish_to: none`, `resolution: workspace`), so
it is consumed from inside the monorepo rather than from pub.dev.

Add `sincewhen_drift_framework` and `sincewhen_models` to the `dependencies`
of the app's `pubspec.yaml`. Import the framework in the composition root
only:

```dart
import 'package:sincewhen_drift_framework/sincewhen_drift_framework.dart';
```

Everywhere else, import the models and contracts:

```dart
import 'package:sincewhen_models/sincewhen_models.dart';
```

The package itself depends on:

- `flutter`
- `drift`
- `get_it`
- `path`
- `path_provider`
- `sincewhen_models` (workspace package: entities and repository contracts)
- `extensions` (workspace package: colour to integer conversion)
- `random_color_generator` (workspace package: used by `ColorCollector`)

## Usage

### Start the subsystem

Call `SinceWhenStartup.start` once, at startup, with the `GetIt` instance and
a configuration:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SinceWhenStartup.start(
    GetIt.I,
    const SinceWhenAppFolderConfiguration(fileName: 'since_when.sqlite'),
  );

  runApp(const MyApp());
}
```

`start` registers first and opens second, in that order. Registration only
stores lazy factories; the open is what creates the file, builds the schema
and performs a first read. If the database cannot be opened, `start` throws.

### Choose where the data lives

| Configuration                                  | Storage                      |
| ---------------------------------------------- | ---------------------------- |
| `SinceWhenAppFolderConfiguration(fileName: …)` | Application support folder   |
| `SinceWhenDocumentsConfiguration(fileName: …)` | Application documents folder |
| `SinceWhenInMemoryConfiguration()`             | Memory only; lost on close   |

`SinceWhenConfiguration` is a sealed class, so a `switch` over it is
exhaustive.

### Read and write through the contracts

Resolve a repository by its contract type:

```dart
final records = GetIt.I<SinceWhenRepository>();
final glossary = GetIt.I<GlossaryRepository>();
final tags = GetIt.I<TagRepository>();

final record = await records.insertItem(
  const SinceWhenItem(
    id: 0, // ignored on insert; the database assigns it
    createdTimestamp: 1672531200000001,
    reviewedTimestamp: 1672531200000001,
    editedTimestamp: 1672531200000001,
    sequenceNumber: 0,
    content: 'First record',
  ),
);

final health = await glossary.insertItem(
  const GlossaryItem(
    id: 0,
    createdTimestamp: 1672531200000101,
    tag: 'Health',
    colorArgb: 0xFFE53935,
    descr: 'For health data',
  ),
);

await tags.insertItem(
  TagItem(
    id: 0,
    recordTimestamp: record.createdTimestamp,
    glossaryTimestamp: health.createdTimestamp,
  ),
);
```

Watch for changes:

```dart
final subscription = records.watchAllItems().listen((items) {
  debugPrint('${items.length} records');
});
```

### Repository operations

| Contract              | Reads                                                                                                                   | Writes                                   |
| --------------------- | ----------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| `SinceWhenRepository` | `allItems`, `watchAllItems`, `itemByCreatedTimestamp`, `itemCount`, `watchItemCount`                                    | `insertItem`, `updateItem`, `deleteItem` |
| `GlossaryRepository`  | `allItems`, `watchAllItems`, `allColorArgbValues`, `itemByTag`, `itemWithColor`, `itemCount`, `watchItemCount`          | `insertItem`, `updateItem`, `deleteItem` |
| `TagRepository`       | `allItems`, `watchAllItems`, `itemsForRecord`, `watchItemsForRecord`, `itemsForGlossary`, `itemCount`, `watchItemCount` | `insertItem`, `deleteItem`               |

`insertItem` returns the persisted row with its database-assigned `id`.
`updateItem` and `deleteItem` match on `id` and return `true` when a row was
affected.

### Pick colours that are not in use

```dart
final collector = ColorCollector(dao: GetIt.I<GlossaryItemsDao>());
final colours = await collector.getList(count: 12); // ARGB integers
```

The colours already in use are read once, as a snapshot. The unique
constraint on the colour column is still the final guard when the entry is
inserted.

### Open a database directly

Tests and tools that do not want `GetIt` can open a database themselves:

```dart
final database = SinceWhenDatabaseOpening.inMemory();
final count = await database.glossaryItemsDao.itemCount();
await database.close();
```

`SinceWhenDatabaseOpening.inAppFolder(fileName: …)` and
`SinceWhenDatabaseOpening.inDocumentFolder(fileName: …)` open the persisted
modes. They do not touch the folder until the first query.

## Data model

Three tables. Parent rows are linked by their `createdTimestamp`, not by
`id`.

| Table       | Row class       | Holds                                            |
| ----------- | --------------- | ------------------------------------------------ |
| `sinceWhen` | `SinceWhenItem` | A record: content, timestamps, optional parent   |
| `glossary`  | `GlossaryItem`  | A tag definition: tag, colour, description       |
| `tags`      | `TagItem`       | A link between one record and one glossary entry |

### Constraints

- **`sinceWhen`:** `createdTimestamp` is unique.
- **`glossary`:** `createdTimestamp`, `tag`, `colorArgb` and `descr` are each
  unique. `tag` and `descr` must not be empty.
- **`tags`:** the pair (`record_timestamp`, `glossary_timestamp`) is unique,
  so a record carries a given tag at most once.

An insert or update that breaks a constraint throws.

### Foreign keys

`tags.record_timestamp` references `sinceWhen.createdTimestamp`, and
`tags.glossary_timestamp` references `glossary.createdTimestamp`. Both are
declared `ON DELETE CASCADE`, and enforcement is switched on every time the
database is opened.

- Inserting a tag link whose record or glossary entry does not exist throws.
- Deleting a record deletes its tag links.
- Deleting a glossary entry deletes its tag links.
- Deleting a tag link leaves the record and the glossary entry in place.

SQLite leaves foreign keys off by default and does not store the setting in
the database file. `SinceWhenDatabase.migration` issues
`PRAGMA foreign_keys = ON` in its `beforeOpen` step. Keep that step when
adding an `onUpgrade` migration.

Switching enforcement on does not check rows that are already in a database.
A database file written before enforcement was added can still hold tag
links whose parent is gone.

## Additional information

### Package layout

| Path                                 | Contents                                                    |
| ------------------------------------ | ----------------------------------------------------------- |
| `lib/sincewhen_drift_framework.dart` | Public library                                              |
| `lib/src/sincewhen_startup.dart`     | `SinceWhenStartup` and the `SinceWhenConfiguration` classes |
| `lib/src/startup_methods.dart`       | Individual `register…` functions; not exported              |
| `lib/src/database/`                  | `SinceWhenDatabase` and `SinceWhenDatabaseOpening`          |
| `lib/src/tables/<name>_items/`       | One table and its DAO per folder                            |
| `lib/src/repositories/`              | Drift implementations of the `sincewhen_models` contracts   |
| `lib/src/glossary_items/`            | `ColorCollector`                                            |

All Drift statements live in the DAOs. The repositories only delegate.

### Changing the schema

`README-Cookbook.md` in this package is the step-by-step guide for adding,
renaming or removing columns, changing constraints, and adding a new table
across `sincewhen_models` and this package.

After any change to a table or a DAO, regenerate the Drift code from this
package's folder:

```sh
dart run build_runner build
```

While the app is in development `schemaVersion` stays at 1 and there are no
upgrade migrations, so a schema change also means deleting any persisted
development database file.

### Tests

Tests live under `test/src/`, mirroring `lib/src/`. They run against
`NativeDatabase.memory()` or a file in a temporary folder, so no device or
platform channel is needed. Run them from this package's folder:

```sh
flutter test
```

A test that inserts a tag link must insert its record and glossary entry
first, because foreign keys are enforced in tests too.

### Linting

The package uses the workspace lint set, `icodeforyou_lints`.

### License

See `LICENSE`.
