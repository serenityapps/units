# Device protocol

The checks a test in CI can't make: run by the maintainer on a real phone from the `test-build` APK (units.md
"Maintainer protocol", critic CR-02). They are not done-whens of any plan item; run them whenever you choose,
ideally before a store release. Log results in `docs/perf.md` (timings) or an issue (anything else).

Reference device: the mid-range Android phone in roadmap `DECISIONS.md`. Install the arm64-v8a APK from the
repository's `test-build` release, or `adb install -r units-<version>-arm64-v8a.apk`.

| Row | What | How | Minutes | DELIGHT |
| --- | --- | --- | --- | --- |
| UNT-P1 | Cold start ≤ 1.0 s | Force-stop the app, open it from the launcher 5 times, note the median. Or 5 × `adb shell am force-stop org.serenityapps.units && adb shell am start -W org.serenityapps.units/.MainActivity` and take TotalTime. Log it in `docs/perf.md` | 5 | D06 |
| UNT-P2 | No data loss on process death | Developer options → Don't keep activities on; type a value, pick other units, switch apps, come back: same category, units and value. Also rotate, and turn the phone off and on | 3 | D22, D07 |
| UNT-P3 | TalkBack pass on the converter (optional) | TalkBack on; swipe through the converter: every control says what it does, the result is read once when it settles (not per digit), Swap announces the new pair, the tip's × and the chips' menus are reachable | 5 | D29 |
| UNT-P4 | Portuguese wording (optional) | Phone or per-app language Portuguese; read the converter, Settings, Help and tips and the store text; note anything odd in an issue | 10 | D14 |
| UNT-P5 | Frames in the core flow | Developer options → Profile HWUI rendering → On screen as bars; type, swap, search "psi", open All units, scroll: bars stay under the green line. Or `adb shell dumpsys gfxinfo org.serenityapps.units` after the same flow: janky frames < 1 % | 5 | D09 |
| UNT-P6 | Airplane mode | Airplane mode on: every feature works; Settings → Support and rate says the store isn't available | 2 | D35 |
| UNT-P7 | Look and feel | System dark theme on and off; Settings → Appearance overrides it; Remove animations on (Accessibility) shows fades only; Haptics off stops the copy vibration; landscape and a 320 dp wide window (split screen) keep everything reachable; the predictive back gesture previews the screen behind | 5 | D18, D19, D38, D40, D41 |
| UNT-P8 | Per-app language (Android 13+) | Settings → System → Languages → App languages → Units: listed with English, Portuguese and Spanish. **Expected to fail until sync writes `android:localeConfig`** (see the release checklist, D34) | 2 | D34 |
| UNT-P9 | Download size | Play Console → App bundle explorer → download size per ABI ≤ 15 MB (the APK file is larger: native libraries are stored uncompressed in it and compressed for download) | 2 | D11 |
| UNT-P10 | Crash reports | Play Console → Android vitals: no crash or ANR cluster in the core flow (system reports; there is no SDK in the app) | 3 | D37 |
