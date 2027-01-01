import '../../features/prayer/domain/entities/prayer_times.dart';

/// Who calls the adhan when a prayer comes in.
///
/// The recordings are in android/app/src/main/res/raw, each under a licence
/// that allows it; see docs/ADHAN_RECORDINGS.md before adding one.
enum AdhanVoice {
  khalafOne('khalaf_1', 'adhan_khalaf_1'),
  khalafTwo('khalaf_2', 'adhan_khalaf_2'),
  aaqib('aaqib', 'adhan_aaqib'),
  asim('asim', 'adhan_asim'),

  /// The phone's own notification sound.
  phone('phone', null);

  /// What is saved in the settings and in backups.
  final String id;

  /// The recording's name in res/raw, without its extension.
  final String? sound;

  const AdhanVoice(this.id, this.sound);

  /// Fajr's adhan says "prayer is better than sleep", so it needs its own
  /// recording whichever voice is chosen.
  static const String fajrSound = 'adhan_fajr_khalaf';

  /// How long each recording is, in seconds.
  static const Map<String, int> lengths = {
    'adhan_khalaf_1': 140,
    'adhan_khalaf_2': 132,
    'adhan_aaqib': 84,
    'adhan_asim': 220,
    fajrSound: 99,
  };

  static AdhanVoice byId(String? id) =>
      values.firstWhere((v) => v.id == id, orElse: () => khalafOne);

  String? soundFor(PrayerName prayer) => this == phone
      ? null
      : prayer == PrayerName.fajr
          ? fajrSound
          : sound;
}
