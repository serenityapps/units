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

## Google Play Console, step by step

Checked against Google's Play Console help pages on 2026-12-31. Answer in this order; most forms live under
**Policy → App content** (older menus: Monitor and improve → Policy and programs → App content). Where the live
screen's wording differs from what's written here, go by the meaning and fix this file. **Verify** marks the few
labels Google's help doesn't show.

### 1. Create app (Home → Create app)

| Field | Answer |
| --- | --- |
| App name | `Unit Converter` (the store title; you can change it later, max 30 characters on the listing) |
| Package name | `org.serenityapps.units` (permanent; must match the build exactly) |
| Default language | English (United States) – en-US |
| App or game | App |
| Free or paid | **Free** (permanent: a free app can never become paid; the supporter purchase is an in-app product) |
| Contact email | your support address (shown publicly on the listing) |
| Declarations | tick all: Developer Program Policies, US export laws, Play App Signing Terms of Service |

### 2. Privacy policy

`https://github.com/serenityapps/units/blob/main/PRIVACY.md`. The same policy is linked inside the app (Settings → Help and about).

### 3. App access ("Sign-in details" on newer consoles)

Nothing is restricted: no account, no login, no membership, no location lock. Pick the option that says all
functionality is available without special access (some consoles show it as a **No** to "is any content restricted").
**Verify** the label.

### 4. Ads

**No, my app does not contain ads.** The supporter card isn't an ad, and the app promotes no other apps.

### 5. Content rating (IARC questionnaire)

1. Email for IARC: your support address.
2. Category: the one for apps that aren't games, social networks or news/reference (**verify** the exact label; it is
   the general "all other app types / utility" category).
3. Answers:

| Question group | Answer |
| --- | --- |
| Violence, sexuality, language, crude humor | No to every question |
| Alcohol, tobacco, drugs; criminal instruction; hate symbols | No |
| Gambling, simulated gambling, casinos | No |
| Users can interact or exchange content (chat, comments, sharing photos, user-generated content) | No |
| Shares the user's location with others | No |
| **Digital purchases** (users can buy digital goods in the app) | **Yes**: the optional one-time supporter purchase |
| Unrestricted internet access (browser, open web content) | No |

Expected result: the lowest ratings (ESRB Everyone, PEGI 3, USK All ages, ClassInd All ages), with an
"In-app purchases" note. Submit, then check the summary.

### 6. Target audience and content

1. **Target age:** tick **13–15**, **16–17** and **18 and over**. Leave **5 and under**, **6–8** and **9–12**
   unticked. Any group under 13 brings in Google's Families policy (only Families-certified SDKs, extra review),
   and Google's billing library would then need that review too.
2. **App details / appeal to children:** if asked whether the store listing could unintentionally appeal to
   children, answer **No**: the listing has no cartoon characters, toys or child-directed wording. (Answering Yes
   shows a "Not designed for children" label.)
3. **Ads:** not shown (no ads).
4. **Store presence:** Teacher Approved doesn't apply (not for under-13s).

Don't tick "Restrict minor access": it only appears when 18 and over is the sole group.

### 7. News and magazine apps

**No**, not a news app.

### 8. COVID-19 contact tracing and status apps

If the section is still listed: **my app is not a publicly available COVID-19 contact tracing or status app**.

### 9. Data safety

Google requires the form even for apps that collect nothing, and counts data sent by libraries inside the app.
Units's own code sends nothing, but Google Play's billing library (kept for the supporter purchase on
2026-12-27, "Keep billing, reword text") sends usage and connection diagnostics to Google. Google gives no guidance
on whether that counts (its SDK Index entry says "Data safety section guidance: Not provided"), so declare it, which
also matches the listing's line that the billing library sends diagnostics to Google:

