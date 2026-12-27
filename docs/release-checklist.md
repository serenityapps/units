# Release checklist (DELIGHT D01–D46)

Run for units 1.0 on 2026-12-26 against the stack of PRs #24–#29 (kit b35daa8). ✅ met (how it is checked), N/A
with a reason, **protocol** for rows only a real phone can check (docs/device-protocol.md), ❌ open with what
blocks it. Copy into the RC PR (UNT-21) and update there.

| Item | State | Evidence |
| --- | --- | --- |
| D01 Opens straight on the tool | ✅ | The converter is home; no onboarding, sign-up, permission dialog or "what's new" (F2 tests open on it) |
| D02 Core task ≤ 2 taps | ✅ | 0 taps to read the last conversion, 1 to type, 1 on a chip, 2 via search (units.md §2) |
| D03 Defaults from the device | ✅ | Language, decimal mark and grouping from the locale, measurement system from the region (F13, widget + integration tests). 12/24 h and first day of week: N/A (no times or dates) |
| D04 Tips | ✅ | One inline tip under the result, × closes it for good (`units.v1.copyTipClosed`), listed first in Settings → Help and about → Help and tips (F17 tests) |
| D05 Native launch screen only | ✅ | Flutter's `LaunchTheme`, no splash widget or delay |
| D06 Cold start ≤ 1.0 s | **protocol** | UNT-P1; nothing loads before the first frame but the preferences (`docs/perf.md`) |
| D07 Resume ≤ 500 ms, exact state | ✅ / **protocol** | State saved 300 ms after a change and at once on pause; relaunch tests restore category, pair and value (F2). Timing: UNT-P2 |
| D08 Feedback within 100 ms, results within 400 ms | ✅ | serenity_ui `PressableFeedback` on every control; the result updates in the same frame as the keystroke (F1: ≤ 1 pump) |
| D09 ≥ 99 % frames within 16 ms | **protocol** | UNT-P5; lazy lists for picker, search and all units |
| D10 Progress for work over 2 s | N/A | Nothing takes over 2 s (no I/O beyond preferences) |
| D11 Download per ABI ≤ 15 MB | **protocol** | UNT-P9. The arm64 APK file is 15,972 KB, mostly libflutter.so stored uncompressed (11.3 MB); Play compresses it for download. Play Billing adds ~1.1 MB (see UNT-20 PR) |
| D12 One primary action, ≤ 5 destinations | ✅ | The result is the one primary element ("All units" is secondary); destinations: converter and Settings |
| D13 Icon-only controls labelled | ✅ | `SerenityIconButton`: screen-reader label + long-press tooltip (Swap, Favorite, More copy options, Settings, Close tip, Back) |
| D14 Plain language | ✅ / **protocol** | Sentence case, no jargon, en/pt/es with descriptions; pt wording read: UNT-P4 |
| D15 Settings ≤ 12 items, working defaults | ✅ | 7 rows (F14 test): Precision (Auto), Remember recents (on), Clear recents, Appearance (System), Haptics (on), Support and rate, Help and about |
| D16 Forgiving input | ✅ | Comma or dot, grouping, fractions, Unicode minus, typed or pasted units, numeric keyboard (F3 widget + integration tests through the free-text field) |
| D17 Non-blocking confirmations | ✅ | Copy shows "Copied 212"; favorite removal, clearing recents and turning recents off show toasts with Undo |
| D18 Animations 100–300 ms, Reduce Motion | ✅ / **protocol** | serenity_ui motion tokens; sheets fade with animations disabled (`MediaQuery.disableAnimations`); UNT-P7 |
| D19 Haptics: system patterns, switch | ✅ | Core `Haptics.success` on copy only; Settings → Haptics turns it off (F14 test) |
| D20 One-tap copy, confirmed | ✅ | Tap the result (F8 tests); every All units row copies |
| D21 Undo for destructive actions | ✅ | Remove favorite, Clear recents, Remember recents off: Undo toasts that stay while a screen reader is on (F6, F7 tests) |
| D22 No data loss | ✅ / **protocol** | Raw text, pair and category persisted; relaunch tests (F2); process death: UNT-P2 |
| D23 Migrations tested | N/A | No released schema yet (0.1.0 persisted nothing; all keys start at v1, units.md §8.3); the first change adds its migration test |
| D24 Export / import | N/A | Favorites and recents are a convenience list re-creatable in seconds; Auto Backup covers them (units.md Q5, ADR 0004 to record it) |
| D25 Errors next to their cause | ✅ | "Enter a number" under the field with the input kept; "0 L/100 km can't be converted" and "Too large to show" in the result; failed saves say so |
| D26 Touch targets | ✅ | CI: `expectAccessible` (Android and iOS tap-target guidelines) on every screen, 1× and 2× |
| D27 Contrast | ✅ | CI: text contrast guideline; light, dark and high-contrast dark goldens |
| D28 200 % text | ✅ | CI: 2× goldens (converter, chips, mixed, all units, picker, settings, tips, support card) and the accessibility suite at 2× |
| D29 TalkBack / VoiceOver | ✅ / **protocol** | CI: labelled targets, one result node announced when it settles (F16); TalkBack pass: UNT-P3 |
| D30 No colour-only signals, tap alternatives, no timed info | ✅ | Chips' long-press has a menu button; toasts have Close and stay with a screen reader; switches show a check |
| D31 No hard-coded strings | ✅ | CI: ARB gate (every key in en/pt/es with descriptions, placeholders kept); all strings in `l10n/` |
| D32 Locale formatting | ✅ | serenity_text `SignificantFormatter` / `LocaleNumberParser` over `intl` |
| D33 Pseudo-locale run | ✅ | CI: en-XA and ar-XB goldens (converter, picker, settings with core's strings) and the emulator run in both pseudo-locales |
| D34 1.0 languages; Android 13+ per-app language | ✅ / **protocol** | en, pt (Brazil), es (Latin America) ship. `serenity_tool sync` writes `locales_config.xml` + `android:localeConfig`, the localized app name (`strings.xml`, `InfoPlist.strings`) and `CFBundleLocalizations`; checking the per-app language picker on a device is UNT-P8 |
| D35 Works in airplane mode | ✅ / **protocol** | The app's own code never uses the network; only the store sheet needs it and Support and rate says when it's unavailable. `INTERNET` is in the APK for Google's Play Billing diagnostics only (kit ADR 0008); UNT-P6 |
| D36 Tests | ✅ | 100 % line coverage (CI gate 95 %), goldens light/dark/2×/RTL, integration test per acceptance criterion on the emulator |
| D37 No known crash | **protocol** | UNT-P10 before each release |
| D38 System back | ✅ / **protocol** | Back closes sheets and pickers; with search text it clears the search first (D38 widget test); predictive back on a phone: UNT-P7 |
| D39 System share sheet, selection, keyboards | ✅ | Numeric system keyboard, system text selection; no custom pickers. Share: N/A (copy only) |
| D40 Edge to edge, 320 dp, ≥ 840 dp, landscape | ✅ / **protocol** | Max width 600 dp centred; tablet golden at ≥ 840 dp; 320 dp and landscape: UNT-P7 |
| D41 System theme, manual override | ✅ | Follows the system; Settings → Appearance overrides (F14 test); goldens in light and dark |
| D42 Empty, loading, error states | ✅ | No match in search ("No unit matches …" + Clear search), All units with no number ("Enter a number first" + Back), invalid input; no loading state (nothing loads) |
| D43 Icons | ✅ | Adaptive icon with `<monochrome>` (themed) and legacy mipmaps; iOS 1024 px default, dark and tinted appearances; Play 512 px icon. Built from `assets/icon/*.svg` by `tool/gen_icons.py` (`docs/icon.md`); localized launcher name Units / Unidades / Unidades from sync (UNT-18) |
| D44 About | ✅ | Core Help and about: version, Apache 2.0, source code link, open-source licences, "This app collects no data", privacy, diagnostics (F14 test, golden) |
| D45 No interruption in the first session; one message in the app's life | ✅ | The supporter card never shows on install day or before the 3rd session, and only once (F15 tests) |
| D46 Usable with notifications denied | N/A | Units sends no notifications |
