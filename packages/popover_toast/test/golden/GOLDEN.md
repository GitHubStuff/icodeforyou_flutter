<!-- packages/popover_toast/test/golden/GOLDEN.md -->

# popover_toast golden tests

How the `PopoverToast` render in `goldens/` is produced, and how to
regenerate it.

## 1. Folder layout

```
packages/popover_toast/
  dart_test.yaml                       ← registers and excludes the tag
  test/
    analysis_options.yaml
    src/
      popover_toast_test.dart          ← behaviour tests; feed LCOV
    golden/
      GOLDEN.md                        ← this file
      popover_toast_test.dart          ← the golden test
      goldens/
        popover_toast_shown.png        ← the render it writes
```

The golden test lives apart from `test/src/` so that folder stays the pure
behaviour suite behind the coverage target.

## 2. The golden test

`test/golden/popover_toast_test.dart` holds one scenario:

| Test                                                    | Output                            |
| ------------------------------------------------------- | --------------------------------- |
| `PopoverToast renders over the host screen while shown` | `goldens/popover_toast_shown.png` |

It pumps a small host screen (an app bar and a button pinned to the
bottom), taps the button to call `PopoverToast.show`, and captures the
whole `MaterialApp`: the host screen dimmed by the barrier, with the
popover's card centred on top.

Four details that are easy to get wrong:

- **The tag goes on `testWidgets`, not on a `group`.** The test passes
  `tags: ['golden']` directly. A tag applied through `group` is not picked
  up by the tag selectors used below.
- **The surface size is fixed.** `setSurfaceSize(const Size(400, 800))`
  makes the render the same size on every machine, and a tear-down resets
  it.
- **The popover is given a long `duration`.** `PopoverToast` dismisses
  itself on a timer (750 ms by default). The test passes five seconds so
  the timer cannot fire between presenting the popover and capturing it.
  `pumpAndSettle` waits on frames, not timers, so the long timer does not
  hold it up.
- **The timer is allowed to finish.** After the capture the test pumps the
  full `duration` and settles, so the popover dismisses itself and no timer
  is left pending when the test ends.

## 3. The tag and its exclusion

`dart_test.yaml` registers the tag and excludes it from every normal run:

```yaml
# packages/popover_toast/dart_test.yaml
tags:
  golden:
    description: Writes PNG goldens. Platform-specific; run locally on macOS.

exclude_tags: golden
```

Rasterisation is not byte-identical between macOS and Linux, so a golden
written on a Mac would fail on CI. Excluding the tag keeps the coverage run
independent of a pixel comparison. The golden test adds no coverage and
needs none; it is documentation, not verification.

Because the exclusion is in `dart_test.yaml`, the normal run needs no extra
flag:

```sh
fvm flutter test --coverage
```

## 4. Regenerate the PNG

Run this on macOS after any change to how `PopoverToast` looks.

1. In `dart_test.yaml`, comment out the exclusion:

   ```yaml
   # exclude_tags: golden
   ```

2. Write the golden. From the monorepo root:

   ```sh
   melos exec --scope="popover_toast" -- fvm flutter test --update-goldens --tags golden
   ```

   Or from inside `packages/popover_toast`:

   ```sh
   fvm flutter test --update-goldens --tags golden
   ```

   The run ends with `All tests passed!` and overwrites
   `test/golden/goldens/popover_toast_shown.png`.

3. Restore the exclusion in `dart_test.yaml`:

   ```yaml
   exclude_tags: golden
   ```

4. Commit the PNG.

To compare against the committed PNG without rewriting it, do the same
steps but leave out `--update-goldens`:

```sh
fvm flutter test --tags golden
```

### If it says "No tests match the requested tag selectors"

Either the exclusion in `dart_test.yaml` is still active (step 1), or a new
test is missing `tags: ['golden']` on its `testWidgets` call.

## 5. Add a scenario

Add one more `testWidgets` to `test/golden/popover_toast_test.dart`:

- pass `tags: golden`, the constant already declared at the top of `main`;
- present the popover with whatever arguments the scenario needs, for
  example `alignment`, `barrierColor` or `barrierDismissible: false`;
- give it the long `duration` constant, capture with `matchesGoldenFile`
  under a new file name in `goldens/`, then pump that duration and settle
  so the popover dismisses before the test ends.

Then regenerate as in section 4.

## 6. Use the render

`goldens/popover_toast_shown.png` is the package's visual documentation.
Embed it from the package `README.md` with a relative path:

```markdown
![PopoverToast shown over a host screen](test/golden/goldens/popover_toast_shown.png)
```
