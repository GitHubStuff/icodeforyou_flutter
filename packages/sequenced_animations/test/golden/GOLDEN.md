<!-- packages/sequenced_animations/test/golden/GOLDEN.md -->

# sequenced_animations golden tests

How the render in `goldens/` is produced, and how to regenerate it.

## 1. Folder layout

```
packages/sequenced_animations/
  dart_test.yaml                         ← registers and excludes the tag
  test/
    analysis_options.yaml
    src/
      core/                              ← behaviour tests; feed LCOV
      widgets/                           ← behaviour tests; feed LCOV
    golden/
      GOLDEN.md                          ← this file
      sequenced_animations_test.dart     ← the golden test
      goldens/
        sequenced_grow.png               ← the render it writes
```

The golden test lives apart from `test/src/` so that folder stays the pure
behaviour suite behind the coverage target.

## 2. The golden test

`test/golden/sequenced_animations_test.dart` holds one scenario:

| Test                                    | Output                       |
| --------------------------------------- | ---------------------------- |
| `SequencedAnimations renders correctly` | `goldens/sequenced_grow.png` |

It pumps a `SequencedGrow` around the text `Hi Friend`, with two ranges:
scale `0` to `1.5` over 950 ms, then `1.5` back to `1` over 100 ms. No
controller is passed, so the widget plays the sequence once on its own.
The test settles and captures the `SequencedGrow`, so the PNG shows the
**end state** of the sequence: the text at its natural size.

Four details that are easy to get wrong:

- **The tag goes on `testWidgets`, not on a `group`.** The test passes
  `tags: ['golden']` directly. A tag applied through `group` is not picked
  up by the tag selectors used below.
- **The surface size is fixed.** `setSurfaceSize(const Size(800, 600))`
  makes the render the same size on every machine, and a tear-down resets
  it.
- **A golden is one frame.** `pumpAndSettle` runs the internal controller
  to completion before the capture. To capture a moment part-way through,
  drive the widget with an external `AnimationController`, set its `value`
  and pump once, instead of settling.
- **The image pre-cache step is for images only.** The test looks for an
  `Image` under the `SequencedGrow` and pre-caches it inside `runAsync`,
  because image decoding does not complete on the test's fake clock. The
  current scenario's child is text, so the step finds nothing and does
  nothing; it matters only for a scenario whose child contains an `Image`.

## 3. The tag and its exclusion

`dart_test.yaml` registers the tag and excludes it from every normal run:

```yaml
# packages/sequenced_animations/dart_test.yaml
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

Run this on macOS after any change to how the widgets render.

1. In `dart_test.yaml`, comment out the exclusion:

   ```yaml
   # exclude_tags: golden
   ```

2. Write the golden. From the monorepo root:

   ```sh
   melos exec --scope="sequenced_animations" -- fvm flutter test --update-goldens --tags golden
   ```

   Or from inside `packages/sequenced_animations`:

   ```sh
   fvm flutter test --update-goldens --tags golden
   ```

   The run ends with `All tests passed!` and overwrites
   `test/golden/goldens/sequenced_grow.png`.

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

Add one more `testWidgets` to
`test/golden/sequenced_animations_test.dart`:

- pass `tags: golden`, the constant already declared at the top of `main`;
- pump the widget to render (`SequencedGrow`, `SequencedOpacity` or
  `SequencedRotation`) with the ranges the scenario needs;
- settle to capture the end state, or drive an external controller to the
  moment to capture;
- capture with `matchesGoldenFile` under a new file name in `goldens/`.

Then regenerate as in section 4.

## 6. Use the render

`goldens/sequenced_grow.png` is the package's visual documentation. Embed
it from the package `README.md` with a relative path:

```markdown
![SequencedGrow at the end of its sequence](test/golden/goldens/sequenced_grow.png)
```
