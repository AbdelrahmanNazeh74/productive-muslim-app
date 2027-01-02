# Between Prayers

[![CI](https://github.com/AbdelrahmanNazeh74/productive-muslim-app/actions/workflows/ci.yml/badge.svg)](https://github.com/AbdelrahmanNazeh74/productive-muslim-app/actions/workflows/ci.yml)

A Flutter app that plans your day around the five daily prayers. It works out
prayer times on the device, then fits work, sleep, meals, Quran and exercise
into the time between them.

| Afternoon | Qibla | Mushaf | Night, in Arabic | Habits | Insights |
|---|---|---|---|---|---|
| <img src="docs/screenshots/today.png" width="160" alt="Today in the afternoon: the sun on its path between the prayers, and the day's schedule"> | <img src="docs/screenshots/qibla.png" width="160" alt="The qibla dial: turn right 36 degrees, with the sun at its real place"> | <img src="docs/screenshots/mushaf.png" width="160" alt="A page of the mushaf with two ayahs selected to copy"> | <img src="docs/screenshots/night.png" width="160" alt="Today at night in Arabic, dark theme"> | <img src="docs/screenshots/habits.png" width="160" alt="Prayers and habits with their last two weeks"> | <img src="docs/screenshots/insights.png" width="160" alt="The week's prayers, and the one that needs care"> |

The sky on Today follows the real prayer times where you are: it brightens after
Fajr, the sun crosses each prayer, and the moon shows the day of the Hijri month.

## What it does

- **Daily schedule.** Prayers and sleep are fixed, work is split around any
  prayer inside working hours, and everything else goes in the free gap closest
  to its own time.
- **A complete mushaf.** The 604 pages of the Madinah mushaf, line by line, with
  tajweed colours, by day and by night. Select one ayah or many, also across
  pages, to copy, explain, hear or bookmark them. Eight tafsir books, an English
  translation, eight reciters and a search that ignores marks and hamzas. The
  text is checked letter by letter against three sources; see
  [docs/QURAN.md](docs/QURAN.md).
- **Qibla.** The bearing comes from where the phone is, the compass is turned from
  magnetic to true north, and the page refuses to confirm a direction while the
  sensor is uncalibrated or a magnet is near. The sun is drawn at its real place
  on the dial as a check, and replaces the compass on phones without one. A test
  compares the bearing from every city that can see it with the sun's direction
  at the minute it stands over the Kaaba.
- **Habits and streaks.** A starter set comes from your profile. An excused day
  pauses a streak instead of breaking it.
- **Insights.** Which prayer needs care this week, each habit against its own
  target, the weekly score and a monthly calendar.
- **Prayer notifications.** A reminder before each prayer and an alert at its
  time, with a switch per prayer and quiet hours. Optional daily reminders for
  Quran and habits.
- **A real adhan.** Three callers, with a recording of its own for Fajr. Each can
  be heard before it is chosen, or a person can use an audio file from their
  phone. The recordings are openly licensed; see
  [the sources](docs/ADHAN_RECORDINGS.md).
- **Arabic and English.** Arabic by default, English one tap away on the first
  page. Every screen in both, in light and dark.
- **App news.** Push messages through Firebase Cloud Messaging, in the reader's
  language, with a switch to turn them off.
- **Ramadan mode.** The day is rebuilt around Suhoor, Iftar and Tarawih.
- **Cloud backup.** Optional Google sign-in saves the profile, habits, streak
  history and settings to Firestore, and restores them on another device.
- **Android home screen widget** with the next prayer.

## Privacy and security

- A guest needs no account, and their data stays on the device. Prayer times are
  calculated there too.
- App news needs an anonymous Firebase token. It is made only after setup, and
  turning the switch off deletes it.
- Only an approximate location is asked for, and it is kept to about a kilometre.
  Choosing a city replaces it. The qibla page uses the place where the phone is
  and doesn't save it.
- [Firestore rules](firestore.rules) let an account reach only its own backups,
  and check what is written.
- Signing out of all devices closes the account's data to every earlier sign-in,
  a lost phone included.
- A version with a security hole can be closed from Firebase Remote Config.
- An account and all its backups can be deleted in the app.
- Release builds are shrunk and obfuscated, refuse plain HTTP, and keep the
  database out of Android's system backup.
- Risks, tests and known limits: [SECURITY.md](SECURITY.md).

## How it is built

Feature-first Clean Architecture. Each folder in `lib/features` has `domain`
(entities and use cases), `data` (Isar, Firestore, services) and `presentation`
(BLoCs and widgets).

| Concern | Choice |
|---|---|
| State | `flutter_bloc` |
| Local database | `isar` |
| Navigation | `go_router` |
| Prayer times | `adhan`, calculated offline |
| Notifications | `flutter_local_notifications` |
| Push messages | `firebase_messaging` |
| Backup and sign-in | `cloud_firestore`, `firebase_auth`, `google_sign_in` |
| Tests | `flutter_test`, `bloc_test`, `mocktail` |

Some places worth reading:

- [`timeline_generator_service.dart`](lib/features/timeline/domain/usecases/timeline_generator_service.dart)
  builds the schedule.
- [`streak_calculator.dart`](lib/features/habits/domain/usecases/streak_calculator.dart)
  handles streaks with excused days and weekly targets.
- [`prayer_notification_planner.dart`](lib/core/services/prayer_notification_planner.dart)
  decides what to schedule, staying under the iOS limit of 64 pending
  notifications.
- [`sky_painter.dart`](lib/shared/sky/sky_painter.dart) draws the sky, sun, moon
  and city in code, with no image files. A
  [test](test/shared/sky/sky_look_test.dart) checks that the headline is readable
  at every minute of the day.
- [`isar_local_data_store.dart`](lib/features/backup/data/services/isar_local_data_store.dart)
  restores a backup in one transaction, so a damaged backup never leaves half
  the data behind. Its
  [test](test/features/backup/backup_round_trip_test.dart) runs on a real
  database.

## Run it

Built and tested with Flutter 3.50.4.

```bash
flutter pub get
tool/mushaf/fetch_fonts.sh   # once: the page fonts, 67 MB
flutter run
```

```bash
flutter analyze --no-fatal-infos
flutter test
```

The generated Isar files are committed, so `build_runner` is not needed. Release
signing and store steps are in [docs](docs).

## Known limits

- Recitations need internet, and stop when the mushaf is closed.
- Google sign-in, cloud backup and notifications are covered by tests but have
  not been checked on a physical phone yet.
- The iOS widget code is in the repository, but its Xcode target has to be
  added by hand.

## License

[MIT](LICENSE) for the code. The adhan recordings have their own licences, listed
in [docs/ADHAN_RECORDINGS.md](docs/ADHAN_RECORDINGS.md). The Quran text and fonts
have theirs in [docs/QURAN.md](docs/QURAN.md): the mushaf may not be sold.
