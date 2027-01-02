import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/services/prayer_notification_planner.dart';
import 'package:productive_muslim/features/onboarding/domain/entities/user_profile.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';
import 'package:productive_muslim/features/settings/domain/entities/app_settings.dart';

UserProfile _profile({int buffer = 10}) => UserProfile(
      name: 'Aisha',
      gender: 'female',
      occupationId: 'dev',
      occupationLabel: 'Developer',
      occupationType: 'remote',
      workStartHour: 9,
      workStartMinute: 0,
      workEndHour: 17,
      workEndMinute: 0,
      workDays: const [0, 1, 2],
      latitude: 30.0444,
      longitude: 31.2357,
      city: 'Cairo',
      timezone: 'Africa/Cairo',
      calculationMethod: 'Egyptian',
      madhab: 'shafi',
      prayerBufferMinutes: buffer,
      fitnessActivityIds: const [],
      gymDays: const [],
      gymDurationMinutes: 0,
      preferredGymTime: 'after_asr',
      targetSleepHours: 7,
      wakeUpOffsetFromFajrMinutes: -20,
      dailyQuranPagesGoal: 2,
      isRamadanMode: false,
      cycleAwareStreaks: false,
      createdAt: DateTime(2026),
      isOnboardingComplete: true,
    );

DailyPrayerTimes _day(int day, {(int, int) isha = (21, 55)}) {
  PrayerTime at(PrayerName name, int hour, int minute) => PrayerTime(
        name: name,
        time: DateTime(2026, 7, day, hour, minute),
        date: DateTime(2026, 7, day),
      );
  return DailyPrayerTimes(
    date: DateTime(2026, 7, day),
    fajr: at(PrayerName.fajr, 4, 20),
    sunrise: at(PrayerName.fajr, 6, 0),
    dhuhr: at(PrayerName.dhuhr, 13, 0),
    asr: at(PrayerName.asr, 16, 35),
    maghrib: at(PrayerName.maghrib, 20, 0),
    isha: at(PrayerName.isha, isha.$1, isha.$2),
  );
}

List<PlannedNotification> _plan({
  int days = 1,
  int buffer = 10,
  AppSettings settings = AppSettings.defaults,
  DateTime? now,
}) =>
    PrayerNotificationPlanner.plan(
      days: [for (var d = 1; d <= days; d++) _day(d)],
      profile: _profile(buffer: buffer),
      settings: settings,
      now: now ?? DateTime(2026, 7, 1),
    );

