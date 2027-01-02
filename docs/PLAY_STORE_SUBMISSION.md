# Putting the app on Google Play

Checked against Google's help pages on 2 January 2027. Texts to copy are in
[store_listing.md](../assets/store_listing.md), pictures in [store](store).

## Order of work

1. Open a personal developer account, 25 USD once. Google checks the owner's
   identity, and doesn't accept prepaid cards.
2. Create the app: name from the listing, Arabic as default, App, Free.
   A free app can't be made paid later.
3. Make the upload key: [ANDROID_SIGNING.md](ANDROID_SIGNING.md).
4. On GitHub: Actions, Play Store bundle, Run workflow. Download
   `between-prayers-play-store`; the file to upload is `app-release.aab`.
5. Testing, Closed testing, Create track. Upload the file. Google offers Play
   App Signing: accept it.
6. Add Google's signing key to Firebase, or sign-in fails for everyone who
   installs from Play. See the last section of ANDROID_SIGNING.md.
7. Fill in the forms below and send for review.
8. A new personal account needs at least 12 testers who stay opted in for 14
   days in a row. Invite about 20. Then apply for production access.

## Answers for App content

They describe version 1.0.0. Change them with the app.

| Form | Answer |
|---|---|
| Ads | No |
| App access | All functionality available without special access. The account is optional |
| Target age | 13-15, 16-17, 18 and over. Not aimed at children |
| News, government, financial features | No |
| Health apps | Activity and fitness: the day can hold workouts, and workouts are a habit |
| Content rating | Utility or other. No to violence, sexual content, language, drugs, gambling. People can't message each other. Location isn't shared with other people |
| Advertising ID | Not used |

### Exact alarms

The app declares `USE_EXACT_ALARM`. Core function to choose: alarm clock.
Explanation to paste:

> The app sounds the adhan at the exact start of each of the five daily prayers, chosen and switched on by the user. This is an alarm: a prayer call that comes minutes late is wrong. The user can switch it off for each prayer.

If Google refuses, replace it in `AndroidManifest.xml` by
`SCHEDULE_EXACT_ALARM` without `maxSdkVersion`. People then have to allow it
in the phone's settings.

### Data safety

Does the app collect or share user data: **yes, it collects**. Encrypted in
transit: **yes**. Account: made with Google sign-in. Deletion: in the app and at
the web address in the listing. Nothing is shared: Firebase works for us.

Everything in the first group is sent only if the person signs in, as part of
their own backup, so mark it **optional**.

| Data type | Why it leaves the phone | Purpose |
|---|---|---|
| Name, email address, user ID | Google sign-in | Account management, app functionality |
| Political or religious beliefs | Prayer records and Ramadan settings in the backup | App functionality |
| Other personal info | Gender, work and work hours in the backup | App functionality |
| Approximate location | The place used for prayer times, in the backup | App functionality |
| Health info | Days excused for illness or the monthly cycle, in the backup | App functionality |
| Fitness info | Workout habit and days, in the backup | App functionality |
| Other user-generated content | Habits, notes and bookmarks in the backup | App functionality |

| Data type | Why it leaves the phone | Purpose | Optional |
|---|---|---|---|
| Crash logs | Firebase Crashlytics | Analytics (diagnosing problems) | No |
| Diagnostics | Device model and system version with a crash | Analytics | No |
| Device or other IDs | Firebase installation and message address | App functionality, developer communications | No |

Don't tick: precise location, contacts, photos, files, messages, calendar,
purchases, browsing, app interactions. The app doesn't send them.

## Before every upload

- CI is green, launch checks on both Android versions included.
- `version` in `pubspec.yaml` and `AppConstants.appVersion` match. The build
  number rises by itself.
- The mushaf stays free: its colours may not be sold, put behind a subscription
  or shown beside ads. See [QURAN.md](QURAN.md).
