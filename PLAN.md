# Mr. Keyboard and Mr. Voice on Pixel 9a

## 1. Requirements

The writer wants the FUTO engines with a Gboard-style Android interface. The writer reports frequent typing errors. Count unwanted changes and missed corrections separately.
Dictation must show progress during speech and retain words across pauses and at Stop.
The target phone is a Pixel 9a. Start with English. Confirm the language during review.
Keep both input methods offline. Keep FUTO installed for comparison and rollback.

The HEMP story in [Compose](hemp/story/Compose.xml) defines three activities.
The following measures are proposed review criteria. The writer decides acceptance.

| Activity | User outcome | Proposed pass condition on the phone |
| --- | --- | --- |
| type | Keep intended words and correct typos | Fewer unwanted changes than FUTO, with no decrease in corrected typos on the same set |
| speak | Read a draft while talking | First draft within four seconds in 9 of 10 trials. No capture ends during a five-second pause. |
| finish | Keep all phrases exactly once | Lower word error rate and no more deletions than FUTO. No missing first or last word, repeated passage or canceled text. |

## 2. Existing system

Use the Android keyboard fork and its shared FUTO voice engine. Keep the language layouts, gestures, dictionaries and model imports.
Use one APK with a separate application ID. Mr. Voice opens from the keyboard microphone.
A standalone system voice provider is outside this first build.
Preserve payment features, notices and license terms. Distribute the modified build free of charge for noncommercial use.

## 3. User interface

Use [the keyboard outline](hemp/outline/Keyboard.xml). Use Material colors and separate the letter, modifier and action keys by shape.
Show toolbar shortcuts when the suggestion strip is empty. Keep manual selection when candidates appear.
Group preferences by task. Keep search, the typing test and voice options easy to reach.
Show microphone level while listening. Separate Stop and Cancel.
Show provisional text in the active editor while recording. Keep the mic controls available.
Stop ends capture and replaces the draft with the final transcript.
Cancel removes the draft. Test selections, changing fields and editors without composing support.
Back or hiding the keyboard retains the latest draft. Explicit Cancel discards it.
Keep the existing optional silence setting. Default to manual stop.

## 4. Technical design

Use an MR Moqui add-on for configuration, model verification, regression specs and HEMP artifacts.
Gradle reads packaged defaults from MoquiConf.xml. The build checks the model digest before packaging.
The service keyboard.InputServices.check#VoiceModel compares a supplied digest against the same setting.
Keep the Android input service native. No network or server call belongs in the typing or audio path.

Use the existing ML4 typing model and dictionary as the baseline. Test a correction ratio of 8 against the original 4. Treat it as a hypothesis.
Protect valid words when the two sources disagree. Compare suggestions separately from automatic replacements.
If the typing gate fails, replay the failures with alternative ratios and compatible local models. Keep a held-out set for retesting.

Record mono audio at 16 kHz. Copy bounded snapshots for Tiny English greedy previews.
Schedule by captured samples. Allow one preview at a time. Keep the original audio for final decoding.
Cancel native preview inference. Drain queued audio before closing the microphone.
Append 300 ms of silence. Keep the draft visible while running FUTO Small English ACFT Q8_0 with beam search over all samples.
Only previews use 20-second windows. The final pass uses the entire recording.
Keep user-selected voice models. Check model memory, long recordings, audio interruptions and hot devices during phone review.

## 5. Implementation and verification

1. Pin the upstream revision and submodules. Keep modifications in android.patch. Verify the model hash and ARM64 APK signature.
2. Run the Input regression spec and PreviewWindowTest. Check draft replacement, snapshot isolation and delayed inference.
3. Decode a known recording with both models. Repeat across two five-second pauses and beyond 30 seconds.
4. Install beside FUTO. Run the phone comparisons below before switching the daily keyboard.
5. Record failures by activity in [the review](hemp/review/Compose.xml). Retest each fix on the same examples.

## 6. Review

Use the same Pixel 9a, English layout, dictionary, editor, microphone position and audio level for both builds.
Record versions and settings. Disable learning or start with matching histories. Alternate build order.
Use synthetic examples or samples the writer approves. Keep audio, typed text and recordings on the phone.

- Type 50 valid words in context, including names, and 50 deliberate errors. Repeat identical key sequences.
  Count unintended replacements, correctly repaired errors and suggestions accepted by hand separately.
- Replay ten reference passages in quiet and background noise. Include short phrases, 45 seconds, and two minutes.
  Add marked first and last words, five-second pauses and a phrase crossing a preview boundary.
  Measure first draft, longest gap between drafts, Stop latency and dropped or duplicated phrases.
  Target a final result within 3 seconds for ten seconds of speech and 12 seconds for two minutes of speech.
  If Stop exceeds these targets, test decoding at speech pauses and verify joins before adopting it.
  Ignore case and punctuation. Divide substitutions, insertions and deletions by reference words for word error rate.
- Test Cancel during a preview and final decoding. Switch editors. Deny microphone access. Disconnect a headset.
  Check for stale text, audio loss, a stuck mic and crashes. Reject any cross-field insertion or unreported loss.
- Repeat a long passage after ten minutes of use. Record memory, heat and latency. Compare the same passage cold.
- Ask the writer to review the layouts and corrections. Keep acceptance open until the phone passes and the writer agrees.
  To roll back, select FUTO in Android keyboard settings. Remove the fork only after saving any wanted local settings.


## Independent review and changes

[Opus reviewed the first implementation](OPUS-REVIEW.md). Its verdict applies to that version.
The revised build uses the pinned ACFT model, distinguishes Cancel from Close, suppresses partial final output and drains buffered audio.
The build verifies its APK with `apksigner verify --print-certs` and checks alignment with `zipalign`.
No phone results or user acceptance have been recorded.
