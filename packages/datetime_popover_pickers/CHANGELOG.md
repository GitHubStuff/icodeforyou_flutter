## 1.0.1

* Fix `DatePicker`, `TimePicker` and `FatPicker` being unreadable when the
  `CupertinoTheme` or system setting does not match the surface, such as
  black labels on a dark `Theme` inside a light app. The pickers now take
  light or dark from the surrounding text colour, unless a `CupertinoTheme`
  is closer.
* Fix greyed-out days in `DatePicker` always using the light-mode shade.
* Fix dynamic colours in `textStyle`, such as `CupertinoColors.activeBlue`,
  always using their light-mode shade.
* Correct the `PickerSize` preset names, sizes and default in the README and
  doc comments.

## 0.0.1

* TODO: Describe initial release.
