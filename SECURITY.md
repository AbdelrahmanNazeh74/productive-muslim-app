# Security

Found a problem? Please tell me privately, through the contact on my GitHub
profile, and not in a public issue.

## What the app protects

Prayers, habits, notes, a rough location and, for some people, the days on
which prayer is excused. A guest's data never leaves the phone.

| Risk | What stops it |
| --- | --- |
| Someone reads another person's backups | `firestore.rules`: only the owner, signed in with Google. Tested in `tool/rules_test` on every push. |
| A phone is lost while signed in | **Sign out of all devices**. The account keeps the time, and the rules refuse every sign-in from before it. |
| A second person signs in on a shared phone | The data there is saved to their account only if they say so. |
| A version with a security hole stays in use | The oldest version that may run is set in Firebase Remote Config, see below. |
| The exact home address leaks | Only an approximate location is asked for, and it is kept to about a kilometre. |
| Data is copied off the phone | Android backup and device transfer are off, and Firestore keeps no copy on the phone. |
| Traffic is read on the way | HTTPS only; plain HTTP is refused by Android. |
| The build is tampered with | Locked dependencies, actions named by commit, read-only CI token. |

The Firebase values in `lib/firebase_options.dart` are public ids that every
copy of the app contains. They are not secrets; the rules do the protecting.

## Closing an unsafe version

In the Firebase console, Remote Config, set `min_version_android` or
`min_version_ios` to the first safe version, such as `1.0.1`, and publish.
Older versions show only the way to the update, from the next time they are
opened with a connection. Removing the parameter opens them again. Without the
parameter every version runs.

Publish the new version first, and raise both `version:` in `pubspec.yaml` and
`AppConstants.appVersion`.

## Publishing the rules

`firestore.rules` does nothing until it is published in the Firebase console
(Firestore, Rules) or with `firebase deploy --only firestore:rules`.

## Known limits

- The database on the phone is not encrypted by the app. It relies on the
  phone's own storage encryption and app sandbox, so a rooted phone can read it.
- Signing out of all devices closes the cloud data. What is already on a lost
  phone stays on it: erase that phone with Google's Find Hub.
- Firebase App Check is not on. It accepts only copies installed from the
  store, so it can come with the store release.
- There is no certificate pinning. Google changes its certificates without
  notice, and a pinned app would stop working.
- iOS: the database is still part of an iCloud backup of the phone. To be
  excluded before an iOS release.
