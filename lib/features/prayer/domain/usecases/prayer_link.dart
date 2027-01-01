import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/repositories/habits_repository.dart';
import '../../../timeline/domain/entities/time_block.dart';
import '../../../timeline/domain/repositories/timeline_repository.dart';
import '../entities/prayer_times.dart';

/// The prayer a seeded prayer habit stands for, or null for other habits.
PrayerName? prayerOfHabit(Habit habit) {
  final name = habit.name.toLowerCase();
  if (!habit.isSystemHabit || !name.endsWith(' prayer')) return null;
  return PrayerName.values.where((p) => name.startsWith(p.name)).firstOrNull;
}

/// Keeps the two records of a prayer the same: its block in the day's schedule
/// and its habit, which streaks and insights are counted from.
///
/// It writes to the repositories directly, so one change never echoes back.
class PrayerLink {
  final HabitsRepository habits;
  final TimelineRepository timeline;
  const PrayerLink({required this.habits, required this.timeline});

  Future<void> blockChanged(TimeBlock block, DateTime date,
      {required bool done}) async {
    if (block.type != TimeBlockType.prayer || block.linkedPrayer == null) {
      return;
    }
    final all = (await habits.getAllHabits()).getOrElse(() => const []);
    final habit =
        all.where((h) => prayerOfHabit(h) == block.linkedPrayer).firstOrNull;
    if (habit == null) return;
    if (done) {
      await habits.recordCompletion(habitId: habit.id, date: date);
    } else {
      await habits.undoCompletion(habitId: habit.id, date: date);
    }
  }

  Future<void> habitChanged(String habitId, DateTime date,
      {required bool done}) async {
    final all = (await habits.getAllHabits()).getOrElse(() => const []);
    final habit = all.where((h) => h.id == habitId).firstOrNull;
    final prayer = habit == null ? null : prayerOfHabit(habit);
    if (prayer == null) return;
    final day = (await timeline.getTimeline(date)).getOrElse(() => null);
    final block =
        day?.prayerBlocks.where((b) => b.linkedPrayer == prayer).firstOrNull;
    if (block == null || block.isCompleted == done) return;
    if (done) {
      await timeline.completeBlock(block.id, date);
    } else {
      await timeline.reopenBlock(block.id, date);
    }
  }
}
