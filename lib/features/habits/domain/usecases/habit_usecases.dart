import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/habit.dart';
import '../../../prayer/domain/usecases/prayer_link.dart';
import '../repositories/habits_repository.dart';
import 'streak_calculator.dart';
import '../../../onboarding/domain/entities/user_profile.dart';

// ─── GET ALL HABITS ───────────────────────────────────────────────────────────
class GetAllHabits implements UseCase<List<Habit>, NoParams> {
  final HabitsRepository repository;
  GetAllHabits(this.repository);

  @override
  Future<Either<Failure, List<Habit>>> call(NoParams _) =>
      repository.getAllHabits();
}

// ─── SAVE HABIT ───────────────────────────────────────────────────────────────
class SaveHabit implements UseCase<Habit, Habit> {
  final HabitsRepository repository;
  SaveHabit(this.repository);

  @override
  Future<Either<Failure, Habit>> call(Habit habit) =>
      repository.saveHabit(habit);
}

// ─── DELETE HABIT ─────────────────────────────────────────────────────────────
class DeleteHabit implements UseCase<bool, String> {
  final HabitsRepository repository;
  DeleteHabit(this.repository);

  @override
  Future<Either<Failure, bool>> call(String habitId) =>
      repository.deleteHabit(habitId);
}

// ─── ARCHIVE HABIT ────────────────────────────────────────────────────────────
class ArchiveHabit implements UseCase<bool, String> {
  final HabitsRepository repository;
  ArchiveHabit(this.repository);

  @override
  Future<Either<Failure, bool>> call(String habitId) =>
      repository.archiveHabit(habitId);
}

// ─── COMPLETE HABIT ───────────────────────────────────────────────────────────
class CompleteHabitParams extends Equatable {
  final String habitId;
  final DateTime date;
  final String? note;
  const CompleteHabitParams(
      {required this.habitId, required this.date, this.note});

  @override
  List<Object?> get props => [habitId, date];
}

class CompleteHabit implements UseCase<StreakRecord, CompleteHabitParams> {
  final HabitsRepository repository;
  final PrayerLink? prayerLink;
  CompleteHabit(this.repository, {this.prayerLink});

  @override
  Future<Either<Failure, StreakRecord>> call(CompleteHabitParams params) async {
    final result = await repository.recordCompletion(
      habitId: params.habitId,
      date: params.date,
      note: params.note,
    );
    if (result.isRight()) {
      await prayerLink?.habitChanged(params.habitId, params.date, done: true);
    }
    return result;
  }
}

// ─── EXCUSE HABIT ────────────────────────────────────────────────────────────
class ExcuseHabitParams extends Equatable {
  final String habitId;
  final DateTime date;
  final StreakPauseReason reason;
  final String? note;
  const ExcuseHabitParams({
    required this.habitId,
    required this.date,
    required this.reason,
    this.note,
  });

  @override
  List<Object?> get props => [habitId, date, reason];
}

class ExcuseHabit implements UseCase<StreakRecord, ExcuseHabitParams> {
  final HabitsRepository repository;
  ExcuseHabit(this.repository);

  @override
  Future<Either<Failure, StreakRecord>> call(ExcuseHabitParams params) =>
      repository.recordExcused(
        habitId: params.habitId,
        date: params.date,
        reason: params.reason,
        note: params.note,
      );
}

// ─── UNDO COMPLETION ─────────────────────────────────────────────────────────
class UndoHabitParams extends Equatable {
  final String habitId;
  final DateTime date;
  const UndoHabitParams({required this.habitId, required this.date});

  @override
  List<Object?> get props => [habitId, date];
}

class UndoHabitCompletion implements UseCase<bool, UndoHabitParams> {
  final HabitsRepository repository;
  final PrayerLink? prayerLink;
  UndoHabitCompletion(this.repository, {this.prayerLink});

  @override
  Future<Either<Failure, bool>> call(UndoHabitParams params) async {
    final result = await repository.undoCompletion(
        habitId: params.habitId, date: params.date);
    if (result.isRight()) {
      await prayerLink?.habitChanged(params.habitId, params.date, done: false);
    }
    return result;
  }
}

// ─── RECENT DAYS ──────────────────────────────────────────────────────────────
/// The last two weeks of each habit, oldest day first, by habit id.
class GetRecentDays implements UseCase<Map<String, List<DayStatus>>, List<Habit>> {
  static const length = 14;

