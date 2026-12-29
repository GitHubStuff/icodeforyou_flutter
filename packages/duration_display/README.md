# duration_display

Flutter widgets that show a duration in years, months, weeks, days, hours,
minutes and seconds. There are six looks, and they all follow the app's theme.

## Create a duration

Dart's `Duration` cannot hold months or years, so the widgets take a
`CalendarDuration`:

```dart
// From two dates. Both must be UTC, or both local.
final elapsed = CalendarDuration.between(start, end);

// From your own numbers.
const custom = CalendarDuration(years: 2, months: 3, days: 4);

// From a Duration, with weeks as the largest unit.
final short = CalendarDuration.fromDuration(const Duration(hours: 30));
```

`between` takes any `DateTime`, so a `DateTimeKeeper` works too:
`CalendarDuration.between(startKeeper.now(), endKeeper.now())`.

## Show it

Every picture shows 2 years, 3 months, 1 week, 4 days, 6 hours, 30 minutes and
15 seconds.

### DurationThumbnail

The largest units on one short line, for pills and small texts. It shows two
units unless you set `maxUnits`.

```dart
Chip(label: DurationThumbnail(value: elapsed));
```

<img src="readme/duration_thumbnail.png" width="113" alt="A pill that reads 2y 3mo">

### DurationFull

Each number centered above its caption, across or down.

```dart
DurationFull(value: elapsed);
```

<img src="readme/duration_full.png" width="680" alt="Seven large numbers in a row, each above its caption">

```dart
DurationFull(
  value: elapsed,
  axis: Axis.vertical,
  format: const DurationFormat(smallestUnit: DurationUnit.day),
);
```

<img src="readme/duration_full_vertical.png" width="104" alt="Years, months, weeks and days below each other">

### DurationBoard

A small timer board, as tiles or on one line.

```dart
DurationBoard(value: elapsed);
```

<img src="readme/duration_board.png" width="378" alt="A dark timer board with a tile for each number">

```dart
DurationBoard(value: elapsed, style: DurationBoardStyle.line);
```

<img src="readme/duration_board_line.png" width="295" alt="A dark timer board that reads 2y 3mo 1w 4d 06:30:15">

### DurationHeadline

The largest unit big, and the rest small below it.

```dart
DurationHeadline(value: elapsed);
```

<img src="readme/duration_headline.png" width="475" alt="A large 2 years above a small line with the other units">

### DurationSentence

A sentence, for use inside normal text.

```dart
DurationSentence(value: elapsed);
```

<img src="readme/duration_sentence.png" width="487" alt="The whole duration written out as a sentence">

### DurationRings

Each number in a ring that fills toward the next larger unit.

```dart
DurationRings(value: elapsed);
```

<img src="readme/duration_rings.png" width="680" alt="Seven rings, each filled in proportion to its number">

## Keep it live

`DurationTicker` starts at a duration and counts on from there, or down:

```dart
DurationTicker(
  value: const CalendarDuration(minutes: 5),
  countDown: true,
  builder: (context, value) => DurationBoard(value: value),
);
```

For the time between two dates, use `between`:

```dart
DurationTicker.between(
  start: () => launch,
  end: DateTime.now,
  builder: (context, value) => Chip(label: DurationThumbnail(value: value)),
);
```

- **After zero:** a countdown goes on below zero, so check `value.isNegative` to
  show something else.
- **Starting over:** a count starts when it first appears. It starts over with
  a new `value`, or when it is removed and shown again, as happens to items
  that scroll out of a `ListView`.
- **Months:** a custom duration has no dates, so month lengths are counted from
  the first day of the current month.
- **Other clocks:** pass `keeper.now` of a `DateTimeKeeper` as `clock`,
  `start` or `end`. The display follows its rate, pauses and jumps.
- **Cost:** the clocks are read every 100 milliseconds, but the look is built
  again only when the duration changes by a second. Set `checkEvery` to read
  them less often, for example when you show only days.

## Choose the units

Every widget takes the same flags:

```dart
DurationBoard(
  value: elapsed,
  format: const DurationFormat(compressAt: DurationUnit.month),
);
```

| Flag               | Default  | Effect                                                         |
| ------------------ | -------- | -------------------------------------------------------------- |
| `showLeadingZeros` | `false`  | Shows the zeros left of the first number above zero            |
| `showWeeks`        | `true`   | When false, weeks are counted as days                          |
| `compressAt`       | not set  | Counts this unit and every larger one in the next smaller unit |
| `smallestUnit`     | `second` | Leaves out anything smaller, without rounding up               |

