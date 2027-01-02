/// Streaks as they are saved, on a real database.
library;

import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:productive_muslim/features/habits/data/models/habit_model.dart';
import 'package:productive_muslim/features/habits/data/repositories/habits_repository_impl.dart';
import 'package:productive_muslim/features/habits/domain/entities/habit.dart';
import 'package:productive_muslim/features/habits/domain/usecases/streak_calculator.dart';

import '../../../helpers/isar_test_library.dart';

void main() {
  late Isar isar;
  late HabitsRepositoryImpl repository;
  late Directory dir;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime ago(int days) => DateTime(today.year, today.month, today.day - days);

  setUpAll(() => Isar.initializeIsarCore(
      libraries: {Abi.current(): isarTestLibraryPath()}));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('pm_streaks_test');
    isar = await Isar.open([HabitModelSchema, StreakRecordModelSchema],
        directory: dir.path, name: 'streaks');
    repository = HabitsRepositoryImpl(
        isar: isar, streakCalculator: const StreakCalculator());
    await repository.saveHabit(Habit(
      id: 'fajr',
      name: 'Fajr',
      emoji: '',
      category: HabitCategory.spiritual,
      targetFrequencyPerWeek: 7,
      scheduledDays: const [0, 1, 2, 3, 4, 5, 6],
      timeAnchor: 'fajr',
      currentStreak: 0,
      longestStreak: 0,
      isActive: true,
      streakPauseOnCycle: false,
      isSystemHabit: true,
      notificationsEnabled: true,
      createdAt: ago(40),
    ));
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  Future<Habit> shown() async =>
      (await repository.getAllHabits()).getOrElse(() => []).single;

  test('a streak ends after missed days, though nothing was tapped', () async {
    await isar.writeTxn(() async {
      for (final day in [6, 5, 4]) {
        await isar.streakRecordModels.put(StreakRecordModel()
          ..recordId = '$day'
          ..habitId = 'fajr'
          ..date = ago(day)
          ..completed = true
          ..excused = false
          ..pauseReason = StreakPauseReason.none.name);
      }
      final habit = (await isar.habitModels.where().findFirst())!
        ..currentStreak = 3
        ..longestStreak = 3;
      await isar.habitModels.put(habit);
    });
    final habit = await shown();
    expect((habit.currentStreak, habit.longestStreak), (0, 3));
  });

  test('a day is done or excused, never both', () async {
    await repository.recordExcused(
        habitId: 'fajr', date: today, reason: StreakPauseReason.values.last);
    final done =
        (await repository.recordCompletion(habitId: 'fajr', date: today))
            .getOrElse(() => throw StateError('not saved'));
    expect((done.completed, done.excused), (true, false));
    final excused = (await repository.recordExcused(
            habitId: 'fajr', date: today, reason: StreakPauseReason.values.last))
        .getOrElse(() => throw StateError('not saved'));
    expect((excused.completed, excused.excused), (false, true));
    expect(excused.completedAt, isNull);
  });
}
