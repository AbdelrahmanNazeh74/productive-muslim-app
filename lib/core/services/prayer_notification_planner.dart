import '../../features/onboarding/domain/entities/user_profile.dart';
import '../../features/prayer/domain/entities/prayer_times.dart';
import '../../features/settings/domain/entities/app_settings.dart';

enum PlannedNotificationKind { buffer, adhan }

/// One notification to schedule.
class PlannedNotification {
  final PlannedNotificationKind kind;
  final PrayerName prayer;
  final DateTime time;

  /// See [PrayerNotificationPlanner.slotOf].
  final int daySlot;

  const PlannedNotification({
    required this.kind,
    required this.prayer,
    required this.time,
    required this.daySlot,
  });
}

enum ReminderKind { quran, habits }

/// A daily nudge that is not a prayer.
class PlannedReminder {
  final ReminderKind kind;
  final DateTime time;
  final int daySlot;

  const PlannedReminder({
    required this.kind,
    required this.time,
    required this.daySlot,
  });
}

/// Decides which prayer notifications to schedule. Pure Dart, no plugins.
class PrayerNotificationPlanner {
  const PrayerNotificationPlanner._();

  /// iOS keeps at most 64 pending notifications per app. Five days of five
  /// prayers with two notifications each is 50, and two reminders a day make
  /// it 60.
  static const int daysOnApple = 5;

  /// Android keeps 500. The adhan must not stop for someone who doesn't open
  /// the app for weeks.
  static const int daysOnAndroid = 30;

  /// Nudges stop after this many days without opening the app.
  static const int reminderDays = 5;

  /// A number from 0 to 29 that a day keeps, whenever the plan is made, so
  /// that its notifications keep their ids.
  static int slotOf(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay %
      daysOnAndroid;

  static const int habitReminderHour = 21;
  static const Duration quranAfterFajr = Duration(minutes: 30);

  /// The longest adhan is three and a quarter minutes, and Android stops a
  /// notification's sound when another one arrives.
  static const Duration adhanLength = Duration(minutes: 5);

  static DateTime _afterAdhan(DateTime time, DailyPrayerTimes day) {
    for (final prayer in day.ordered) {
      final end = prayer.time.add(adhanLength);
      if (!time.isBefore(prayer.time) && time.isBefore(end)) return end;
    }
    return time;
  }

  static List<PlannedReminder> planReminders({
    required List<DailyPrayerTimes> days,
    required UserProfile profile,
    required AppSettings settings,
    required DateTime now,
  }) {
    final planned = <PlannedReminder>[];
    void add(ReminderKind kind, DateTime time, int daySlot) {
      if (!time.isAfter(now) || _isQuiet(time, settings)) return;
      planned.add(PlannedReminder(kind: kind, time: time, daySlot: daySlot));
    }

    for (var i = 0; i < days.length && i < reminderDays; i++) {
      final slot = slotOf(days[i].date);
      if (settings.quranReminder && profile.dailyQuranPagesGoal > 0) {
        add(ReminderKind.quran, days[i].fajr.time.add(quranAfterFajr), slot);
      }
      if (settings.habitReminders) {
        final day = days[i].date;
        add(
            ReminderKind.habits,
            _afterAdhan(
                DateTime(day.year, day.month, day.day, habitReminderHour),
                days[i]),
            slot);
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
        int daySlot) {
      if (!time.isAfter(now) || _isQuiet(time, settings)) return;
      planned.add(PlannedNotification(
        kind: kind,
        prayer: prayer.name,
        time: time,
        daySlot: daySlot,
      ));
    }

    for (var i = 0; i < days.length; i++) {
      final slot = slotOf(days[i].date);
      for (final prayer in days[i].ordered) {
        if (!settings.prayerNotificationEnabled(prayer.name.name)) continue;
        if (profile.prayerBufferMinutes > 0) {
          add(PlannedNotificationKind.buffer, prayer,
              prayer.bufferStart(profile.prayerBufferMinutes), slot);
        }
        add(PlannedNotificationKind.adhan, prayer, prayer.time, slot);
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
