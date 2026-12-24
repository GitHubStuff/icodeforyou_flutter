# search_widget

A rounded search field that can be typed or dictated into.

| Platform | Look |
| --- | --- |
| Android, Linux | Material |
| iOS, macOS, web, Windows | Cupertino |
| Fuchsia | Throws `UnimplementedError` |

The platform comes from `OSPlatform.current` in `platform_tools`, so web looks
Cupertino whatever operating system hosts the browser.

## Usage

```dart
SearchWidget(
  speechInput: getIt<SpeechInputAbstract>(),
  onChanged: (text) {},
  onSubmitted: (text) {},
  onSpeechError: (error) {},
);
```

Register `SpeechInputAbstract` and add the microphone permissions as described
in the `speech_input` README.

The Material look needs a `Material` ancestor, such as a `Scaffold`. The
widget does not supply one.

## Behaviour

| Action | Result |
| --- | --- |
| Tap the field | Opens the keyboard |
| Tap the magnify icon | Clears the text, ends dictation, closes the keyboard |
| Tap it on an empty, inactive field | Opens the keyboard |
| Tap the microphone | Opens the keyboard and appends dictation to the text |
| Tap it while dictating | Ends dictation, keeps the text |
| Type while dictating | Ends dictation, keeps the text |
| Press the search key | Ends dictation, calls `onSubmitted` |

`onChanged` is called for typed, dictated and cleared text.

If permission is denied, the microphone is disabled until the widget is
created again, and `onSpeechError` receives an error with `isUnavailable` set.

The width follows the parent, less 8 points a side. In a full-width layout
that is the device's width; beside a navigation rail it does not overflow.

## Localization

Pass `labels: SearchLabels(hint: …, searchIcon: …, …)`.
