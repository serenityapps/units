# Store answers

What units answers in the store consoles (units.md §7, PLATFORM §7.6, B15). Google Play only for now; the App
Store column is kept for when iOS ships. Re-check every answer when a dependency or permission changes.

## Permissions (release APK)

| Permission | From | Why | Degraded mode |
| --- | --- | --- | --- |
| `com.android.vending.BILLING` | Play Billing Library (`serenity_billing` → `in_app_purchase_android` → `com.android.billingclient:billing:9.1.0`) | the optional one-time supporter purchase | none needed: without the Play Store the purchase row says the store isn't available; the converter is unaffected |
| `android.permission.INTERNET` | Play Billing Library's Google transport (`com.google.android.datatransport:transport-backend-cct`) | Google's library sends its billing diagnostics to Google | none needed: the app's own code never opens a connection (`network: false`, Dart network scan); offline, only the store sheet is unavailable |
| `android.permission.ACCESS_NETWORK_STATE` | the same transport library | it checks connectivity before sending | as above |

`serenity_tool sync` derives all three into the managed manifest block because the app's lock has `serenity_billing`
(kit ADR 0008), so `serenity.yaml` keeps `permissions: {android: [], ios: []}`. `build-android` lets the Google
transport, Firebase encoder and Play services modules through only under `com.android.billingclient:billing`
(`policy.yaml forbidden_native.allowed_via`); the maintainer kept Play billing on 2026-12-27.

## Google Play: Data safety

| Question | Answer |
| --- | --- |
| Does your app collect or share any of the required user data types? | **Yes, declared on the safe side (maintainer's form, 2026-12-31):** App info and performance → **Diagnostics**: collected, not shared, not processed ephemerally, required, purpose App functionality. units' own code collects and sends nothing; the diagnostics are what Google Play's billing library sends to Google (kept on 2026-12-27, "Keep billing, reword text"). Google's guidance doesn't say whether that library's own telemetry counts as collection; if Google confirms it doesn't, switch to No |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Google's library sends over HTTPS) |
| Do you provide a way for users to request that their data is deleted? | **No** (the app holds no account or data off the phone; Google's diagnostics fall under Google's policies) |
| Data shared with third parties | None by the app |

Notes: favorites, recents, the last conversion and settings stay in the app's preferences on the phone (included in
Android Auto Backup, which the user controls). The supporter purchase is handled by Google Play under its own
privacy policy; the app only learns that it succeeded. No analytics, ads, crash reporting or account. The Play
listing's org block says the same ("We collect no data … whose billing library sends diagnostics to Google",
`serenity_tool store`).

## Google Play: other declarations

| Item | Answer |
| --- | --- |
| Ads | **No**, the app contains no ads |
| App access | All functionality is available without special access (no login) |
| Content rating (IARC questionnaire) | Category "Utility, productivity, communication or other"; every content question **No** (no violence, sexuality, language, controlled substances, gambling, user interaction, sharing of location or personal info; the purchase is a digital tip, not gambling) → expected **Everyone / PEGI 3 / USK 0 / ClassInd L** |
| Target audience and content | General audience. Units doesn't opt into the "Designed for Families" programme (units.md Q3). **Verify:** selecting age groups under 13 makes Play's Families policy apply even without the programme; the Play Billing transport libraries above would then need review too |
| News app | No |
| COVID-19 tracing / status | No |
| Government app | No |
| Financial features | None |
| Health | None |
| Privacy policy URL | `https://github.com/serenityapps/units/blob/main/PRIVACY.md` |
| Category | Tools |
| Contact email | maintainer's support address (set at store setup) |

## App Store (when iOS ships)

| Item | Answer |
| --- | --- |
| App Privacy | **Data Not Collected** |
| `PrivacyInfo.xcprivacy` | written by `serenity_tool sync`: `NSPrivacyTracking` false, no tracking domains, no collected data types, required-reason APIs `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`, the app's own preferences) and `NSPrivacyAccessedAPICategoryFileTimestamp` (`C617.1`, kit core). shared_preferences and in_app_purchase_storekit ship their own manifests |
| Age rating | 4+ |
| In-app purchase | one non-consumable, `org.serenityapps.units.supporter`, unlocks nothing |
| Export compliance | uses no encryption beyond the OS's (`ITSAppUsesNonExemptEncryption` false) |
