# // packages/crash_screen

## Unreleased

- **Breaking:** `resumePath` is now the callback `onResume` on `CrashScreen` and
  `CrashScreenArgs`, so the package no longer depends on `go_router`.
- Fixed: the gap above the resume button was doubled when there was no report
  button, and an empty gap was left when there were no buttons.

## 1.0.0

- Initial version.
