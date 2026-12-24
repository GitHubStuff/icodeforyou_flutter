<!-- packages/length_colored_border_field/CHANGELOG.md -->

# Changelog

## Unreleased

- Fixed the package being unusable without `src` imports: the barrel now
  exports `ColorPoint` and `ColorPointRamp`.
- Fixed a new `controller` being ignored after the first build.
- Fixed the counter and the border color counting an emoji as two or more
  characters, while `maxLength` counts it as one.
- Fixed the field losing focus when `maxLength` is switched on or off.
- `maxLength` now asserts that it is greater than zero.
- Replaced the README template.

## 1.0.0

- Initial version.
