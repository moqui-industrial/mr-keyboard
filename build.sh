#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ! -d android/.git ]]; then
    git clone --no-checkout https://github.com/futo-org/android-keyboard.git android
    git -C android checkout --detach e9f169b2b9cb613572224c62608de280b47c55d2
    git -C android apply ../android.patch
fi
git -C android apply --reverse --check ../android.patch
git -C android submodule update --init --recursive
model=android/java/assets/small_en_acft_q8_0.bin
if [[ ! -f $model ]]; then
    curl -fL https://dl.voiceinput.futo.org/VoiceInput/small_en_acft_q8_0.bin -o "$model.part"
    mv "$model.part" "$model"
fi
digest=$(sed -n 's/.*model-sha256="\([^"]*\)".*/\1/p' MoquiConf.xml)
printf '%s  %s\n' "$digest" "$model" | sha256sum --check
cd android
export VERSION_NAME=1.0.2 VERSION_CODE=3
./gradlew --max-workers 4 :voiceinput-shared:testDebugUnitTest assembleStableRelease

apk=build/outputs/apk/stable/release/android-stable-release.apk
tools="${ANDROID_HOME:?Set ANDROID_HOME}/build-tools/35.0.0"
"$tools/apksigner" verify --print-certs "$apk"
"$tools/zipalign" -c -P 16 4 "$apk"
manifest=$("$tools/aapt" dump xmltree "$apk" AndroidManifest.xml)
if grep -q 'android:testOnly' <<< "$manifest"; then
    echo "Refusing to package a test-only APK" >&2
    exit 1
fi
cp --remove-destination "$apk" ../Mr-Keyboard-arm64.apk
