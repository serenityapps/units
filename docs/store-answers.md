# Store answers

What units answers in the store consoles (units.md §7, PLATFORM §7.6, B15). Google Play only for now; the App
Store column is kept for when iOS ships. Re-check every answer when a dependency or permission changes.

## Permissions (release APK)

| Permission | From | Why | Degraded mode |
| --- | --- | --- | --- |
| `com.android.vending.BILLING` | Play Billing Library (`in_app_purchase_android` → `com.android.billingclient:billing:9.1.0`) | the optional one-time supporter purchase | none needed: without the Play Store the purchase row says the store isn't available; the converter is unaffected |

`serenity.yaml` declares `permissions: {android: [], ios: []}`. **Open (blocks the release):** the current release
APK also carries `android.permission.INTERNET` and `android.permission.ACCESS_NETWORK_STATE`, added by
`com.google.android.datatransport:transport-backend-cct:3.1.8`, which Play Billing 9.1.0 pulls in together with
`play-services-base`, `play-services-location` and `firebase-encoders`. `build-android` rejects both permissions and
those groups. Until the maintainer decides (see the kit bump PR, #24), the answers below assume the shipped APK has no
`INTERNET` and no Google transport library; if they stay, the Data safety answers must be re-done.

## Google Play: Data safety

| Question | Answer |
| --- | --- |
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Not applicable (nothing is collected or sent) |
| Do you provide a way for users to request that their data is deleted? | Not applicable (nothing leaves the phone; uninstalling removes everything) |
| Data shared with third parties | None |

Notes: favorites, recents, the last conversion and settings stay in the app's preferences on the phone (included in
Android Auto Backup, which the user controls). The supporter purchase is handled by Google Play under its own
privacy policy; the app only learns that it succeeded. No analytics, ads, crash reporting or account.

## Google Play: other declarations

| Item | Answer |
| --- | --- |
| Ads | **No**, the app contains no ads |
| App access | All functionality is available without special access (no login) |
| Content rating (IARC questionnaire) | Category "Utility, productivity, communication or other"; every content question **No** (no violence, sexuality, language, controlled substances, gambling, user interaction, sharing of location or personal info; the purchase is a digital tip, not gambling) → expected **Everyone / PEGI 3 / USK 0 / ClassInd L** |
| Target audience and content | General audience. Units doesn't opt into the "Designed for Families" programme (units.md Q3). **Verify:** selecting age groups under 13 makes Play's Families policy apply even without the programme; the Billing transport libraries above would then need review too |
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
