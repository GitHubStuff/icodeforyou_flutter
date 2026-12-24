# // packages/ext_color

## Unreleased

- Fixed `ColorExt.toInt()` returning a corrupt value for wide-gamut colors
  with channels outside 0.0 to 1.0; they are now clamped.
- Corrected the documentation of `contrastingColor()` and `ColorPair`.

## 1.0.0

- Initial version.
