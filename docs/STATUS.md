# Status

Last update: 2026-12-26

## Done
- Phase 1: PRODUCT.md, phase plans, conversion engine (8 categories, 60 units) with tests.
- Phase 2 (part): Android and iOS projects, serenity_ui, category and unit list screens, translations en/pt/es, CI with Android and iOS builds.

## Done (cont.)
- Converter screen: value, from/to pickers, swap, copy, locale-aware parsing and formatting.

- Kit dependencies at one SHA, `serenity.yaml`, lock aligned with the kit lock (PLT-5).
- Layout per units.md §8.1: engine in `domain/`, const catalog in `data/catalog` behind `UnitCatalogRepository` (`Result`, no throws), sealed `UnitConverter` (`Affine`), `AppDependencies` through `AppScope`, very_good_analysis (UNT-2).
- `ConverterViewModel` (Clock-debounced save, flush on pause) and `ConverterStateRepository` on `PrefKey` `units.v1.state`; the converter is home and opens on the last conversion (F2); fakes in `testing/fakes`; CHANGELOG started (UNT-3).
- F3 input: `LocaleNumberParser` from serenity_text in the view model, "Read as" hints, `UnitInputSplitter` (suffix → unit, settled after 500 ms, announced). The kit NumberField still filters keystrokes to digits and one separator; free text needs PLT-12 (UNT-4).
- Catalog 1.0 without fuel economy: pressure, energy, power and the §8.4 additions (91 units, 11 categories), factors cited; names and aliases en/pt/es; `UnitLabels` feeds names and aliases to the input splitter (UNT-6).
- Fuel economy with a `Reciprocal` converter and `ZeroInReciprocal`; ADRs 0001 and 0002; catalog at 95 units, 12 categories (UNT-7).
- `SignificantFormatter` + `DigitPrecision`, `UnitsSettingsRepository` with `PrecisionCodec` (`units.v1.precision`), a Settings screen with the Precision choice (F11) until core's shell arrives (UNT-8).
- Kit bumped to caaff50 with `serenity_tool sync`: managed `app.yml` (workflows 6b278c7), PR template, `analysis_options.yaml`, Gradle SDK block, manifest and Info.plist blocks, `PrivacyInfo.xcprivacy` (UNT-1 done).
- Strict l10n: `@` description on every key, `app_en_US.arb` (meter, liter, metric ton), `test/l10n/arb_files_test.dart` fails CI on a missing or emptied translation, a lost placeholder or an undescribed key; locale smoke tests for en, en-US, pt, es (UNT-5).
- F2 test on serenity_test `launchApp`/`relaunch` (real preferences file, app composed through `composeDependencies` as `main` does).
- New converter layout (UNT-9): category header + `SerenitySheet`, Swap icon button with announcement, `BigReadout` (announce `always`, settle 500 ms) inside `CopyableValue` (tap → number, ⋮/long press → both forms, toast for menu copies and failures), haptic `success` through core `Haptics`; max width 600 dp; goldens ×4 + tablet + sheet.
- Search (UNT-10): `UnitSearch` (domain, folded index per locale via `foldForSearch`, ranked exact > prefix > symbol prefix > contains > category), home search field with grouped results and back-clears-search (`PopScope`), `UnitPickerViewModel` + picker with category scope and "Search all categories"; cross-category picks bring the category's default partner.
- Favorites and recents (UNT-11): `ConversionPair`, `units.v1.favorites`/`units.v1.recents` (pair-list codec, `expectPrefKeyContract`), `units.v1.rememberRecents`; recents recorded when a typed value settles with a result; chips row (`Wrap` ≤ 2 lines by measured label widths, column of 3 at ≥1.5× text, "More (n)" sheet); Undo toasts; recents rows on the interim Settings screen.
- All units and mixed results (UNT-12): `MixedUnitFormatter` (domain, carry at 1 decimal, shown from 1 ft/lb), `MixedResult`/`AllUnitsRow` in the view model, `all_units_sheet.dart` (no own VM; copy + Use; "Enter a number first" state).
- Regional defaults (UNT-13): `RegionSource` (platform locale; `FakeRegionSource` in tests), `RegionalDefaults` maps serenity_text `RegionDefaults` systems (metric / US / UK) to a pair per category; partner of a unit = default to (or default from when it is the default to); number locale = device locale when its language matches the app's.
- Screen goldens (UNT-16, part): converter normal/invalid/mixed/chips, search, picker, all units, settings ×4 variants, tablet, sheets; pseudo-locales en-XA (light, 2×) and ar-XB RTL (converter, picker) through `testing/pseudo` (generated `PseudoAppLocalizations`, `dart run tool/gen_pseudo_l10n.dart`). Support card and core Settings goldens wait for UNT-14/15.
- Kit bumped to b35daa8 with `serenity_tool sync` (workflows 95c2446: build-android size/permission/exported/native checks, emulator integration run); free-text `SerenityNumberField`, so F3 text is typed through the field in widget tests; `integration_test/app_test.dart` (launch + screenshot per locale) from demo PR #17; stray golden `failures/` images removed.
- Settings via core (UNT-14): `UnitsSettingsScreen` wraps core `SettingsScreen` with units' Conversion section (Precision choice row + sheet, Remember recents toggle, Clear recents) — 7 rows with core's four; `SerenityShell` + `AppearanceSettings` at the root, `SettingsButton` on the converter; `ShellServices` built per locale (`aboutUnits`, `unitsTips`); `AppDependencies` gains appearance, `SafeLauncher`, `SupportActions` (`SupporterController` over `InAppPurchaseSupporterStore`, built in `main`) and licences. F17 inline tip under the result on `units.v1.copyTipClosed`; listed first in Help and tips.
- Supporter wiring (UNT-15): `ConverterIdle` (Clock-timed idle hook: on top via `ModalRoute.isCurrentOf`, no `EditableText` focused, no keyboard inset, result unchanged 2 s; before turning true it checkpoints `UsageTracker` and, once the policy is eligible, asks the store for the price, since core's slot only asks when built) feeds core `SupportPromptSlot` below the result (keyed, behind `GapWhenShown` so the empty slot moves nothing); `AppDependencies` gains `SupportPromptPolicy` and `UsageTracker` (started/stopped by `UnitsApp`, swapped when dependencies change). F15 AC tests with `launchApp`/`relaunch`, a fake clock and `FakeSupporterStore`.
- Goldens and integration (UNT-16 rest, UNT-17): support card on the converter ×4, Support and rate ×2, Help and about ×2, Help and tips ×2, Settings in en-XA and ar-XB with core's strings pseudo too (`testing/pseudo/pseudo_core_localizations.g.dart`, generated by `tool/gen_pseudo_l10n.dart` from the pinned kit's `CoreLocalizations`); `integration_test/app_test.dart` runs one test per F-AC plus five store screenshots, words read from the app's localizations so every locale runs the same checks; `SERENITY_LOCALE` en-XA/ar-XB use `delegatesForTag` (pseudo app + core strings, RTL for ar-XB). Store screenshots en/pt/es committed under `store/screenshots/`.
- Store (UNT-19): `store/listing.yaml` (Play only; en "Unit Converter", pt/es "Conversor de Unidades"; short and full texts in en/pt/es) and the fastlane metadata `serenity_tool store` writes with the org block; `docs/store-answers.md` (permissions, Data safety, declarations, App Store answers; the Billing transport libraries are an open item), `docs/perf.md`, `docs/a11y.md`. `PrivacyInfo.xcprivacy` is sync's (UserDefaults CA92.1, FileTimestamp C617.1, no tracking, no collected data), unchanged.

## Next
- UNT-20 in roadmap `specs/units.md` §10.
- Unit search and favorites.
- Phase 1 leftovers: competitor teardown, screen list, store keywords.
