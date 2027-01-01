import '../../features/prayer/domain/entities/prayer_times.dart';
import 'adhan_voice.dart';
import 'own_adhan.dart';

/// The chosen voice, together with the person's own files.
class AdhanChoice {
  final AdhanVoice voice;

  /// The file for [AdhanVoice.own], if one was picked.
  final OwnAdhan? ownDaily;

  /// The file for Fajr. Without one the app's own Fajr recording plays.
  final OwnAdhan? ownFajr;

  const AdhanChoice(AdhanVoice voice, {this.ownDaily, this.ownFajr})
      // The voice comes back with a backup, the file stays on its phone.
      : voice = voice == AdhanVoice.own && ownDaily == null
            ? AdhanVoice.khalafOne
            : voice;

  /// A recording in res/raw, or the address of a file on the phone. Null is
  /// the phone's own notification sound.
  String? soundFor(PrayerName prayer) {
    if (voice == AdhanVoice.phone) return null;
    if (prayer == PrayerName.fajr) {
      return ownFajr?.uri ?? AdhanVoice.fajrSound;
    }
    return voice == AdhanVoice.own ? ownDaily!.uri : voice.sound;
  }
}