| Screen | Question | Answer |
| --- | --- | --- |
| Data collection and security | Does your app collect or share any of the required user data types? | **Yes** |
| | Is all of the user data collected by your app encrypted in transit? | **Yes** |
| | Which methods of account creation does your app support? | **My app does not allow users to create an account** |
| | Do you provide a way for users to request that their data be deleted? | **No** (nothing of theirs is stored off the phone; uninstalling removes everything) |
| Data types | Select the types | only **App info and performance → Diagnostics** |
| Diagnostics | Collected, shared, or both? | **Collected** (not shared) |
| | Processed ephemerally? | **No** |
| | Required or optional? | **Data collection is required** (users can't turn it off) |
| | Why is it collected? | **App functionality** |

Leave every other type unticked: purchase details stay with Google Play (the payment-service exemption) and the
app keeps favorites, settings and the purchase flag on the phone only. If Google ever confirms the billing
library's logging needn't be declared, change the first answer to **No**.

### 10. Government apps

**No.**

### 11. Financial features

**My app doesn't provide any financial features.** (A one-time tip is not a financial feature.)

### 12. Health apps

**My app doesn't provide any health features.**

### 13. Advertising ID

**No**, the app doesn't use an advertising ID. CI's permission check fails the build if `AD_ID` ever enters the
manifest, so this stays true.

### 14. Foreground service, exact alarm and other permission declarations

None: the app uses no foreground service, exact alarm, Health Connect or high-risk permission.

### 15. Store settings (Grow users → Store presence → Store settings)

| Field | Answer |
| --- | --- |
| App or game / category | App / **Tools** |
| Tags | up to five from Google's list that describe a unit converter (for example calculator or converter tags) |
| Email | your support address (required, public) |
| Website | `https://github.com/serenityapps/units` (optional, public) |
| Phone | leave empty (optional, public) |

### 16. Main store listing

| Item | Where it is |
| --- | --- |
| App name, short and full description | `fastlane/metadata/android/<locale>/` (en-US, pt-BR, es-419), written by `serenity_tool store` from `store/listing.yaml`; add pt-BR and es-419 under "Manage translations" |
| App icon, 512 × 512 PNG | `store/icon-512.png` |
| Feature graphic, 1024 × 500 (required) | `store/feature-graphic.png` |
| Phone screenshots (2–8; 4+ at 1080 × 1920 for promotion) | `store/screenshots/<locale>/` |

### 17. In-app product and payments

After the first bundle is uploaded: **Monetize → Products → In-app products → Create product**, ID
`org.serenityapps.units.supporter` (permanent), name "Supporter", your price. Selling needs a **payments profile**
(Play Console → Setup → Payments profile). On a personal developer account, selling makes Google show your full
address on the listing; an organization account shows the company's.

### 18. Testing and release

- **Internal testing:** Testing → Internal testing → Testers: create an email list with your own address, save, and
  open the opt-in link on your phone. The first bundle is uploaded by hand (the GitHub run keeps it as
  `play-first-upload`); after that, a merged version bump uploads by itself and production waits for your approval
  in the GitHub run.
- **Personal account created after 13 Nov 2023:** production needs a closed test with at least **12 testers opted in
  for 14 days in a row** first, then **Apply for production** on the Dashboard. Organization accounts skip this.
- **Before production:** every App content section above complete, the listing with the feature graphic and
  screenshots, and the in-app product active.

## App Store (when iOS ships)

| Item | Answer |
| --- | --- |
| App Privacy | **Data Not Collected** |
| `PrivacyInfo.xcprivacy` | written by `serenity_tool sync`: `NSPrivacyTracking` false, no tracking domains, no collected data types, required-reason APIs `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`, the app's own preferences) and `NSPrivacyAccessedAPICategoryFileTimestamp` (`C617.1`, kit core). shared_preferences and in_app_purchase_storekit ship their own manifests |
| Age rating | 4+ |
| In-app purchase | one non-consumable, `org.serenityapps.units.supporter`, unlocks nothing |
| Export compliance | uses no encryption beyond the OS's (`ITSAppUsesNonExemptEncryption` false) |