With `compressAt: DurationUnit.month`, 2 years, 3 months and 1 week become 118
weeks and 2 days. This is exact for a duration made from two dates. Other
durations count a month as 30.44 days, the calendar's average.

`compressAt` must be larger than `smallestUnit`.

## Change the styles

If you set nothing, the colors and text styles follow your app's theme.

### Thumbnail and sentence

`DurationThumbnail` and `DurationSentence` take the text style around them, like
a normal `Text`:

```dart
Chip(
  label: DefaultTextStyle.merge(
    style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
    child: DurationThumbnail(value: elapsed),
  ),
);
```

<img src="readme/style_thumbnail.png" width="113" alt="A pill with 2y 3mo in bold teal">

```dart
DefaultTextStyle.merge(
  style: const TextStyle(
    color: Colors.deepPurple,
    fontSize: 18,
    fontStyle: FontStyle.italic,
  ),
  child: DurationSentence(value: elapsed),
);
```

<img src="readme/style_sentence.png" width="612" alt="The sentence in larger purple italics">

### The other looks

`DurationFull`, `DurationBoard`, `DurationHeadline` and `DurationRings` take their
styles from `DurationDisplayTheme`. Start from the default, change what you need,
and add it to your theme:

```dart
final theme = ThemeData(colorSchemeSeed: Colors.indigo);
final base = DurationDisplayTheme.from(theme);

final styled = theme.copyWith(
  extensions: [
    base.copyWith(ringColor: Colors.pink),
  ],
);

// For the whole app.
MaterialApp(theme: styled, home: const HomePage());

// For one widget only.
Theme(data: styled, child: DurationRings(value: elapsed));
```

`extensions` replaces the ones your theme already has, so list those too.

The examples below show only the `base.copyWith` part.

#### DurationFull

```dart
base.copyWith(
  numberStyle: base.numberStyle.copyWith(color: Colors.teal),
  captionStyle: base.captionStyle.copyWith(color: Colors.blueGrey),
)
```

<img src="readme/style_full.png" width="680" alt="Large teal numbers with blue-grey captions">

#### DurationBoard

```dart
base.copyWith(
  boardColor: Colors.black,
  tileColor: Colors.grey.shade900,
  boardNumberStyle: base.boardNumberStyle.copyWith(color: Colors.amber),
  boardCaptionStyle: base.boardCaptionStyle.copyWith(color: Colors.white70),
)
```

<img src="readme/style_board.png" width="378" alt="A black timer board with amber numbers">

#### DurationBoard on one line

```dart
base.copyWith(
  boardColor: Colors.indigo,
  boardNumberStyle: base.boardNumberStyle.copyWith(color: Colors.white),
  boardSymbolStyle: base.boardSymbolStyle.copyWith(color: Colors.amber),
)
```

<img src="readme/style_board_line.png" width="295" alt="An indigo board with white numbers and amber units">

#### DurationHeadline

```dart
base.copyWith(
  headlineStyle: base.headlineStyle.copyWith(
    color: Colors.deepOrange,
    fontWeight: FontWeight.bold,
  ),
  headlineUnitStyle: base.headlineUnitStyle.copyWith(
    color: Colors.deepOrange,
  ),
  captionStyle: base.captionStyle.copyWith(color: Colors.brown),
)
```

<img src="readme/style_headline.png" width="475" alt="A bold orange 2 years above a brown line">

#### DurationRings

```dart
base.copyWith(
  ringColor: Colors.pink,
  ringTrackColor: Colors.pink.shade50,
  ringNumberStyle: base.ringNumberStyle.copyWith(color: Colors.pink),
  captionStyle: base.captionStyle.copyWith(color: Colors.purple),
)
```

<img src="readme/style_rings.png" width="680" alt="Pink rings with pink numbers and purple captions">

### Every style

| Widget                    | Text styles                                          | Colors                        |
| ------------------------- | ---------------------------------------------------- | ----------------------------- |
| `DurationFull`            | `numberStyle`, `captionStyle`                        |                               |
| `DurationBoard`           | `boardNumberStyle`, `boardCaptionStyle`              | `boardColor`, `tileColor`     |
| `DurationBoard`, one line | `boardNumberStyle`, `boardSymbolStyle`               | `boardColor`                  |
| `DurationHeadline`        | `headlineStyle`, `headlineUnitStyle`, `captionStyle` |                               |
| `DurationRings`           | `ringNumberStyle`, `captionStyle`                    | `ringColor`, `ringTrackColor` |

`spacing` sets the space between the units of `DurationFull` and `DurationRings`.

## Extend it

For another language, extend `DurationLabels` and pass it as `labels`. To add a
look of your own, extend `DurationLook`.

## Conclusion

Be kind to each other
