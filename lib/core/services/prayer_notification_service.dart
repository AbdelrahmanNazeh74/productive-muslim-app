import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

import '../../features/prayer/domain/entities/prayer_times.dart';
import 'notification_sound_config.dart';
import 'prayer_notification_planner.dart';

/// Schedules prayer adhan notifications using flutter_local_notifications.
///
/// Each prayer gets two notifications:
///  1. Buffer alert — "Asr in 10 minutes — time to make Wudu"
///  2. Adhan alert  — "Asr prayer time — Allahu Akbar"
///
/// Android notification channels are created on [initialize].
/// Sound files must be placed at android/app/src/main/res/raw/:
///   adhan.mp3, iftar_adhan.mp3, quran_reminder.mp3
/// iOS sound files must be added to ios/Runner/ via Xcode (Copy Bundle Resources):
///   adhan.aiff, iftar_adhan.aiff, quran_reminder.aiff
class PrayerNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // ID ranges — 0-based dayIndex keeps ranges non-overlapping for 30 days.
  // Buffer : 100 + prayer(0–4) + dayIndex(0–29)*10  →  [100, 394]
  // Adhan  : 500 + prayer(0–4) + dayIndex(0–29)*10  →  [500, 894]
  static const _bufferBaseId = 100;
  static const _prayerBaseId = 500;

  /// Must be called once at app startup (before any scheduling).
  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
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
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Register all channels on Android (no-op on iOS).
    // Channel names are locale-aware: Arabic when device language is Arabic.
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final isArabic = Platform.localeName.startsWith('ar');
    final channels = isArabic ? _arabicChannels() : NotificationChannels.all;
    for (final channel in channels) {
      await androidPlugin?.createNotificationChannel(channel);
    }

    _initialized = true;
  }

  static List<AndroidNotificationChannel> _arabicChannels() => [
    AndroidNotificationChannel(
      'prayer_adhan',
      'أوقات الصلاة',
      description: 'تنبيهات الأذان في وقت الصلاة',
      importance: Importance.max,
      playSound: true,
      sound: NotificationSoundConfig.androidSound(
          NotificationSoundType.adhan),
      enableLights: true,
      enableVibration: true,
      showBadge: true,
    ),
    const AndroidNotificationChannel(
      'prayer_buffer',
      'تذكير الصلاة',
      description: 'تنبيهات قبل وقت الصلاة بدقائق',
      importance: Importance.high,
      enableLights: true,
      enableVibration: true,
      showBadge: false,
    ),
    const AndroidNotificationChannel(
      'quran_reminder',
      'تذكير القرآن',
      description: 'تذكيرات تلاوة القرآن اليومية',
      importance: Importance.defaultImportance,
      showBadge: false,
    ),
    const AndroidNotificationChannel(
      'habit_reminder',
      'تذكير العادات',
      description: 'تذكيرات متابعة العادات',
      importance: Importance.defaultImportance,
      showBadge: false,
    ),
    AndroidNotificationChannel(
      'iftar_adhan',
      'وقت الإفطار',
      description: 'أذان الإفطار عند المغرب في رمضان',
      importance: Importance.max,
      playSound: true,
      sound: NotificationSoundConfig.androidSound(
          NotificationSoundType.iftarAdhan),
      enableLights: true,
      enableVibration: true,
      showBadge: true,
    ),
    const AndroidNotificationChannel(
      'general',
      'عام',
      description: 'إشعارات التطبيق العامة',
      importance: Importance.low,
      showBadge: false,
    ),
  ];

  /// Replaces every scheduled prayer notification with [planned].
  static Future<void> schedule(
    List<PlannedNotification> planned, {
    required int bufferMinutes,
  }) async {
    await initialize();
    await cancelAllPrayerNotifications();
    if (planned.isEmpty) return;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Android 13+ asks the user; older versions return at once.
    await android?.requestNotificationsPermission();
    // Android 14+ withholds exact alarms unless the user grants them, and
    // scheduling one without the grant throws.
    final exact = await android?.canScheduleExactNotifications() ?? true;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    for (final n in planned) {
      final slot = n.prayer.index + n.dayIndex * 10;
      switch (n.kind) {
        case PlannedNotificationKind.buffer:
          await _scheduleNotification(
            id: _bufferBaseId + slot,
            title: '${n.prayer.emoji} ${n.prayer.label} soon',
            body: '${n.prayer.label} in $bufferMinutes min — '
                'time to make Wudu',
            scheduledTime: n.time,
            channelId: NotificationChannels.prayerBuffer.id,
            channelName: NotificationChannels.prayerBuffer.name,
            scheduleMode: mode,
          );
        case PlannedNotificationKind.adhan:
          await _scheduleNotification(
            id: _prayerBaseId + slot,
            title: '${n.prayer.emoji} ${n.prayer.label} — Allahu Akbar',
            body: _adhanMessage(n.prayer),
            scheduledTime: n.time,
            channelId: NotificationChannels.prayerAdhan.id,
            channelName: NotificationChannels.prayerAdhan.name,
            importance: Importance.max,
            soundType: NotificationSoundType.adhan,
            scheduleMode: mode,
          );
      }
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
    NotificationSoundType soundType = NotificationSoundType.generalReminder,
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
    final androidSound = NotificationSoundConfig.androidSound(soundType);

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: importance,
      priority: Priority.high,
      playSound: true,
      sound: androidSound,
      // App icon shown as the large icon in the expanded notification view.
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      enableLights: true,
      enableVibration: importance == Importance.max,
      styleInformation: const BigTextStyleInformation(''),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: NotificationSoundConfig.iosSound(soundType),
      threadIdentifier: NotificationSoundConfig.iosThreadId(soundType),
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

  /// Cancel all scheduled prayer notifications (covers both ID ranges × 30 days).
  static Future<void> cancelAllPrayerNotifications() async {
    for (int day = 0; day < 30; day++) {
      for (int prayer = 0; prayer < 5; prayer++) {
        await _plugin.cancel(_bufferBaseId + prayer + (day * 10));
        await _plugin.cancel(_prayerBaseId + prayer + (day * 10));
      }
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // TODO: navigate to timeline dashboard when notification is tapped.
    // Use GoRouter with a GlobalKey<NavigatorState> or a navigation service.
  }

  static String _adhanMessage(PrayerName prayer) {
    switch (prayer) {
      case PrayerName.fajr:
        return 'As-salatu Khayrun Minan-Nawm — Prayer is better than sleep 🌅';
      case PrayerName.dhuhr:
        return 'Pause, stand, and reconnect with Allah ☀️';
      case PrayerName.asr:
        return 'The afternoon prayer — do not let the sun set before you pray 🌤';
      case PrayerName.maghrib:
        return 'The sun has set — Maghrib prayer time 🌆';
      case PrayerName.isha:
        return 'End your day with gratitude and Isha prayer 🌙';
    }
  }
}
