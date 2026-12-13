# Mr. Keyboard and Mr. Voice

Mr. Keyboard and Mr. Voice share one Android app. They use the FUTO typing and speech engines.
The app runs offline. The MR Moqui component supplies build defaults and a service to check the model digest.
The phone does not need a server. Changing server settings does not change an installed APK.

## Install

Install the ARM64 APK from [Releases](https://github.com/moqui/mr-keyboard/releases/latest) or add this repository in Obtainium.
Open Mr. Keyboard. Enable it in Android settings, return to the app, then select it in the keyboard picker.
Use the four-square button to expand the toolbar. Tap a suggestion to insert it.
Open settings to search, change languages, adjust text correction or try the keyboard.
Choose English. Tap the microphone and grant microphone access.
Speak, pause as needed, then tap Stop Recording. Cancel discards the draft. Back keeps it.
Drafts use Tiny English. Stop runs FUTO Small English ACFT Q8_0 over the full recording.
A custom voice model overrides these defaults. Non-composing fields only show the final result.

## Build and test

Use Java 21, Android SDK 35, NDK 28.2.13676358, CMake 3.22.1 and Git LFS.
Run `./build.sh` from this directory. The script restores the pinned fork from `android.patch` on a fresh checkout.
The script writes `Mr-Keyboard-arm64.apk`. Keep the local signing key for updates.
After editing the fork, mark new files with `git -C android add -N <path>`.
Refresh the patch with `git -C android diff --binary HEAD > android.patch`. The Gradle build uses the local Android debug key unless release signing is configured.
Run `./moq test mr-keyboard --nobuild --spec Input` from the framework root.
The regression tests check the model digest and preview buffer. See `hemp/test/Compose.xml` for phone review.

## Sources

This modified fork retains the upstream payment features and notices. Keep it for personal, noncommercial use.
See [FUTO's license](FUTO-LICENSE.md), [notices](FUTO-NOTICE) and the [voice model](https://dl.voiceinput.futo.org/VoiceInput/small_en_acft_q8_0.bin).
