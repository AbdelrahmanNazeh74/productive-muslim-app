import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/features/habits/domain/entities/habit.dart';
import 'package:productive_muslim/features/habits/domain/repositories/habits_repository.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';
import 'package:productive_muslim/features/prayer/domain/usecases/prayer_link.dart';
import 'package:productive_muslim/features/timeline/domain/entities/time_block.dart';
import 'package:productive_muslim/features/timeline/domain/repositories/timeline_repository.dart';

class _Habits extends Mock implements HabitsRepository {}

class _Timeline extends Mock implements TimelineRepository {}

class _Record extends Fake implements StreakRecord {}

Habit _habit(String id, String name, {bool system = true}) => Habit(
      id: id,
      name: name,
      emoji: '',
      category: HabitCategory.spiritual,
      targetFrequencyPerWeek: 7,
      scheduledDays: const [],
      isSystemHabit: system,
      createdAt: DateTime(2026),
    );

final _date = DateTime(2026, 1, 1);

TimeBlock _asr({bool done = false}) => TimeBlock(
      id: 'block_asr',
      type: TimeBlockType.prayer,
      startTime: DateTime(2026, 1, 1, 14, 48),
      endTime: DateTime(2026, 1, 1, 14, 58),
      title: 'Asr Prayer',
      priority: BlockPriority.fixed,
      linkedPrayer: PrayerName.asr,
      isCompleted: done,
    );

void main() {
  late _Habits habits;
  late _Timeline timeline;
  late PrayerLink link;

  setUp(() {
    habits = _Habits();
    timeline = _Timeline();
    link = PrayerLink(habits: habits, timeline: timeline);
    when(() => habits.getAllHabits()).thenAnswer((_) async => Right([
          _habit('h_fajr', 'Fajr Prayer'),
          _habit('h_asr', 'Asr Prayer'),
          _habit('h_mine', 'Asr prayer', system: false),
          _habit('h_quran', 'Quran Reading'),
        ]));
    when(() => habits.recordCompletion(
            habitId: any(named: 'habitId'), date: _date))
        .thenAnswer((_) async => Right(_Record()));
    when(() =>
            habits.undoCompletion(habitId: any(named: 'habitId'), date: _date))
        .thenAnswer((_) async => const Right(true));
  });

  void day(TimeBlock block) {
    when(() => timeline.getTimeline(_date)).thenAnswer((_) async => Right(
        DailyTimeline(
            date: _date,
            dayType: DayType.weekday,
            blocks: [block],
            generatedAt: _date)));
    when(() => timeline.completeBlock(any(), _date))
        .thenAnswer((_) async => Right(block));
    when(() => timeline.reopenBlock(any(), _date))
        .thenAnswer((_) async => Right(block));
  }

  test('a prayer marked on Today counts for its own habit only', () async {
    await link.blockChanged(_asr(), _date, done: true);
    verify(() => habits.recordCompletion(habitId: 'h_asr', date: _date))
        .called(1);
    verifyNever(() => habits.recordCompletion(
        habitId: any(named: 'habitId', that: isNot('h_asr')), date: _date));
  });

  test('taking the mark back takes it back from the habit', () async {
    await link.blockChanged(_asr(done: true), _date, done: false);
    verify(() => habits.undoCompletion(habitId: 'h_asr', date: _date))
        .called(1);
  });

  test('a prayer habit marks its block, and only when it differs', () async {
    day(_asr());
    await link.habitChanged('h_asr', _date, done: true);
    verify(() => timeline.completeBlock('block_asr', _date)).called(1);

    day(_asr(done: true));
    await link.habitChanged('h_asr', _date, done: true);
    verifyNever(() => timeline.completeBlock(any(), _date));
    await link.habitChanged('h_asr', _date, done: false);
    verify(() => timeline.reopenBlock('block_asr', _date)).called(1);
  });

  test('other habits leave the schedule alone', () async {
    day(_asr());
    await link.habitChanged('h_quran', _date, done: true);
    await link.habitChanged('h_mine', _date, done: true);
    verifyNever(() => timeline.completeBlock(any(), _date));
  });
}
