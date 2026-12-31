# Changelog

All notable changes to this app are recorded here, following
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [SemVer](https://semver.org/).

## [Unreleased]

### Changed
- Kit c17964c and workflows e246f9a: a `pubspec.yaml` version bump merged to main now goes to Google Play's internal track by itself, then waits for the maintainer to approve production in the run. No change in the app.
- Kit e273a4a and workflows 58a8879: `publish=play-internal` now builds the app bundle, signs it with the upload key and uploads it to Google Play's internal track (after the maintainer approves the run). No change in the app.

## [1.0.0] - 2026-12-27

### Added
- The app opens on the converter with the last category, units and value (F2).
- "Too large to show" instead of a broken number when a result overflows.
- Locale-aware input (F3): "1,000" in English is a thousand, "1.234,5" in Portuguese, fractions like "1 1/2", and a "Read as …" hint when a separator was read as grouping.
- Text after the number ("5 km") switches the unit converted from once typing pauses, announced to screen readers; text that names no unit is ignored with a hint.
- Pressure, energy and power categories (Pa to kgf/cm², J to eV, W to BTU/h), plus decimetre, carat, imperial pint and fluid ounce, metric cup and US legal cup: 95 units in 12 categories with fuel economy, each factor cited.
- Fuel economy: km/L, L/100 km, mpg (US) and mpg (imperial); 0 L/100 km says it can't be converted instead of showing infinity.
- Unit names and aliases in English, Portuguese and Spanish ("polegadas", "kph", "lbs") are recognised after a typed number.
- New converter layout (F1, F4, F8): the category is a header that opens a sheet of the 12 categories, Swap is a labelled icon button that announces the new pair, and the result is a big readout you tap to copy ("Copied 212", with a haptic) or long-press / ⋮ for "Copy 212" and "Copy 212 °F".
- Search every unit by name, symbol or alias in your language from the top of the converter (F5): "psi", "polegada", "kph", accents and case ignored; results grouped by category; back clears the search. The unit list searches its category, or all of them with "Search all categories".
- Favorites and recents (F6, F7): ☆ keeps the current pair as a chip that survives a restart; typed conversions become recent chips (newest first, up to 6); chips that don't fit two lines collapse into "More (n)". Remove a favorite from its chip menu, with Undo. Settings → "Remember recent conversions" and "Clear recents", both with Undo.
- "All units" (F9): the value in every unit of the category, each copyable, with "Use" to make it the unit converted to.
- Feet and inches, pounds and ounces (F10): "5 ft 10.9 in" or "7 lb 4.4 oz" under the result when converting to those units, carried so it never shows "12 in" or "16 oz".
- Defaults that fit where you are (F13): on first launch in the US the converter opens on ft → m, in the UK on mi → km, elsewhere on m → ft, and every category's default pair follows the same rule. Numbers use the phone's own decimal mark and grouping when it speaks the app's language.
- The result is read once it settles (not per keystroke), and a "Read result aloud" button appears while a screen reader is on (F16).
- Settings is the platform's (F14): Conversion (Precision, Remember recent conversions, Clear recents), then Appearance (system, light, dark), Haptics, Support and rate, and Help and about with version, source code, open-source licences, privacy and diagnostics. 7 rows.
- A one-time tip under the result, "Tap the result to copy it", closes for good with × (F17); it and three more tips are in Settings → Help and about → Help and tips.
- The platform's supporter card (F15) appears below the result, never over it, only at an idle moment (no field focused, keyboard closed, the converter on top, the result unchanged for 2 s), from the 3rd session on a 2nd day after 10 minutes of use, never on install day or to a supporter, and only once: ignoring it counts as "No thanks". It shows the store's price and "once"; Support and rate in Settings always works.
- App icon: two opposed arrows over a ruler, in the platform's calm blue with a warm accent; Android adaptive icon with a themed (monochrome) layer, and iOS default, dark and tinted appearances (D43).
- Integration tests on an Android emulator for every acceptance criterion (F1–F17) in en, pt, es and the pseudo-locales en-XA and ar-XB, with store screenshots per locale.

### Fixed
- "1,000" in English was read as 1.
- Settings → Precision (F11): Auto (up to 10 significant digits, trailing zeros trimmed, scientific below 1e-6 and from 1e15) or a fixed 0, 1, 2, 3, 4, 6 or 8 decimals; a change applies to the result at once.

### Changed
- Tips name the "More copy options" button and the star in words instead of the ⋮ and ☆ symbols, which some fonts lack.
- The value field takes free text (kit b35daa8): "5 km", "1,234.5", "1 1/2" and "−2" can be typed or pasted, not only digits.
- Results are formatted by serenity_text's SignificantFormatter: Auto shows up to 10 significant digits instead of at most 6 decimals.
- The category is picked from a sheet on the converter instead of a separate screen; Settings is the gear icon.
- Precision is one Settings row that opens a sheet of choices, instead of a list on its own screen. Spanish calls Settings "Configuración" (the platform's word).
- American English (en-US) shows meter, liter and metric ton; other English keeps metre, litre and tonne.
