import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/services/adhan_choice.dart';
import 'package:productive_muslim/core/services/adhan_voice.dart';
import 'package:productive_muslim/core/services/notification_channels.dart';
import 'package:productive_muslim/core/services/own_adhan.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';

void main() {
  const mine = OwnAdhan(
      uri: 'content://media/external_primary/audio/media/41',
      name: 'Cairo',
      seconds: 180);
  const mineFajr = OwnAdhan(
      uri: 'content://media/external_primary/audio/media/42',
      name: 'Cairo Fajr',
      seconds: 200);
  final builtIn = AdhanVoice.values
      .where((v) => v != AdhanVoice.phone && v != AdhanVoice.own);

  test('every recording is a file in the Android app, and has a length', () {
    final sounds = {
      AdhanVoice.fajrSound,
      for (final v in builtIn) v.sound!,
    };
    for (final sound in sounds) {
      expect(File('android/app/src/main/res/raw/$sound.ogg').existsSync(),
          isTrue,
          reason: sound);
      expect(AdhanVoice.lengths[sound], greaterThan(30), reason: sound);
    }
    expect(AdhanVoice.lengths.keys.toSet(), sounds);
  });

  test('Fajr has its own adhan and no other prayer uses it', () {
    for (final v in builtIn) {
      for (final p in PrayerName.values) {
        expect(AdhanChoice(v).soundFor(p) == AdhanVoice.fajrSound,
            p == PrayerName.fajr,
            reason: '$v $p');
      }
    }
  });

  test('the phone sound plays no adhan, whatever files there are', () {
    const choice =
        AdhanChoice(AdhanVoice.phone, ownDaily: mine, ownFajr: mineFajr);
    for (final p in PrayerName.values) {
      expect(choice.soundFor(p), isNull);
    }
  });

  test("a person's file calls every prayer but Fajr", () {
    const choice = AdhanChoice(AdhanVoice.own, ownDaily: mine);
    for (final p in PrayerName.values) {
      expect(choice.soundFor(p),
          p == PrayerName.fajr ? AdhanVoice.fajrSound : mine.uri);
    }
  });

  test("a person's Fajr file goes with any voice", () {
    const choice = AdhanChoice(AdhanVoice.aaqib, ownFajr: mineFajr);
    expect(choice.soundFor(PrayerName.fajr), mineFajr.uri);
    expect(choice.soundFor(PrayerName.asr), AdhanVoice.aaqib.sound);
  });

  test('without its file, the choice falls back to a recording', () {
    const choice = AdhanChoice(AdhanVoice.own);
    expect(choice.voice, AdhanVoice.khalafOne);
    expect(choice.soundFor(PrayerName.isha), AdhanVoice.khalafOne.sound);
  });

  test('ids are unique, and an unknown one falls back to a voice', () {
    expect(AdhanVoice.values.map((v) => v.id).toSet(),
        hasLength(AdhanVoice.values.length));
    for (final v in AdhanVoice.values) {
      expect(AdhanVoice.byId(v.id), v);
    }
    expect(AdhanVoice.byId('gone'), AdhanVoice.khalafOne);
  });

  test('only the prayer channels in use are kept', () {
    final existing = [
      'prayer_adhan',
      'prayer_buffer',
      'app_updates',
      'adhan_aaqib',
      'adhan_fajr_khalaf',
      'adhan_own_40',
      'adhan_own_41',
    ];
    expect(
        NotificationChannels.unusedAdhan(
            existing, const AdhanChoice(AdhanVoice.own, ownDaily: mine)),
        {'prayer_adhan', 'adhan_aaqib', 'adhan_own_40'});
    expect(
        NotificationChannels.unusedAdhan(
            existing, const AdhanChoice(AdhanVoice.phone)),
        {'adhan_aaqib', 'adhan_fajr_khalaf', 'adhan_own_40', 'adhan_own_41'});
  });
}
