# Store answers

What units answers in the store consoles (units.md §7, PLATFORM §7.6, B15). Google Play only for now; the App
Store column is kept for when iOS ships. Re-check every answer when a dependency or permission changes.

## Permissions (release APK)

None. `serenity.yaml` declares `permissions: {android: [], ios: []}` and `build-android` checks the release APK
against it. units builds on core's `NoStoreSupporterStore` (kit ADR 0008): no Play Billing Library, so no
`com.android.vending.BILLING`, no `INTERNET`, no `ACCESS_NETWORK_STATE` and no Google transport libraries. The optional
supporter purchase comes back in its own PR on `serenity_billing` (UNT-15), which re-does this section and Data
safety.

## Google Play: Data safety

| Question | Answer |
| --- | --- |
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Not applicable (nothing is collected or sent) |
| Do you provide a way for users to request that their data is deleted? | Not applicable (nothing leaves the phone; uninstalling removes everything) |
| Data shared with third parties | None |

Notes: favorites, recents, the last conversion and settings stay in the app's preferences on the phone (included in
Android Auto Backup, which the user controls). This build sells nothing and contains no store library. No analytics,
ads, crash reporting or account.

## Google Play: other declarations

| Item | Answer |
| --- | --- |
| Ads | **No**, the app contains no ads |
| App access | All functionality is available without special access (no login) |
| Content rating (IARC questionnaire) | Category "Utility, productivity, communication or other"; every content question **No** (no violence, sexuality, language, controlled substances, gambling, user interaction, sharing of location or personal info) → expected **Everyone / PEGI 3 / USK 0 / ClassInd L** |
| Target audience and content | General audience. Units doesn't opt into the "Designed for Families" programme (units.md Q3). **Verify:** selecting age groups under 13 makes Play's Families policy apply even without the programme |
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
| `PrivacyInfo.xcprivacy` | written by `serenity_tool sync`: `NSPrivacyTracking` false, no tracking domains, no collected data types, required-reason APIs `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`, the app's own preferences) and `NSPrivacyAccessedAPICategoryFileTimestamp` (`C617.1`, kit core). shared_preferences ships its own manifest |
| Age rating | 4+ |
| In-app purchase | none in this build (UNT-15's billing PR adds `org.serenityapps.units.supporter`, a non-consumable that unlocks nothing) |
| Export compliance | uses no encryption beyond the OS's (`ITSAppUsesNonExemptEncryption` false) |
