import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../../prayer/data/repositories/prayer_time_service.dart';
import '../entities/time_block.dart';
import '../repositories/timeline_repository.dart';
import 'timeline_generator_service.dart';
import '../../../prayer/domain/usecases/prayer_link.dart';
import '../../../ramadan/domain/entities/ramadan_entities.dart';
import '../../../ramadan/domain/usecases/ramadan_timeline_generator.dart';

// ─── GENERATE TIMELINE ────────────────────────────────────────────────────────
class GenerateTimelineParams extends Equatable {
  final UserProfile profile;
  final DateTime date;

  const GenerateTimelineParams({required this.profile, required this.date});

  @override
  List<Object?> get props => [profile, date];
}

class GenerateAndSaveTimeline
    implements UseCase<DailyTimeline, GenerateTimelineParams> {
  final TimelineRepository repository;
  final PrayerTimeService prayerTimeService;
  final TimelineGeneratorService generatorService;

  /// A day in Ramadan mode has suhoor and iftar in place of the usual meals.
  final RamadanTimelineGenerator? ramadanGenerator;
  final Future<RamadanProfile> Function()? ramadanProfile;

  GenerateAndSaveTimeline({
    required this.repository,
    required this.prayerTimeService,
    required this.generatorService,
    this.ramadanGenerator,
    this.ramadanProfile,
  });

  @override
  Future<Either<Failure, DailyTimeline>> call(
      GenerateTimelineParams params) async {
    // 1. Get prayer times for the date
    final prayerResult = prayerTimeService.getPrayerTimes(
      profile: params.profile,
      date: params.date,
    );

    return prayerResult.fold(
      (failure) => Left(failure),
      (prayerTimes) async {
        // 2. Run the scheduling algorithm
        final ramadan = ramadanGenerator, settings = ramadanProfile;
        final timeline =
            params.profile.isRamadanMode && ramadan != null && settings != null
                ? ramadan.generate(
                    date: params.date,
                    userProfile: params.profile,
                    prayerTimes: prayerTimes,
                    ramadanProfile: await settings(),
                  )
                : generatorService.generate(
                    date: params.date,
                    profile: params.profile,
                    prayerTimes: prayerTimes,
                  );

        // 3. Persist to Isar. Building a day again keeps what the person
        // wrote and the prayers they prayed.
        final before = (await repository.getTimeline(params.date))
            .fold((_) => null, (t) => t);
        if (before == null) return repository.saveTimeline(timeline);
        final prayed = {
          for (final b in before.prayerBlocks)
            if (b.isCompleted) b.linkedPrayer,
        };
        return repository.saveTimeline(timeline.copyWith(
          morningIntention: before.morningIntention,
          eveningReflection: before.eveningReflection,
          blocks: [
            for (final b in timeline.blocks)
              b.type == TimeBlockType.prayer && prayed.contains(b.linkedPrayer)
                  ? b.copyWith(isCompleted: true)
                  : b,
          ],
        ));
      },
    );
  }
}

// ─── FORGET DAYS AHEAD ────────────────────────────────────────────────────────
/// Drops the days built ahead of time, which follow the old city or hours.
/// They are built again when they are opened.
class ForgetDaysAhead {
  final TimelineRepository repository;
  ForgetDaysAhead(this.repository);

  Future<void> call() => repository.deleteAfter(DateTime.now());
}

// ─── GET TIMELINE ─────────────────────────────────────────────────────────────
class GetTimeline implements UseCase<DailyTimeline?, DateTime> {
  final TimelineRepository repository;
  GetTimeline(this.repository);

  @override
  Future<Either<Failure, DailyTimeline?>> call(DateTime date) =>
      repository.getTimeline(date);
}

// ─── COMPLETE BLOCK ───────────────────────────────────────────────────────────
class CompleteBlockParams extends Equatable {
  final String blockId;
  final DateTime date;
  const CompleteBlockParams({required this.blockId, required this.date});

  @override
  List<Object?> get props => [blockId, date];
}

class CompleteBlock implements UseCase<TimeBlock, CompleteBlockParams> {
  final TimelineRepository repository;
  final PrayerLink? prayerLink;
  CompleteBlock(this.repository, {this.prayerLink});

  @override
  Future<Either<Failure, TimeBlock>> call(CompleteBlockParams params) async {
    final result =
        await repository.completeBlock(params.blockId, params.date);
    final block = result.fold((_) => null, (b) => b);
    if (block != null) {
      await prayerLink?.blockChanged(block, params.date, done: true);
    }
    return result;
  }
}

// ─── SKIP BLOCK ───────────────────────────────────────────────────────────────
class SkipBlock implements UseCase<TimeBlock, CompleteBlockParams> {
  final TimelineRepository repository;
  SkipBlock(this.repository);

  @override
  Future<Either<Failure, TimeBlock>> call(CompleteBlockParams params) =>
      repository.skipBlock(params.blockId, params.date);
}

// ─── REOPEN BLOCK ─────────────────────────────────────────────────────────────
class ReopenBlock implements UseCase<TimeBlock, CompleteBlockParams> {
  final TimelineRepository repository;
  final PrayerLink? prayerLink;
  ReopenBlock(this.repository, {this.prayerLink});

  @override
  Future<Either<Failure, TimeBlock>> call(CompleteBlockParams params) async {
    final result = await repository.reopenBlock(params.blockId, params.date);
    final block = result.fold((_) => null, (b) => b);
    if (block != null) {
      await prayerLink?.blockChanged(block, params.date, done: false);
    }
    return result;
  }
}

// ─── SET MORNING INTENTION ────────────────────────────────────────────────────
class SetIntentionParams extends Equatable {
  final DateTime date;
  final String text;
  const SetIntentionParams({required this.date, required this.text});

  @override
  List<Object?> get props => [date, text];
}

class SetMorningIntention
    implements UseCase<DailyTimeline, SetIntentionParams> {
  final TimelineRepository repository;
  SetMorningIntention(this.repository);

  @override
  Future<Either<Failure, DailyTimeline>> call(SetIntentionParams params) =>
      repository.setMorningIntention(params.date, params.text);
}

// ─── SET EVENING REFLECTION ───────────────────────────────────────────────────
class SetEveningReflection
    implements UseCase<DailyTimeline, SetIntentionParams> {
  final TimelineRepository repository;
  SetEveningReflection(this.repository);

  @override
  Future<Either<Failure, DailyTimeline>> call(SetIntentionParams params) =>
      repository.setEveningReflection(params.date, params.text);
}
