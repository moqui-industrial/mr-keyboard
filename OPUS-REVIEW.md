# Opus review: Mr. Keyboard and Mr. Voice

Blind review of PLAN.md, the HEMP artifacts, the component files and android.patch against upstream `e9f169b`.
I did not run a build or a test. The `android/` working tree matches `android.patch` (I compared it with `git diff`).

## Verdict

**Not ready for phone review.** The plan has a good structure and the FUTO UI stays intact.
But four defects work against the two main goals, complete capture and a better model.

## Blockers

| # | Finding | Evidence | Fix |
| --- | --- | --- | --- |
| 1 | The added model is not ACFT. FUTO's native code cuts the encoder context to the audio length. Plain Whisper small.en gets worse with a cut context: words drop out and text repeats. | `native/jni/org_futo_voiceinput_WhisperGGML.cpp:101` (`audio_ctx = samples/320+32`). Upstream already lists `small_en_acft_q8_0.bin` with a checksum (`Models.kt`). | Bundle `small_en_acft_q8_0.bin` and use the upstream checksum as `model-sha256`. Do not use `ggml-small.en-q5_1` from Hugging Face. |
| 2 | Closing the voice window now deletes all dictated text. `close()` calls `inputTransaction.cancel()`, and `close()` also runs on Back, a field change, a hidden keyboard and a close during the final decode. Upstream committed the draft in this case. | `VoiceInputAction.kt:232-237`, patched `ActionInputTransactionIME.cancel()`. | Restore the draft text only after an explicit Cancel. In `close()`, commit the latest draft, which is the upstream behavior. Write down the rule for a close during the final decode. |
| 3 | After Stop, the final decode streams partial results that replace the full draft. On a two-minute recording, the draft goes back to a few words, then grows again. Users see this as lost text. | `runnerCallback.partialResult` → `listener.partialResult` → `updatePartial` during `runModel()`. | Do not send partial results during the final decode. Keep the last preview until `finished`. |
| 4 | The last words can be lost under load. The skip-ahead drain is now `while (isRecording)`, and `recorder.stop()` runs on Main while capture still reads. The new preview decodes use more CPU, so capture falls behind more often. | Patched `recordingJob` and `onFinishRecording`. | On Stop, read the AudioRecord buffer until it is empty, then call `stop()` and join. Add a short audio tail of about 300 ms for a "say the word, tap Stop" sequence. |

## Major issues

- All inference uses one global thread (`inferenceContext`). `previewJob.cancel()` does not stop native code, so a running Tiny preview delays the final decode. Call `cancel()` on the preview model at Stop. If you use `cancelAll()`, call it before the final run starts.
- The plan has no target for Stop latency. Small with beam search 5 over two minutes can take tens of seconds on a Tensor G4. Set a target. Think about decoding completed pause-bounded chunks with Small during recording, so that Stop decodes only the tail.
- The typing goal is an assumption. The user asked for "fewer typing errors". The plan reads this as "too many changes to intended words" and raises the threshold from 4 to 8, which also repairs fewer typos. Confirm this with the writer before you tune. The test gate in PLAN §6 is good.
- The Moqui service has no function. `build.sh` checks the digest with `sed` and `sha256sum` and never calls `check#VoiceModel`. The spec only tests string equality. HEMP `process/Dictate.xml` says the build uses the service, which is false. Make the HEMP text match the build, or remove the service and its spec (KISS).
- `PreviewWindow` cuts at fixed 20 s points, which can split a word. This is acceptable for drafts only. Write down that the final decode does not use these cuts.

## Minor issues

- `ModelManager.obtainModel` still has a check-then-put race. `ConcurrentHashMap` alone does not prevent a second load. Use `computeIfAbsent`.
- `cancel()` with no draft does not call `send()` on the composing wrapper. Upstream did.
- No script refreshes `android.patch` from `android/`. Add `git -C android diff > android.patch` to `build.sh` or the README.
- "Verify the ARM64 APK signature" (PLAN §5.1) has no command. Add `apksigner verify --print-certs`.
- The component repository has no commits yet.

## What is good

- The plan keeps the FUTO layouts, suggestion strip and voice UI. It changes only a few lines.
- The settings are on their own `mr-keyboard` conf element (AGENTS.md rule). Gradle reads the same values.
- A separate application ID lets the APK install next to FUTO. The provider authorities use `${applicationId}`.
- The review protocol in PLAN §6 is measurable: same device, alternate build order, WER, edge cases and a rollback.
- The HEMP story, outline, process, test and review use the same three activities. The review is still open (`accepted="false"`).
