<!-- packages/extended_stateful_widget/CHANGELOG.md -->

# Changelog

## Unreleased

- Replaced the README and changelog, which described `ext_widget`.
- Corrected the documentation of `afterFirstLayout`: it is called at most
  once, and `Scaffold.of(context)` does not find the state's own `Scaffold`.
- Documented that the initial `reportTextScaleFactor` call arrives during
  `super.initState()`.
- Fixed the unresolved `PlatformDispatcher` references in the API docs.

## 1.0.0

- Initial version.
