import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/services/adhan_voice.dart';
import 'package:productive_muslim/core/services/notification_channels.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';

void main() {
  final sounds = {
    for (final v in AdhanVoice.values)
      for (final p in PrayerName.values)
        if (v.soundFor(p) != null) v.soundFor(p)!,
  };

  test('every sound is a file in the Android app, and has a length', () {
    for (final sound in sounds) {
      expect(File('android/app/src/main/res/raw/$sound.ogg').existsSync(),
          isTrue,
          reason: sound);
      expect(AdhanVoice.lengths[sound], greaterThan(30), reason: sound);
    }
    expect(AdhanVoice.lengths.keys.toSet(), sounds);
  });

  test('Fajr has its own adhan and no other prayer uses it', () {
    for (final v in AdhanVoice.values.where((v) => v != AdhanVoice.phone)) {
      for (final p in PrayerName.values) {
        expect(v.soundFor(p) == AdhanVoice.fajrSound, p == PrayerName.fajr,
            reason: '$v $p');
      }
    }
  });

  test('the phone sound plays no adhan, Fajr included', () {
    for (final p in PrayerName.values) {
      expect(AdhanVoice.phone.soundFor(p), isNull);
    }
  });

  test('ids are unique, and an unknown one falls back to a voice', () {
    expect(AdhanVoice.values.map((v) => v.id).toSet(),
        hasLength(AdhanVoice.values.length));
    for (final v in AdhanVoice.values) {
      expect(AdhanVoice.byId(v.id), v);
    }
    expect(AdhanVoice.byId('gone'), AdhanVoice.khalafOne);
  });

  test('only the channels of the chosen voice are kept', () {
    for (final v in AdhanVoice.values) {
      final removed = NotificationChannels.unusedAdhan(v);
      for (final p in PrayerName.values) {
        expect(removed,
            isNot(contains(NotificationChannels.forAdhan(v.soundFor(p)))));
      }
    }
    expect(NotificationChannels.unusedAdhan(AdhanVoice.phone), sounds);
    expect(NotificationChannels.unusedAdhan(AdhanVoice.aaqib),
        contains(NotificationChannels.prayerPhoneSound));
  });
}
