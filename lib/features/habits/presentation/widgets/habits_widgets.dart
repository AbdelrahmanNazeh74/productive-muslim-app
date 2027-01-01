import 'package:flutter/material.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../../shared/widgets/prayer_arch.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../domain/entities/habit.dart';
import '../../domain/usecases/streak_calculator.dart';

/// The five prayers in the Habits header: tap an arch to mark it.
class PrayerHabitArches extends StatelessWidget {
  final Map<PrayerName, Habit> habits;
  final bool Function(Habit) isDone;

  /// Today's times; null while they are not known.
  final DailyPrayerTimes? times;
  final DateTime now;
  final ValueChanged<Habit> onTap;

  const PrayerHabitArches({
    super.key,
    required this.habits,
    required this.isDone,
    required this.times,
    required this.now,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final MapEntry(key: prayer, value: habit) in habits.entries)
            Expanded(child: _arch(context, prayer, habit)),
        ],
      );

  Widget _arch(BuildContext context, PrayerName prayer, Habit habit) {
    final c = context.colors;
    final done = isDone(habit);
    final time =
        times?.ordered.where((p) => p.name == prayer).firstOrNull?.time;
    // A prayer can be marked once its time has come in.
    final canTap = done || time == null || !time.isAfter(now);
    final name = context.prayer(prayer);
    final note = habit.currentStreak > 0 && (done || time == null)
        ? context.days(habit.currentStreak)
        : time == null
            ? ''
            : context.shortTime(time);
    return Semantics(
      button: canTap,
      checked: done,
      label: '$name, $note',
      excludeSemantics: true,
      onTap: canTap ? () => onTap(habit) : null,
      child: InkWell(
        onTap: canTap ? () => onTap(habit) : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              PrayerArch(done: done, width: 46, outline: c.ink),
              const SizedBox(height: 8),
              FittedBox(
                child: Text(name,
                    style: context.text.labelSmall
                        .weight(FontWeight.w600)
                        .copyWith(color: c.ink)),
              ),
              FittedBox(child: Text(note, style: context.text.labelSmall)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fourteen small bars, oldest first: tall when the habit was done.
class HabitBars extends StatelessWidget {
  final List<DayStatus> days;
  final double height;

  const HabitBars({super.key, required this.days, this.height = 22});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final day in days)
            Container(
              width: 4,
              margin: const EdgeInsetsDirectional.only(end: 2),
              height: switch (day.status) {
                DayStatusType.completed => height,
                DayStatusType.excused => height / 2,
                _ => 4,
              },
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: switch (day.status) {
                  DayStatusType.completed => c.sky,
                  DayStatusType.excused => c.sky.withValues(alpha: 0.45),
                  _ => c.line,
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// One habit: its name and streak open the details, the arch marks today.
class HabitRow extends StatelessWidget {
  final Habit habit;
  final bool isCompleted;
  final bool isExcused;
  final List<DayStatus> days;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const HabitRow({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.isExcused,
    required this.days,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = context.habitName(habit.name);
    final line = isExcused
        ? context.l10n.habitExcusedToday
        : habit.currentStreak > 0
            ? context.l10n.habitInARow(context.days(habit.currentStreak))
            : context.l10n.habitNoStreak;
    return DecoratedBox(
      decoration:
          BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: '$name, $line',
              hint: context.l10n.habitRowHint,
              excludeSemantics: true,
              onTap: onOpen,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: context.text.titleMedium),
                            const SizedBox(height: 2),
                            Text(line,
                                style: context.text.bodyMedium
                                    .copyWith(fontSize: 13)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      HabitBars(days: days),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            checked: isCompleted,
            label: name,
            excludeSemantics: true,
            onTap: onToggle,
            child: InkResponse(
              onTap: onToggle,
              radius: 28,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
                child: PrayerArch(done: isCompleted, width: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum HabitAction { toggle, excuse, edit, delete }

/// A habit's last two weeks and everything that can be done with it.
Future<HabitAction?> showHabitDetails(
  BuildContext context, {
  required Habit habit,
  required bool isCompleted,
  required bool isExcused,
  required List<DayStatus> days,
}) {
  final done = days.where((d) => d.status == DayStatusType.completed).length;
  return showModalBottomSheet<HabitAction>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheet) {
      final l = sheet.l10n;
      final text = sheet.text;
      void choose(HabitAction action) => Navigator.pop(sheet, action);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sheet.habitName(habit.name), style: text.displayMedium),
              const SizedBox(height: 4),
              Text(
                '${sheet.habitCategory(habit.category)}, '
                '${sheet.habitTarget(habit.targetFrequencyPerWeek)}',
                style: text.bodyLarge.copyWith(color: sheet.colors.muted),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.currentStreak > 0
                              ? l.habitInARow(sheet.days(habit.currentStreak))
                              : l.habitNoStreak,
                          style: text.titleMedium,
                        ),
                        if (habit.longestStreak > 0)
                          Text(l.habitBest(sheet.days(habit.longestStreak)),
                              style: text.bodyMedium),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      HabitBars(days: days, height: 36),
                      const SizedBox(height: 6),
                      Text(
                        '${l.habitLast14}: '
                        '${sheet.digits(l.habitDaysDone(done))}',
                        style: text.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (isCompleted)
                OutlinedButton(
                  onPressed: () => choose(HabitAction.toggle),
                  child: Text(l.markNotDone),
                )
              else
                ElevatedButton(
                  onPressed: () => choose(HabitAction.toggle),
                  child: Text(l.markDone),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (!isCompleted && !isExcused)
                    TextButton(
                      onPressed: () => choose(HabitAction.excuse),
                      child: Text(l.habitExcuse),
                    ),
                  if (!habit.isSystemHabit) ...[
                    TextButton(
                      onPressed: () => choose(HabitAction.edit),
                      child: Text(l.editHabit),
                    ),
                    TextButton(
                      onPressed: () => choose(HabitAction.delete),
                      style: TextButton.styleFrom(
                          foregroundColor: sheet.colors.error),
                      child: Text(l.habitDelete),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Asks why today is excused.
Future<StreakPauseReason?> showExcuseReasons(BuildContext context) =>
    showModalBottomSheet<StreakPauseReason>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(sheet.l10n.habitExcuse, style: sheet.text.headlineMedium),
              const SizedBox(height: 4),
              Text(sheet.l10n.habitExcuseBody, style: sheet.text.bodyLarge),
              const SizedBox(height: 12),
              for (final reason in StreakPauseReason.values
                  .where((r) => r != StreakPauseReason.none))
                InkWell(
                  onTap: () => Navigator.pop(sheet, reason),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    alignment: AlignmentDirectional.centerStart,
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: sheet.colors.line)),
                    ),
                    child: Text(sheet.pauseReason(reason),
                        style: sheet.text.bodyLarge),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

/// Adds a habit or edits one.
class AddHabitSheet extends StatefulWidget {
  final Habit? existing;
  final ValueChanged<Habit> onSave;

  const AddHabitSheet({super.key, this.existing, required this.onSave});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late HabitCategory _category =
      widget.existing?.category ?? HabitCategory.personal;
  late int _perWeek = widget.existing?.targetFrequencyPerWeek ?? 7;
  bool _nameMissing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final base = widget.existing ??
        Habit(
          id: '',
          name: name,
          emoji: _category.emoji,
          category: _category,
          createdAt: DateTime.now(),
        );
    widget.onSave(base.copyWith(
      name: name,
      emoji: _category.emoji,
      category: _category,
      targetFrequencyPerWeek: _perWeek,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.existing == null ? l.newHabit : l.editHabit,
                style: text.headlineMedium),
            const SizedBox(height: 20),
            Text(l.habitName, style: text.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              autofocus: widget.existing == null,
              maxLength: 60,
              style: text.bodyLarge,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_nameMissing) setState(() => _nameMissing = false);
              },
              decoration: InputDecoration(
                hintText: l.habitNameHint,
                counterText: '',
                errorText: _nameMissing ? l.habitNameMissing : null,
              ),
            ),
            const SizedBox(height: 20),
            Text(l.habitKind, style: text.labelLarge),
            const SizedBox(height: 8),
            ChoicePills(
              values: HabitCategory.values,
              selected: _category,
              label: context.habitCategory,
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text(l.habitTarget, style: text.labelLarge)),
                Text(context.habitTarget(_perWeek), style: text.bodyLarge),
              ],
            ),
            Slider(
              value: _perWeek.toDouble(),
              min: 1,
              max: 7,
              divisions: 6,
              semanticFormatterCallback: (v) => context.habitTarget(v.round()),
              onChanged: (v) => setState(() => _perWeek = v.round()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              child: Text(widget.existing == null ? l.addHabit : l.buttonSave),
            ),
          ],
        ),
      ),
    );
  }
}
