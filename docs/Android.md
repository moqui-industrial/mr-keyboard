# Mr. Keyboard and Mr. Voice on Android

Mr. Keyboard is a privacy-first alternative to Gboard. Type, swipe or dictate a note without sending your voice to a transcription service.
Mr. Voice shows the words as you speak. Pause to think and continue the same recording.
One ARM64 APK provides the keyboard and English dictation. Both work offline without an MR Moqui account.

## Install and select the keyboard

1. Download the APK from [Mr. Keyboard releases](https://github.com/moqui/mr-keyboard/releases/latest).
2. Install and open Mr. Keyboard.
3. Enable Mr. Keyboard in Android settings. Return to the app.
4. Select Mr. Keyboard in the keyboard picker.
5. Open a blank note. Type a word and tap a suggestion to insert it.

For automatic updates, add `https://github.com/moqui/mr-keyboard` to Obtainium.
Select an APK release when installing manually. Model data alone cannot install the keyboard.

## Dictate an English note

1. Select English. Tap the microphone and allow microphone access.
2. Say “twelve colon forty five”. Check the draft above the recording controls.
3. Tap **Stop Recording** to finish. Check the result in the note.

**Cancel** discards the draft. **Back** keeps it. Use a normal text field for this test.
Dictation is disabled in fields that Android apps identify as password or PIN fields.

## Check offline input

1. Open a blank note in airplane mode.
2. Swipe across the letters of a word. Check the suggestions.
3. Choose English and dictate a sentence. Pause halfway through, then finish it.
4. Tap **Stop Recording**. Check the full sentence.

The keyboard processes input on your phone. The app you type into receives the text and controls how it stores or syncs it.

## Adjust suggestions and voice input

- Tap the four-square button for tools. Open settings to change languages or text correction.
- Press Backspace immediately after an unwanted correction. Personalization remembers up to 500 rejected pairs per language.
- If words appear only after you stop, check for an imported Whisper model. Remove the English override to restore live dictation.

See [field behavior](../README.md#field-types) and [build and test instructions](../README.md#build-and-test).
