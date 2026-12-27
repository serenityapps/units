# Performance

Budgets (ENGINEERING §15, DELIGHT D06, D09; units.md §8.8) and the log of what was measured. Rows marked
"protocol" are run by the maintainer on a real phone from the `test-build` APK (docs/device-protocol.md); CI runs on
an emulator, which is only a trend.

## Budgets

| What | Budget | How it is checked |
| --- | --- | --- |
| Cold start to first usable frame | ≤ 1.0 s on a mid-range Android phone, median of 5; fail above 2 s (D06) | protocol UNT-P1 (`adb shell am start -W org.serenityapps.units/.MainActivity`, TotalTime) |
| Frames in the core flow (type, swap, search, copy) | ≥ 99 % within 16 ms (D09) | protocol (Android Studio profiler or `adb shell dumpsys gfxinfo org.serenityapps.units`) |
| Release APK, arm64-v8a | `size_budget_kb.apk_arm64` in `serenity.yaml` | `build-android.yml` size step on every PR |
| Search | one folded index per locale (~100 entries), built once; no work per keystroke beyond filtering | unit tests (`UnitSearch`) |

## What keeps it fast

- No loading state: the catalog is const and the preferences load before the first frame (`SharedPreferencesWithCache`).
- Conversion, parsing and formatting are plain arithmetic in the view model; nothing runs off the UI isolate because nothing is heavy.
- The result announces once it settles (500 ms), not per keystroke.
- Lists that can grow (unit picker, search results, all units) are lazy `ListView`s.

## Log

| Date | Build | Device | Cold start (median of 5) | Frames | Arm64 APK | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-12-26 | PR CI, kit bump (#24) | — | not measured yet (protocol) | not measured yet (protocol) | 15,623 KB | first build with Play Billing |
| 2026-12-26 | PR CI, units 1.0 features (#27) | — | not measured yet (protocol) | not measured yet (protocol) | 15,972 KB | budget set to 17,570 KB (+10 %) |
