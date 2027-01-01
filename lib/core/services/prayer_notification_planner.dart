import '../../features/onboarding/domain/entities/user_profile.dart';
import '../../features/prayer/domain/entities/prayer_times.dart';
import '../../features/settings/domain/entities/app_settings.dart';

enum PlannedNotificationKind { buffer, adhan }

/// One notification to schedule.
class PlannedNotification {
  final PlannedNotificationKind kind;
  final PrayerName prayer;
  final DateTime time;

  /// Position of the day in the plan, 0 being the first day.
  final int dayIndex;

  const PlannedNotification({
    required this.kind,
    required this.prayer,
    required this.time,
    required this.dayIndex,
  });
}

enum ReminderKind { quran, habits }

/// A daily nudge that is not a prayer.
class PlannedReminder {
  final ReminderKind kind;
  final DateTime time;
  final int dayIndex;

  const PlannedReminder({
    required this.kind,
    required this.time,
    required this.dayIndex,
  });
}

/// Decides which prayer notifications to schedule. Pure Dart, no plugins.
class PrayerNotificationPlanner {
  const PrayerNotificationPlanner._();

  /// iOS keeps at most 64 pending notifications per app. Five days of five
  /// prayers with two notifications each is 50, and two reminders a day make
  /// it 60.
  static const int daysAhead = 5;

  static const int habitReminderHour = 21;
  static const Duration quranAfterFajr = Duration(minutes: 30);

  static List<PlannedReminder> planReminders({
    required List<DailyPrayerTimes> days,
    required UserProfile profile,
    required AppSettings settings,
    required DateTime now,
  }) {
    final planned = <PlannedReminder>[];
    void add(ReminderKind kind, DateTime time, int dayIndex) {
      if (!time.isAfter(now) || _isQuiet(time, settings)) return;
      planned
          .add(PlannedReminder(kind: kind, time: time, dayIndex: dayIndex));
    }

    for (var i = 0; i < days.length && i < daysAhead; i++) {
      if (settings.quranReminder && profile.dailyQuranPagesGoal > 0) {
        add(ReminderKind.quran, days[i].fajr.time.add(quranAfterFajr), i);
      }
      if (settings.habitReminders) {
        final day = days[i].date;
        add(ReminderKind.habits,
            DateTime(day.year, day.month, day.day, habitReminderHour), i);
      }
    }
    return planned;
  }

  static List<PlannedNotification> plan({
    required List<DailyPrayerTimes> days,
    required UserProfile profile,
    required AppSettings settings,
    required DateTime now,
  }) {
    final planned = <PlannedNotification>[];

    void add(PlannedNotificationKind kind, PrayerTime prayer, DateTime time,
        int dayIndex) {
      if (!time.isAfter(now) || _isQuiet(time, settings)) return;
      planned.add(PlannedNotification(
        kind: kind,
        prayer: prayer.name,
        time: time,
        dayIndex: dayIndex,
      ));
    }

    for (var i = 0; i < days.length && i < daysAhead; i++) {
      for (final prayer in days[i].ordered) {
        if (!settings.prayerNotificationEnabled(prayer.name.name)) continue;
        if (profile.prayerBufferMinutes > 0) {
          add(PlannedNotificationKind.buffer, prayer,
              prayer.bufferStart(profile.prayerBufferMinutes), i);
        }
        add(PlannedNotificationKind.adhan, prayer, prayer.time, i);
      }
    }
    return planned;
  }

  static bool _isQuiet(DateTime time, AppSettings s) {
    if (!s.quietHoursEnabled) return false;
    final local = time.toLocal();
    final minute = local.hour * 60 + local.minute;
    final start = s.quietHoursStartHour * 60 + s.quietHoursStartMinute;
    final end = s.quietHoursEndHour * 60 + s.quietHoursEndMinute;
    if (start == end) return false;
    return start < end
        ? minute >= start && minute < end
        // The window crosses midnight, e.g. 22:00 to 06:00.
        : minute >= start || minute < end;
  }
}
