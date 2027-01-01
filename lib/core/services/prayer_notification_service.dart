import 'dart:ui' show Locale;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

import '../../features/prayer/domain/entities/prayer_times.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/l10n/labels.dart';
import 'adhan_choice.dart';
import 'adhan_voice.dart';
import 'notification_channels.dart';
import 'prayer_notification_planner.dart';

/// Schedules prayer adhan notifications using flutter_local_notifications.
///
/// Each prayer gets an alert to get ready and one when its time comes in.
/// Android channels are created by the plugin on first use.
class PrayerNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // ID ranges — 0-based dayIndex keeps ranges non-overlapping for 30 days.
  // Buffer : 100 + prayer(0–4) + dayIndex(0–29)*10  →  [100, 394]
  // Adhan  : 500 + prayer(0–4) + dayIndex(0–29)*10  →  [500, 894]
  static const _bufferBaseId = 100;
  static const _prayerBaseId = 500;

  // Reminders: 900 + kind(0–1) + dayIndex*10
  static const _reminderBaseId = 900;

  /// Must be called once at app startup (before any scheduling).
  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('ic_notification');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        macOS: iosSettings,
        linux: LinuxInitializationSettings(defaultActionName: 'Open'),
      ),
    );

    _initialized = true;
  }

  /// Replaces everything that is scheduled, in the app's own language.
  static Future<void> schedule(
    List<PlannedNotification> planned, {
    required int bufferMinutes,
    List<PlannedReminder> reminders = const [],
    String language = 'en',
    AdhanChoice adhan = const AdhanChoice(AdhanVoice.khalafOne),
  }) async {
    await initialize();
    await cancelAllPrayerNotifications();
    if (planned.isEmpty && reminders.isEmpty) return;

    final l = lookupAppLocalizations(Locale(language));
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Android 13+ asks the user; older versions return at once.
    await android?.requestNotificationsPermission();
    await _removeUnusedVoices(android, adhan);
    // Android 14+ withholds exact alarms unless the user grants them, and
    // scheduling one without the grant throws.
    final exact = await android?.canScheduleExactNotifications() ?? true;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (final n in planned) {
      final slot = n.prayer.index + n.dayIndex * 10;
      final prayer = prayerNameIn(l, n.prayer);
      switch (n.kind) {
        case PlannedNotificationKind.buffer:
          await _scheduleNotification(
            id: _bufferBaseId + slot,
            title: l.notifPrepareTitle(prayer),
            body: l.notifPrepareBody(prayer, l.minutesOf(bufferMinutes)),
            scheduledTime: n.time,
            channelId: NotificationChannels.prayerBuffer,
            channelName: l.notifChannelPrepare,
            scheduleMode: mode,
          );
        case PlannedNotificationKind.adhan:
          final sound = adhan.soundFor(n.prayer);
          await _scheduleNotification(
            id: _prayerBaseId + slot,
            title: prayer,
            body: l.notifPrayBody(prayer),
            scheduledTime: n.time,
            channelId: NotificationChannels.forAdhan(sound),
            channelName: n.prayer == PrayerName.fajr && sound != null
                ? l.notifChannelFajr
                : l.notifChannelPrayer,
            importance: Importance.max,
            sound: sound,
            iosThread: 'prayer_adhan',
            scheduleMode: mode,
          );
      }
    }

    for (final r in reminders) {
      final quran = r.kind == ReminderKind.quran;
      await _scheduleNotification(
        id: _reminderBaseId + r.kind.index + r.dayIndex * 10,
        title: quran ? l.notifQuranTitle : l.notifHabitTitle,
        body: quran ? l.notifQuranBody : l.notifHabitBody,
        scheduledTime: r.time,
        channelId: quran
            ? NotificationChannels.quranReminder
            : NotificationChannels.habitReminder,
        channelName: l.notifChannelReminders,
        importance: Importance.defaultImportance,
        iosThread: quran ? 'quran' : 'habit',
        // A nudge can come a few minutes late; it need not wake the phone.
        scheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// A channel keeps the sound it was created with, so each voice has its own.
  /// Only the chosen one stays in the phone's settings.
  static Future<void> _removeUnusedVoices(
      AndroidFlutterLocalNotificationsPlugin? android,
      AdhanChoice chosen) async {
    final existing = await android?.getNotificationChannels() ?? const [];
    for (final id in NotificationChannels.unusedAdhan(
        existing.map((c) => c.id), chosen)) {
      await android?.deleteNotificationChannel(id);
    }
  }

  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    required String channelName,
    required AndroidScheduleMode scheduleMode,
    Importance importance = Importance.high,
    String? sound,
    String iosThread = 'general',
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: importance,
      priority: Priority.high,
      playSound: true,
      sound: sound == null
          ? null
          : sound.startsWith('content:')
              ? UriAndroidNotificationSound(sound)
              : RawResourceAndroidNotificationSound(sound),
      enableLights: true,
      enableVibration: importance == Importance.max,
      styleInformation: const BigTextStyleInformation(''),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      threadIdentifier: iosThread,
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: scheduleMode,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// The channel for messages that Firebase shows while the app is closed.
  static Future<void> createUpdatesChannel(String id, String name) async {
    await initialize();
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(AndroidNotificationChannel(id, name));
  }

  static Future<void> showNow({
    required int id,
    required String? title,
    required String? body,
    required AndroidNotificationDetails android,
  }) async {
    await initialize();
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
          android: android, iOS: const DarwinNotificationDetails()),
    );
  }

  /// Cancels what earlier versions and this one scheduled.
  static Future<void> cancelAllPrayerNotifications() async {
    for (final pending in await _plugin.pendingNotificationRequests()) {
      await _plugin.cancel(pending.id);
    }
  }
}
