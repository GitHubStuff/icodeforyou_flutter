# // packages/datetime_delta

## Unreleased

- **Breaking:** `firstDateTimeUnit` now counts the whole difference from that
  unit down. It used to drop the coarser units, so 26 months counted from days
  gave only the 4 days left over.
- **Breaking:** two identical instants give `0` for every requested unit instead
  of `null`.
- Fixed: differences ending in the first weeks that `DateTime` supports could
  step outside its range.
- Throws an `ArgumentError` when a difference has more microseconds than an
  `int` can hold, instead of returning a wrapped count.

## 1.0.0

- Initial version.
