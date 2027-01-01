# Productive Muslim

[![CI](https://github.com/AbdelrahmanNazeh74/productive-muslim-app/actions/workflows/ci.yml/badge.svg)](https://github.com/AbdelrahmanNazeh74/productive-muslim-app/actions/workflows/ci.yml)

A Flutter app that plans your day around the five daily prayers. It works out
prayer times on the device, then fits work, sleep, meals, Quran and exercise
into the time between them.

| Today | Schedule | Habits | Analytics |
|---|---|---|---|
| <img src="docs/screenshots/timeline.png" width="200" alt="Today screen with the next prayer and daily progress"> | <img src="docs/screenshots/schedule.png" width="200" alt="The day's schedule from Fajr onwards"> | <img src="docs/screenshots/habits.png" width="200" alt="Habit list with streaks"> | <img src="docs/screenshots/analytics.png" width="200" alt="Weekly score and trend chart"> |

## What it does

- **Daily schedule.** Prayers and sleep are fixed, work is split around any
  prayer inside working hours, and everything else goes in the free gap closest
  to its own time.
- **Habits and streaks.** A starter set comes from your profile. An excused day
  pauses a streak instead of breaking it.
- **Analytics.** Weekly score, trend, per-prayer and per-habit completion, and a
  monthly heatmap.
- **Prayer notifications.** A reminder before each prayer and an alert at its
  time, with a switch per prayer and quiet hours.
- **Ramadan mode.** The day is rebuilt around Suhoor, Iftar and Tarawih.
- **Cloud backup.** Optional Google sign-in saves the profile, habits, streak
  history and settings to Firestore, and restores them on another device.
- **Android home screen widget** with the next prayer.

Prayer times and all data stay on the device, so the schedule and habits need no
connection or account.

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
- [`isar_local_data_store.dart`](lib/features/backup/data/services/isar_local_data_store.dart)
  restores a backup in one transaction, so a damaged backup never leaves half
  the data behind. Its
  [test](test/features/backup/backup_round_trip_test.dart) runs on a real
  database.

## Run it

Built and tested with Flutter 3.50.4.

```bash
flutter pub get
flutter run
```

```bash
flutter analyze --no-fatal-infos
flutter test
```

The generated Isar files are committed, so `build_runner` is not needed. Release
signing and store steps are in [docs](docs).

## Known limits

- Arabic can be chosen in settings and switches the layout to right-to-left, but
  the screens still show English text. The strings in `lib/l10n` are not used
  yet.
- Dark mode is incomplete: several screens keep light colours.
- Quran and habit reminder switches are saved, but those reminders are not
  scheduled yet.
- The iOS widget code is in the repository, but its Xcode target has to be
  added by hand.
- A backup is one Firestore document, which is limited to 1 MiB, so very long
  streak histories will need splitting.

## License

[MIT](LICENSE)
