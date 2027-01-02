import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/features/onboarding/domain/entities/user_profile.dart';
import 'package:productive_muslim/features/prayer/data/repositories/prayer_time_service.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';
import 'package:productive_muslim/features/ramadan/domain/usecases/hijri_converter.dart';
import 'package:productive_muslim/features/ramadan/domain/usecases/ramadan_timeline_generator.dart';
import 'package:productive_muslim/features/timeline/domain/entities/time_block.dart';
import 'package:productive_muslim/features/timeline/domain/repositories/timeline_repository.dart';
import 'package:productive_muslim/features/timeline/domain/usecases/timeline_generator_service.dart';
import 'package:productive_muslim/features/timeline/domain/usecases/timeline_usecases.dart';

import '../../../helpers/ramadan_settings.dart';

class _Repository extends Mock implements TimelineRepository {}

final _date = DateTime(2026, 1, 1);

UserProfile _profile({int buffer = 10, bool ramadan = false}) => UserProfile(
      name: 'Omar',
      gender: 'male',
      occupationId: 'software_engineer',
      occupationLabel: 'Software engineer',
      occupationType: 'remote',
      workStartHour: 9,
      workStartMinute: 0,
      workEndHour: 17,
      workEndMinute: 0,
      workDays: const [0, 1, 2, 3, 4],
      latitude: 30.0444,
      longitude: 31.2357,
      city: 'Cairo',
      timezone: 'Africa/Cairo',
      calculationMethod: 'Egyptian',
      madhab: 'shafi',
      prayerBufferMinutes: buffer,
      fitnessActivityIds: const [],
      gymDays: const [],
      gymDurationMinutes: 60,
      preferredGymTime: 'evening',
      targetSleepHours: 7,
      wakeUpOffsetFromFajrMinutes: -30,
      dailyQuranPagesGoal: 2,
      cycleAwareStreaks: false,
      isRamadanMode: ramadan,
      isOnboardingComplete: true,
      createdAt: _date,
    );

void main() {
  test('building a day again keeps its prayers and intention', () async {
    final repository = _Repository();
    DailyTimeline? saved;
    registerFallbackValue(DailyTimeline(
        date: _date,
        dayType: DayType.weekday,
        blocks: const [],
        generatedAt: _date));
    when(() => repository.getTimeline(_date))
        .thenAnswer((_) async => Right(saved));
    when(() => repository.saveTimeline(any())).thenAnswer((call) async {
      saved = call.positionalArguments.single as DailyTimeline;
      return Right(saved!);
    });
    final build = GenerateAndSaveTimeline(
      repository: repository,
      prayerTimeService: PrayerTimeService(),
      generatorService: TimelineGeneratorService(),
    );

    await build(GenerateTimelineParams(profile: _profile(), date: _date));
    expect(saved!.prayerBlocks, hasLength(5));
    saved = saved!.copyWith(
      morningIntention: 'Finish the report',
      eveningReflection: 'Calm day',
      blocks: [
        for (final b in saved!.blocks)
          b.linkedPrayer == PrayerName.dhuhr && b.type == TimeBlockType.prayer
              ? b.copyWith(isCompleted: true)
              : b,
      ],
    );

    await build(
        GenerateTimelineParams(profile: _profile(buffer: 20), date: _date));
    expect(saved!.morningIntention, 'Finish the report');
    expect(saved!.eveningReflection, 'Calm day');
    expect(
      [
        for (final b in saved!.prayerBlocks)
          if (b.isCompleted) b.linkedPrayer,
      ],
      [PrayerName.dhuhr],
    );
  });

  test('Today in Ramadan mode has suhoor and iftar, and no lunch', () async {
    final day = DateTime(2027, 2, 15);
    final repository = _Repository();
    DailyTimeline? saved;
    registerFallbackValue(DailyTimeline(
        date: _date,
        dayType: DayType.weekday,
        blocks: const [],
        generatedAt: _date));
    when(() => repository.getTimeline(day))
        .thenAnswer((_) async => const Right(null));
    when(() => repository.saveTimeline(any())).thenAnswer((call) async {
      saved = call.positionalArguments.single as DailyTimeline;
      return Right(saved!);
    });
    final build = GenerateAndSaveTimeline(
      repository: repository,
      prayerTimeService: PrayerTimeService(),
      generatorService: TimelineGeneratorService(),
      ramadanGenerator:
          RamadanTimelineGenerator(hijri: const HijriConverter()),
      ramadanProfile: () async => ramadanSettings(),
    );

    await build(
        GenerateTimelineParams(profile: _profile(ramadan: true), date: day));
    final titles = [for (final b in saved!.blocks) b.title.toLowerCase()];
    expect(titles.where((t) => t.contains('suhoor')), isNotEmpty);
    expect(titles.where((t) => t.contains('iftar')), isNotEmpty);
    expect(titles.where((t) => t.contains('lunch')), isEmpty);
    expect([for (final b in saved!.prayerBlocks) b.linkedPrayer],
        PrayerName.values);

    await build(GenerateTimelineParams(profile: _profile(), date: day));
    expect([for (final b in saved!.blocks) b.title.toLowerCase()],
        isNot(contains(contains('suhoor'))));
  });
}