void main() {
  test('each prayer gets a reminder and an alert', () {
    final plan = _plan();
    expect(plan, hasLength(10));
    expect(plan.first.kind, PlannedNotificationKind.buffer);
    expect(plan.first.time, DateTime(2026, 7, 1, 4, 10));
    expect(plan[1].time, DateTime(2026, 7, 1, 4, 20));
  });

  test('no reminders when the lead time is zero', () {
    final plan = _plan(buffer: 0);
    expect(plan, hasLength(5));
    expect(plan.every((n) => n.kind == PlannedNotificationKind.adhan), isTrue);
  });

  test('skips what has already passed', () {
    // 16:30 is between the Asr reminder and Asr itself.
    final plan = _plan(now: DateTime(2026, 7, 1, 16, 30));
    expect(plan.first.prayer, PrayerName.asr);
    expect(plan.first.kind, PlannedNotificationKind.adhan);
    expect(plan, hasLength(5));
  });

  test('respects the switch for each prayer', () {
    final plan = _plan(settings: const AppSettings(asrNotification: false));
    expect(plan.any((n) => n.prayer == PrayerName.asr), isFalse);
    expect(plan, hasLength(8));
  });

  test('quiet hours across midnight silence Fajr and late Isha', () {
    final plan = _plan(
      settings: const AppSettings(
        quietHoursEnabled: true,
        quietHoursStartHour: 21,
        quietHoursStartMinute: 50,
      ),
    );
    expect(plan.any((n) => n.prayer == PrayerName.fajr), isFalse);
    // The reminder at 21:45 is before the window, the alert at 21:55 is in it.
    final isha = plan.where((n) => n.prayer == PrayerName.isha);
    expect(isha.single.kind, PlannedNotificationKind.buffer);
  });

  test('quiet hours within one day', () {
    final plan = _plan(
      settings: const AppSettings(
        quietHoursEnabled: true,
        quietHoursStartHour: 12,
        quietHoursEndHour: 15,
      ),
    );
    expect(plan.any((n) => n.prayer == PrayerName.dhuhr), isFalse);
    expect(plan, hasLength(8));
  });

  test('stays under the iOS limit of 64 pending notifications', () {
    expect(_plan(days: PrayerNotificationPlanner.daysOnApple).length,
        lessThanOrEqualTo(64));
  });

  test('thirty days on Android stay under its limit of 500', () {
    const days = PrayerNotificationPlanner.daysOnAndroid;
    final plan = _plan(days: days);
    expect(plan, hasLength(days * 10));
    expect(plan.length, lessThan(500));
    // No two notifications may share an id.
    expect({for (final n in plan) (n.daySlot, n.prayer, n.kind)},
        hasLength(plan.length));
  });

  test('a day keeps its slot when the plan is made again the next day', () {
    final first = _plan(days: 10);
    final later = _plan(days: 10, now: DateTime(2026, 7, 2));
    int slot(List<PlannedNotification> plan) =>
        plan.firstWhere((n) => n.time == DateTime(2026, 7, 5, 4, 20)).daySlot;
    expect(slot(later), slot(first));
  });

  group('reminders', () {
    List<PlannedReminder> remind({
      int days = 1,
      AppSettings settings = AppSettings.defaults,
      DateTime? now,
    }) =>
        PrayerNotificationPlanner.planReminders(
          days: [for (var d = 1; d <= days; d++) _day(d)],
          profile: _profile(),
          settings: settings,
          now: now ?? DateTime(2026, 7, 1),
        );

    test('Quran half an hour after Fajr, habits at nine in the evening', () {
      final plan = remind();
      expect(plan.map((r) => (r.kind, r.time)), [
        (ReminderKind.quran, DateTime(2026, 7, 1, 4, 50)),
        (ReminderKind.habits, DateTime(2026, 7, 1, 21)),
      ]);
    });

    test('the evening reminder waits for an adhan to end', () {
      DateTime habitsWith((int, int) isha) =>
          PrayerNotificationPlanner.planReminders(
            days: [_day(1, isha: isha)],
            profile: _profile(),
            settings: AppSettings.defaults,
            now: DateTime(2026, 7, 1),
          ).last.time;
      expect(habitsWith((20, 58)), DateTime(2026, 7, 1, 21, 3));
      expect(habitsWith((21, 0)), DateTime(2026, 7, 1, 21, 5));
      expect(habitsWith((20, 55)), DateTime(2026, 7, 1, 21));
      // Before an adhan it is over in a moment.
      expect(habitsWith((21, 1)), DateTime(2026, 7, 1, 21));
    });

    test('each switch turns off its own reminder', () {
      expect(
        remind(settings: AppSettings.defaults.copyWith(quranReminder: false))
            .single
            .kind,
        ReminderKind.habits,
      );
      expect(
        remind(settings: AppSettings.defaults.copyWith(habitReminders: false))
            .single
            .kind,
        ReminderKind.quran,
      );
    });

    test('nothing in the past', () {
      expect(remind(now: DateTime(2026, 7, 1, 22)), isEmpty);
    });

    test('with the prayers they stay under the 64 that iOS keeps', () {
      const days = PrayerNotificationPlanner.daysOnApple;
      expect(_plan(days: days).length + remind(days: days).length,
          lessThanOrEqualTo(60));
    });

    test('they stop after five days without opening the app', () {
      expect(remind(days: 30), hasLength(10));
    });
  });
}
