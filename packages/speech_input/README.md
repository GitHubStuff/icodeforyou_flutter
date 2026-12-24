# speech_input

Speech-to-text behind an abstract contract. Widgets depend on
`SpeechInputAbstract`; only `SpeechInput` knows about the `speech_to_text`
plugin.

## Usage

Register one instance at the app's composition root:

```dart
getIt.registerLazySingleton<SpeechInputAbstract>(SpeechInput.new);
```

Start a session:

```dart
await speechInput.start(
  onListening: (isListening) {},
  onWords: (words) {},
  onError: (error) {},
);
```

- `stop()` closes the microphone and lets the last words arrive.
- `cancel()` closes it and discards the session.
- `onWords` receives the whole session's text each time, not just new words.
- The platform can close the microphone on its own, so rely on `onListening`.

## App setup

A package cannot declare these for you; every app that dictates needs them.

### iOS: `ios/Runner/Info.plist`

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Dictate your search.</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>Turn your speech into search text.</string>
```

Without them iOS terminates the app when the microphone is first requested.

### Android: `android/app/src/main/AndroidManifest.xml`

Directly inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
<queries>
  <intent>
    <action android:name="android.speech.RecognitionService"/>
  </intent>
</queries>
```

If the manifest already has a `<queries>` element, add the `<intent>` to it.