  final HabitsRepository repository;
  final StreakCalculator calculator;
  GetRecentDays(this.repository, this.calculator);

  @override
  Future<Either<Failure, Map<String, List<DayStatus>>>> call(
      List<Habit> habits) async {
    final now = DateTime.now();
    final to = DateTime(now.year, now.month, now.day);
    final from = DateTime(now.year, now.month, now.day - length + 1);
    final results = await Future.wait([
      for (final habit in habits)
        repository.getRecordsForHabit(habitId: habit.id, from: from, to: to),
    ]);
    final days = <String, List<DayStatus>>{};
    for (final (i, result) in results.indexed) {
      final failure = result.fold<Failure?>((f) => f, (_) => null);
      if (failure != null) return Left(failure);
      final created = habits[i].createdAt;
      final firstDay = DateTime(created.year, created.month, created.day);
      days[habits[i].id] = [
        for (final day in calculator.buildRecentHeatMap(
          records: result.getOrElse(() => const []),
          scheduledDays: habits[i].scheduledDays,
          lookbackDays: length,
        ))
          // A day before the habit existed was not missed.
          day.status == DayStatusType.missed && day.date.isBefore(firstDay)
              ? DayStatus(date: day.date, status: DayStatusType.notScheduled)
              : day,
      ];
    }
    return Right(days);
  }
}

// ─── GET DAILY SUMMARY ────────────────────────────────────────────────────────
class GetDailyHabitSummary implements UseCase<DailyHabitSummary, DateTime> {
  final HabitsRepository repository;
  GetDailyHabitSummary(this.repository);

  @override
  Future<Either<Failure, DailyHabitSummary>> call(DateTime date) =>
      repository.getDailySummary(date);
}

// ─── GET WEEKLY SPIRITUAL SCORE ───────────────────────────────────────────────
class GetWeeklySpiritualScore
    implements UseCase<WeeklySpiritualScore, DateTime> {
  final HabitsRepository repository;
  GetWeeklySpiritualScore(this.repository);

  @override
  Future<Either<Failure, WeeklySpiritualScore>> call(DateTime weekStart) =>
      repository.getWeeklySpiritualScore(weekStart);
}

// ─── GET WEEKLY STATS ─────────────────────────────────────────────────────────
class GetWeeklyStatsParams extends Equatable {
  final String habitId;
  final DateTime weekStart;
  const GetWeeklyStatsParams(
      {required this.habitId, required this.weekStart});

  @override
  List<Object?> get props => [habitId, weekStart];
}

class GetHabitWeeklyStats
    implements UseCase<HabitWeeklyStats, GetWeeklyStatsParams> {
  final HabitsRepository repository;
  GetHabitWeeklyStats(this.repository);

  @override
  Future<Either<Failure, HabitWeeklyStats>> call(
          GetWeeklyStatsParams params) =>
      repository.getWeeklyStats(
          habitId: params.habitId, weekStart: params.weekStart);
}

// ─── SEED DEFAULT HABITS ──────────────────────────────────────────────────────
class SeedDefaultHabitsParams extends Equatable {
  final String gender;
  final bool hasFitness;
  final int quranPagesGoal;
  final bool cycleAware;
  final List<int> gymDays;

  const SeedDefaultHabitsParams({
    required this.gender,
    required this.hasFitness,
    required this.quranPagesGoal,
    required this.cycleAware,
    required this.gymDays,
  });

  SeedDefaultHabitsParams.of(UserProfile profile)
      : this(
          gender: profile.gender,
          hasFitness: profile.fitnessActivityIds.isNotEmpty &&
              !profile.fitnessActivityIds.contains('none'),
          quranPagesGoal: profile.dailyQuranPagesGoal,
          cycleAware: profile.cycleAwareStreaks,
          gymDays: profile.gymDays,
        );

  @override
  List<Object?> get props =>
      [gender, hasFitness, quranPagesGoal, cycleAware, gymDays];
}

class SeedDefaultHabits
    implements UseCase<List<Habit>, SeedDefaultHabitsParams> {
  final HabitsRepository repository;
  SeedDefaultHabits(this.repository);

  @override
  Future<Either<Failure, List<Habit>>> call(
          SeedDefaultHabitsParams params) =>
      repository.seedDefaultHabits(
        gender: params.gender,
        hasFitness: params.hasFitness,
        quranPagesGoal: params.quranPagesGoal,
        cycleAware: params.cycleAware,
        gymDays: params.gymDays,
      );
}
