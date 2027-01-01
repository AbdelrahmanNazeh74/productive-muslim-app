import '../../features/prayer/domain/entities/prayer_times.dart';
import 'adhan_voice.dart';

/// Ids of the Android channels the app's own alerts use.
class NotificationChannels {
  const NotificationChannels._();

  static const prayerBuffer = 'prayer_buffer';
  static const quranReminder = 'quran_reminder';
  static const habitReminder = 'habit_reminder';

  /// Prayer times with the phone's own sound.
  static const prayerPhoneSound = 'prayer_adhan';

  /// The channel that plays [sound].
  static String forAdhan(String? sound) => sound ?? prayerPhoneSound;

  static Set<String> _adhanOf(AdhanVoice voice) =>
      {for (final p in PrayerName.values) forAdhan(voice.soundFor(p))};

  /// Every prayer channel that [chosen] doesn't need.
  static Set<String> unusedAdhan(AdhanVoice chosen) => {
        for (final voice in AdhanVoice.values) ..._adhanOf(voice),
      }.difference(_adhanOf(chosen));
}
