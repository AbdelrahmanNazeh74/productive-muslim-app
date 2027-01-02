import 'dart:io' show Platform;
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  // ID ranges. A day's slot is 0–29, see PrayerNotificationPlanner.slotOf.
  // Buffer : 100 + prayer(0–4) + slot*10  →  [100, 394]
  // Adhan  : 500 + prayer(0–4) + slot*10  →  [500, 894]
  static const _bufferBaseId = 100;
  static const _prayerBaseId = 500;

  // Reminders: 900 + kind(0–1) + slot*10
  static const _reminderBaseId = 900;

  static const _alarms = MethodChannel('productive_muslim/alarms');

  static int _latest = 0;
  static Future<void> _queue = Future.value();

  /// Must be called once at app startup (before any scheduling).
  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('ic_notification');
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

  /// Makes what is scheduled equal to the plan, in the app's own language.
  ///
  /// Runs one at a time, and a newer plan ends the one before it: two that
  /// overlap could leave some days with the old times.
  static Future<void> schedule(
    List<PlannedNotification> planned, {
    required int bufferMinutes,
    List<PlannedReminder> reminders = const [],
    String language = 'en',
    AdhanChoice adhan = const AdhanChoice(AdhanVoice.khalafOne),
  }) {
    final run = ++_latest;
    return _queue = _queue.catchError((_) {}).then((_) => run != _latest
        ? null
        : _schedule(run, planned, bufferMinutes, reminders, language, adhan));
  }

  static Future<void> _schedule(
    int run,
    List<PlannedNotification> planned,
    int bufferMinutes,
    List<PlannedReminder> reminders,
    String language,
    AdhanChoice adhan,
  ) async {
    await initialize();
    final l = lookupAppLocalizations(Locale(language));
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (planned.isNotEmpty || reminders.isNotEmpty) {
      await askOnce(() async => android?.requestNotificationsPermission());
    }
    await _removeUnusedVoices(android, adhan);
    // Android 14+ withholds exact alarms unless the user grants them, and
    // scheduling one without the grant throws.
    final exact = await android?.canScheduleExactNotifications() ?? true;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final wanted = <_Scheduled>[
      for (final n in planned) _prayer(n, l, adhan, bufferMinutes, mode),
      for (final r in reminders) _reminder(r, l, mode),
    ]..sort((a, b) => a.time.compareTo(b.time));

    // Most of a month stays as it is from one day to the next, and writing it
    // again keeps the phone busy for seconds. But when Android has dropped the
    // app's alarms, as a forced stop does, the plugin still lists them.
    final kept = <int, String>{};
    final intact = await _alarmsIntact();
    final ids = {for (final n in wanted) n.id};
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (!ids.contains(p.id)) {
        await _plugin.cancel(p.id);
      } else if (intact) {
        kept[p.id] = '${p.payload}\n${p.title}\n${p.body}';
      }
    }

    final soon = DateTime.now().add(const Duration(days: 2));
    for (final n in wanted) {
      if (run != _latest) return;
      if (kept[n.id] == '${n.key}\n${n.title}\n${n.body}') continue;
      await _scheduleNotification(n);
      // The far days can wait for the screen to draw.
      if (n.time.isAfter(soon)) {
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
    }
    await _markAlarms();
  }

  static const _kAsked = 'notifications_asked';

  /// Android's question closes the app for a moment, and coming back plans the
  /// notifications again. Asked every time, someone who refused would be asked
  /// without end. After the first time the notifications page shows the way.
  @visibleForTesting
  static Future<void> askOnce(Future<void> Function() ask) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kAsked) ?? false) return;
    await prefs.setBool(_kAsked, true);
    await ask();
  }

  /// Whether the phone lets this app show notifications.
  static Future<bool> allowed() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    return await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.areNotificationsEnabled() ??
        true;
  }

  static Future<void> openPhoneSettings() =>
      _alarms.invokeMethod<void>('openSettings');

  /// Whether the alarms from last time are still with Android.
  static Future<bool> _alarmsIntact() async {
    if (!Platform.isAndroid) return false;
    return await _alarms.invokeMethod<bool>('intact') ?? false;
  }

  static Future<void> _markAlarms() async {
    if (Platform.isAndroid) await _alarms.invokeMethod<void>('mark');
  }

  static _Scheduled _prayer(PlannedNotification n, AppLocalizations l,
      AdhanChoice adhan, int bufferMinutes, AndroidScheduleMode mode) {
    final slot = n.prayer.index + n.daySlot * 10;
    final prayer = prayerNameIn(l, n.prayer);
    switch (n.kind) {
      case PlannedNotificationKind.buffer:
        return _Scheduled(
          id: _bufferBaseId + slot,
          title: l.notifPrepareTitle(prayer),
          body: l.notifPrepareBody(prayer, l.minutesOf(bufferMinutes)),
          time: n.time,
          channelId: NotificationChannels.prayerBuffer,
          channelName: l.notifChannelPrepare,
          mode: mode,
        );
      case PlannedNotificationKind.adhan:
        final sound = adhan.soundFor(n.prayer);
        return _Scheduled(
          id: _prayerBaseId + slot,
          title: prayer,
          body: l.notifPrayBody(prayer),
          time: n.time,
          channelId: NotificationChannels.forAdhan(sound),
          channelName: n.prayer == PrayerName.fajr && sound != null
              ? l.notifChannelFajr
              : l.notifChannelPrayer,
          importance: Importance.max,
          sound: sound,
          iosThread: 'prayer_adhan',
          mode: mode,
        );
    }
  }

  static _Scheduled _reminder(
      PlannedReminder r, AppLocalizations l, AndroidScheduleMode mode) {
    final quran = r.kind == ReminderKind.quran;
    return _Scheduled(
      id: _reminderBaseId + r.kind.index + r.daySlot * 10,
      title: quran ? l.notifQuranTitle : l.notifHabitTitle,
      body: quran ? l.notifQuranBody : l.notifHabitBody,
      time: r.time,
      channelId: quran
          ? NotificationChannels.quranReminder
          : NotificationChannels.habitReminder,
      channelName: l.notifChannelReminders,
      importance: Importance.defaultImportance,
      iosThread: quran ? 'quran' : 'habit',
      // A nudge can come a few minutes late; it need not wake the phone.
      // Android hands an inexact alarm over together with the next exact one,
      // the adhan, and its sound would cut the adhan off.
      mode: mode,
    );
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

  static Future<void> _scheduleNotification(_Scheduled n) async {
    final sound = n.sound;
    final androidDetails = AndroidNotificationDetails(
      n.channelId,
      n.channelName,
      importance: n.importance,
      priority: Priority.high,
      playSound: true,
      sound: sound == null
          ? null
          : sound.startsWith('content:')
              ? UriAndroidNotificationSound(sound)
              : RawResourceAndroidNotificationSound(sound),
      enableLights: true,
      enableVibration: n.importance == Importance.max,
      styleInformation: const BigTextStyleInformation(''),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      threadIdentifier: n.iosThread,
    );

    await _plugin.zonedSchedule(
      n.id,
      n.title,
      n.body,
      tz.TZDateTime.from(n.time, tz.local),
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      androidScheduleMode: n.mode,
      payload: n.key,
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
  static Future<void> cancelAllPrayerNotifications() {
    _latest++;
    return _queue = _queue.catchError((_) {}).then((_) => _plugin.cancelAll());
  }
}

/// A notification as it is handed to the phone.
class _Scheduled {
  final int id;
  final String title;
  final String body;
  final DateTime time;
  final String channelId;
  final String channelName;
  final Importance importance;
  final String? sound;
  final String iosThread;
  final AndroidScheduleMode mode;

  const _Scheduled({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.channelId,
    required this.channelName,
    required this.mode,
    this.importance = Importance.high,
    this.sound,
    this.iosThread = 'general',
  });

  /// Saved with the notification, to tell later whether it is still right.
  String get key => '${time.millisecondsSinceEpoch}|$channelId|${mode.name}';
}
