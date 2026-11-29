# // packages/pref_kit

All notable changes to this package are documented in this file.

The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this package
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-11-16

### Added

- `StorageAbstract`: the contract for persistent key-value storage, with
  `initialize`, `getString` and `setString`.
- `AsyncStorage`: an implementation of `StorageAbstract` backed by
  `SharedPreferencesAsync`.
- Optional `defaultValue` on `getString`, returned when the key has no
  stored value.
- `AlreadyInitializedError` when `AsyncStorage.initialize` is called more
  than once in a process.
- `NotInitializedError` when `AsyncStorage.getString` or
  `AsyncStorage.setString` is called before `initialize`.
- `testStorageContract`: a reusable test suite that checks any
  `StorageAbstract` implementation against the contract.
- Root library `package:pref_kit/pref_kit.dart`, exporting `StorageAbstract`
  and `AsyncStorage`.
