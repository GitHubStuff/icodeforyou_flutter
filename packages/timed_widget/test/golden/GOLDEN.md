# TimedWidget — rendering the widget to PNG

## 1. Folder layout

```
packages/timed_widget/
  dart_test.yaml                       ← exists (step 3)
  test/
    analysis_options.yaml              ← exists
    src/                               ← exists: unit/widget tests
    golden/                            ← exists
      GOLDEN.md                        ← this file
      timed_widget_golden_test.dart    ← the golden test (step 2)
      goldens/                         ← new, empty; the test fills it
```

Goldens live in their own folder so `test/src/` stays the pure behaviour
suite that feeds the LCOV target.

## 2. The golden test

One file, `test/golden/timed_widget_golden_test.dart`, one PNG per
scenario. Three small pieces do the work:

- `_sizeView` sizes the test view to `_kViewport` at a 1:1 pixel ratio
  and restores it when the test ends.
- `_Subject` wraps `TimedWidget` in a `RepaintBoundary`, so the captured
  image is exactly the widget and nothing else.
- `_expectGolden('<name>')` compares against
  `goldens/timed_widget_<name>.png`.

`TimedWidget` paints nothing of its own; the PNG is its child. The child
is a solid `ColoredBox`, so the golden does not depend on font rendering.

Three details that are easy to get wrong:

- **`tags` go on `testWidgets()`, NOT on `group`.** The file
  `test/golden/timed_widget_golden_test.dart` shows how a `testWidgets()`
  call carries the tag.
- **Drain the timer.** `TimedWidget` starts a `Timer` in `initState`. A
  test that ends while it is pending fails, so each test pumps
  `_kDuration` after the capture (or removes the widget).
- **Pass `duration` explicitly.** The goldens must not depend on the
  widget's default.

To add a scenario: one more `testWidgets` with an `_expectGolden` call and
a new name. Adjust `_kViewport` if a scenario's child needs more room.

## 3. Register the tag

**THIS IS AUTO-COPIED FROM THE BRICK**

```yaml
# packages/timed_widget/dart_test.yaml
tags:
  golden:
    description: Writes PNG goldens. Platform-specific; run locally on macOS.

# CI/CD do not create .png images that are the same as the imanages in
# 'golden' tests. tests in the test/golden folder have a 'golden' tag in
# test in the *_test.dat files with "tags: golden", these will not be run.
# NOTE: To run the golden test locally or from melos comment out this line.
exclude_tags: golden
# make sure to comment it out when done.
```

## 4. Generate the PNGs

First comment out `exclude_tags: golden` in `dart_test.yaml`; while it is
active the golden tests are skipped even when `--tags golden` is passed.

From the monorepo root:

```sh
melos exec --scope="timed_widget" -- fvm flutter test --update-goldens --tags golden
```

Or inside the package:

```sh
cd packages/timed_widget
fvm flutter test --update-goldens --tags golden
```

Expected tail of the output: `00:0x +1: All tests passed!`

Output:

```
packages/timed_widget/test/golden/goldens/
  timed_widget_running.png
```

Re-run after any change to the widget; `--update-goldens` overwrites.

When done, restore `exclude_tags: golden` in `dart_test.yaml`.

### If it says "No tests match the requested tag selectors"

Either `exclude_tags: golden` is still active in `dart_test.yaml`, or the
tag is missing from the `testWidgets` calls. It cannot be applied via
`group` (step 2).

## 5. Keep goldens out of the coverage run

Rasterisation is not byte-identical across macOS and Linux. Keep the tag
out of the normal run so the 100% LCOV gate never depends on a pixel
diff. `exclude_tags: golden` in `dart_test.yaml` (step 3) does this for
every run, so the plain coverage command needs no extra flag:

```sh
fvm flutter test --coverage
```

The golden files contribute no coverage and require none; they are
documentation, not verification.

## 6. Commit the PNGs and use them

Commit `test/golden/goldens/*.png` — they are the package's visual
documentation. The `README.md` is still the pub template with every
section reading `TODO`; replace it and embed the render:

```markdown
# timed_widget

Displays its child widget for a specified duration.

![TimedWidget](test/golden/goldens/timed_widget_running.png)
```

## Quick reference

```sh
# Regenerate timed_widget's PNGs (exclude_tags commented out first)
melos exec --scope="timed_widget" -- fvm flutter test --update-goldens --tags golden
```

Output folder: `packages/timed_widget/test/golden/goldens/`
