import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/celebration_overlay.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../../prayer/domain/usecases/prayer_link.dart';
import '../../../timeline/presentation/bloc/timeline_bloc.dart';
import '../../../timeline/presentation/widgets/timeline_widgets.dart';
import '../../domain/entities/habit.dart';
import '../bloc/habits_bloc.dart';
import '../widgets/habits_widgets.dart';

/// Streaks worth stopping for. Every other day is marked quietly.
bool isStreakMilestone(int days) =>
    const {7, 14, 30, 60}.contains(days) || (days > 0 && days % 100 == 0);

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  static const _uuid = Uuid();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context
      .read<HabitsBloc>()
      .add(HabitsLoadRequested(date: DateTime.now()));

  void _celebrate(BuildContext context, HabitsState state) {
    final habit = state.findHabit(state.lastCompletedHabitId!);
    if (habit == null || !isStreakMilestone(habit.currentStreak)) return;
    FullScreenCelebrationOverlay.show(
      context,
      habitName: context.habitName(habit.name),
      streakCount: habit.currentStreak,
      isBest: habit.currentStreak >= habit.longestStreak,
    );
  }

  void _toggle(HabitsState state, Habit habit) {
    final bloc = context.read<HabitsBloc>();
    if (state.isCompleted(habit.id)) {
      bloc.add(HabitUndone(habitId: habit.id, date: DateTime.now()));
    } else {
      HapticFeedback.lightImpact();
      bloc.add(HabitCompleted(habitId: habit.id, date: DateTime.now()));
    }
  }

  Future<void> _open(HabitsState state, Habit habit) async {
    final action = await showHabitDetails(
      context,
      habit: habit,
      isCompleted: state.isCompleted(habit.id),
      isExcused: state.isExcused(habit.id),
      days: state.recentDays[habit.id] ?? const [],
    );
    if (!mounted) return;
    switch (action) {
      case HabitAction.toggle:
        _toggle(state, habit);
      case HabitAction.excuse:
        final reason = await showExcuseReasons(context);
        if (reason == null || !mounted) return;
        context.read<HabitsBloc>().add(HabitExcused(
            habitId: habit.id, date: DateTime.now(), reason: reason));
      case HabitAction.edit:
        _edit(habit);
      case HabitAction.delete:
        await _delete(habit);
      case null:
        break;
    }
  }

  void _edit([Habit? existing]) {
    final bloc = context.read<HabitsBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => AddHabitSheet(
        existing: existing,
        onSave: (habit) => bloc.add(existing == null
            ? HabitAdded(habit.copyWith(id: _uuid.v4()))
            : HabitUpdated(habit)),
      ),
    );
  }

  Future<void> _delete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.l10n.habitDeleteConfirm),
        content: Text(dialog.l10n.habitDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(dialog.l10n.buttonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: dialog.colors.error),
            child: Text(dialog.l10n.buttonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<HabitsBloc>().add(HabitDeleted(habit.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final times = context.select<TimelineBloc, DailyPrayerTimes?>(
        (b) => b.state.prayerTimes);
    final todayTimes =
        times != null && DateUtils.isSameDay(times.date, now) ? times : null;

    return BlocConsumer<HabitsBloc, HabitsState>(
      listenWhen: (before, after) =>
          after.newPersonalBest &&
          after.lastCompletedHabitId != null &&
          before != after,
      listener: _celebrate,
      builder: (context, state) {
        final l = context.l10n;
        final prayers = <PrayerName, Habit>{
          for (final name in PrayerName.values)
            for (final h in state.habits)
              if (prayerOfHabit(h) == name) name: h,
        };
        final others = [
          for (final h in state.habits)
            if (prayerOfHabit(h) == null && h.isScheduledToday) h,
        ];
        final prayed =
            prayers.values.where((h) => state.isCompleted(h.id)).length;
        final headline = prayers.isEmpty
            ? l.tabHabits
            : prayed == 0
                ? l.nonePrayed
                : prayed == prayers.length
                    ? l.allPrayed
                    : context.digits(l.prayedToGo(
                        '$prayed', '${prayers.length - prayed}'));

        return TintedPage(
          tint: context.colors.skyTint,
          eyebrow: context.longDate(now),
          headline: headline,
          headerChild: prayers.isEmpty
              ? null
              : PrayerHabitArches(
                  habits: prayers,
                  isDone: (h) => state.isCompleted(h.id),
                  times: todayTimes,
                  now: now,
                  onTap: (h) => _toggle(state, h),
                ),
          children: _content(context, state, others),
        );
      },
    );
  }

  List<Widget> _content(
      BuildContext context, HabitsState state, List<Habit> others) {
    final l = context.l10n;
    if (state.habits.isEmpty) {
      return [
        switch (state.status) {
          HabitsStatus.error => TimelineMessage(
              title: l.habitsLoadError,
              body: l.errorTryAgainBody,
              action: l.buttonRetry,
              onAction: _load,
            ),
          HabitsStatus.loaded => TimelineMessage(
              title: l.noHabitsYet,
              body: l.habitsEmptyBody,
              action: l.addHabit,
              onAction: _edit,
            ),
          _ => const TimelineSkeleton(),
        },
      ];
    }
    return [
      SectionTitle(
        l.tabHabits,
        trailing: TextButton.icon(
          onPressed: _edit,
          icon: const Icon(Icons.add, size: 20),
          label: Text(l.addHabit),
        ),
      ),
      if (others.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l.habitsEmptyBody, style: context.text.bodyLarge),
        ),
      for (final habit in others)
        HabitRow(
          key: ValueKey(habit.id),
          habit: habit,
          isCompleted: state.isCompleted(habit.id),
          isExcused: state.isExcused(habit.id),
          days: state.recentDays[habit.id] ?? const [],
          onToggle: () => _toggle(state, habit),
          onOpen: () => _open(state, habit),
        ),
    ];
  }
}
