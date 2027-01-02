import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/features/onboarding/domain/entities/user_profile.dart';
import 'package:productive_muslim/features/prayer/data/repositories/prayer_time_service.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';
import 'package:productive_muslim/features/ramadan/domain/entities/ramadan_entities.dart';
import 'package:productive_muslim/features/ramadan/domain/usecases/hijri_converter.dart';
import 'package:productive_muslim/features/ramadan/domain/usecases/ramadan_timeline_generator.dart';
import 'package:productive_muslim/features/timeline/domain/entities/time_block.dart';
import 'package:productive_muslim/l10n/app_localizations.dart';
import 'package:productive_muslim/shared/l10n/labels.dart';

import '../../../helpers/ramadan_settings.dart';

UserProfile _profile(String method) => UserProfile(
      name: 'Omar',
      gender: 'male',
      occupationId: 'dev',
      occupationLabel: 'Developer',
      occupationType: 'remote',
      workStartHour: 9,
      workStartMinute: 0,
      workEndHour: 17,
      workEndMinute: 0,
      workDays: const [0, 1, 2, 3, 4],
      latitude: 21.4225,
      longitude: 39.8262,
      city: 'Makkah',
      timezone: 'Asia/Riyadh',
      calculationMethod: method,
      madhab: 'shafi',
      fitnessActivityIds: const [],
      gymDays: const [],
      preferredGymTime: 'evening',
      isRamadanMode: true,
      createdAt: DateTime(2026),
    );

void main() {
  const hijri = HijriConverter();
  final service = PrayerTimeService();

  DailyPrayerTimes prayers(DateTime date, {String method = 'UmmAlQura'}) =>
      service
          .getPrayerTimes(profile: _profile(method), date: date)
          .getOrElse(() => throw StateError('no prayer times'));

  List<TimeBlock> blocksOn(int ramadanDay) {
    final date = hijri.toGregorian(
        HijriDate(year: 1448, month: 9, day: ramadanDay));
    return RamadanTimelineGenerator(hijri: hijri)
        .generate(
          date: date,
          userProfile: _profile('UmmAlQura'),
          prayerTimes: prayers(date),
          ramadanProfile: ramadanSettings(),
        )
        .blocks;
  }

  test('the 27th night is the evening of day 26', () {
    Duration tarawih(int day) => blocksOn(day)
        .firstWhere((b) => b.title.toLowerCase().contains('tarawih'))
        .duration;
    expect(tarawih(26), greaterThan(tarawih(25)));
  });

  test('every day of Ramadan keeps its five prayers', () {
    for (var day = 1; day <= 29; day++) {
      expect(
        [
          for (final b in blocksOn(day))
            if (b.type == TimeBlockType.prayer && b.linkedPrayer != null)
              b.linkedPrayer,
        ],
        PrayerName.values,
        reason: 'day $day',
      );
    }
  });

  test('Umm al-Qura: Isha is two hours after Maghrib in Ramadan only', () {
    int gap(DateTime date, {String method = 'UmmAlQura'}) {
      final p = prayers(date, method: method);
      return p.isha.time.difference(p.maghrib.time).inMinutes;
    }

    expect(gap(DateTime(2027, 2, 15)), closeTo(120, 1));
    expect(gap(DateTime(2027, 4, 15)), closeTo(90, 1));
    expect(gap(DateTime(2027, 2, 15), method: 'Egyptian'), lessThan(100));
  });

  testWidgets('the night prayers have Arabic names', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(Localizations(
      locale: const Locale('ar'),
      delegates: AppLocalizations.localizationsDelegates,
      child: Builder(builder: (c) {
        context = c;
        return const SizedBox();
      }),
    ));
    await tester.pump();
    final names = [
      for (final day in [20, 27])
        for (final b in blocksOn(day))
          if (b.type == TimeBlockType.prayer) context.blockTitle(b),
    ];
    expect(names, contains('التراويح'));
    expect(names.where((n) => RegExp('[A-Za-z]').hasMatch(n)), isEmpty);
  });
}
