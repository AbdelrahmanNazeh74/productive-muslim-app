import '../../features/prayer/domain/entities/prayer_times.dart';
import 'adhan_choice.dart';

/// Ids of the Android channels the app's own alerts use.
class NotificationChannels {
  const NotificationChannels._();

  static const prayerBuffer = 'prayer_buffer';
  static const quranReminder = 'quran_reminder';
  static const habitReminder = 'habit_reminder';

  /// Prayer times with the phone's own sound.
  static const prayerPhoneSound = 'prayer_adhan';

  /// The channel that plays [sound], as [AdhanChoice.soundFor] gives it.
  static String forAdhan(String? sound) {
    if (sound == null) return prayerPhoneSound;
    return sound.startsWith('content:')
        ? 'adhan_own_${Uri.parse(sound).pathSegments.last}'
        : sound;
  }

  /// The prayer channels among [existing] that [choice] doesn't need.
  static Set<String> unusedAdhan(
      Iterable<String> existing, AdhanChoice choice) {
    final needed = {
      for (final p in PrayerName.values) forAdhan(choice.soundFor(p)),
    };
    return {
      for (final id in existing)
        if ((id == prayerPhoneSound || id.startsWith('adhan_')) &&
            !needed.contains(id))
          id,
    };
  }
}
