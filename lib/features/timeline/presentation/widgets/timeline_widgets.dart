import 'package:flutter/material.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/prayer_arch.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../domain/entities/time_block.dart';

/// The dark panel under the sky: what this moment is for.
class NowPanel extends StatelessWidget {
  final TimeBlock block;
  final DateTime now;
  final VoidCallback onDone;

  const NowPanel({
    super.key,
    required this.block,
    required this.now,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = block.endTime.difference(block.startTime).inSeconds;
    final passed = now.difference(block.startTime).inSeconds;
    final left = (block.endTime.difference(now).inSeconds / 60).ceil();
    final note = left <= 60
        ? context.l10n.nowLeft(context.l10n.minutesLeft(left))
        : context.l10n.nowUntil(context.time(block.endTime));

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.panel,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.digits(note),
                  style: context.text.labelSmall
                      .copyWith(color: c.onPanelMuted, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  context.blockTitle(block),
                  style:
                      context.text.headlineMedium.copyWith(color: c.onPanel),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: total <= 0 ? 0 : (passed / total).clamp(0.0, 1.0),
                    minHeight: 4,
                    color: c.accent,
                    backgroundColor: c.onPanel.withValues(alpha: 0.18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (block.isCompleted)
            PrayerArch(done: true, color: c.accent, width: 36)
          else
            FilledButton(
              onPressed: onDone,
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.onAccent,
                minimumSize: const Size(72, 48),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md)),
                textStyle: context.text.titleMedium,
              ),
              child: Text(context.l10n.buttonDone),
            ),
        ],
      ),
    );
  }
}

/// One line for the last prayer that came in and is not marked yet.
class MissedPrayerPrompt extends StatelessWidget {
  final TimeBlock block;
  final VoidCallback onPrayed;

  const MissedPrayerPrompt({
    super.key,
    required this.block,
    required this.onPrayed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                context.l10n.didYouPray(context.prayer(block.linkedPrayer!)),
                style: context.text.bodyLarge.copyWith(fontSize: 15),
              ),
            ),
          ),
          TextButton(
            onPressed: onPrayed,
            child: Text(context.l10n.yesPrayed),
          ),
        ],
      ),
    );
  }
}

/// The five prayers of the day. Tap one to mark it.
class PrayerStrip extends StatelessWidget {
  final DailyPrayerTimes prayerTimes;
  final List<TimeBlock> prayerBlocks;
  final ValueChanged<TimeBlock> onTap;
  final DateTime now;

  const PrayerStrip({
    super.key,
    required this.prayerTimes,
    required this.prayerBlocks,
    required this.onTap,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    final done = prayerBlocks.where((b) => b.isCompleted).length;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(context.l10n.todaysPrayers,
                      style: context.text.headlineMedium),
                ),
              ),
              Text(context.digits(context.l10n.prayersOf5('$done')),
                  style: context.text.bodyMedium),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final prayer in prayerTimes.ordered)
                Expanded(child: _prayer(context, prayer)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _prayer(BuildContext context, PrayerTime prayer) {
    final block = prayerBlocks
        .where((b) => b.linkedPrayer == prayer.name)
        .firstOrNull;
    final done = block?.isCompleted ?? false;
    final name = context.prayer(prayer.name);
    // A prayer can be marked once its time has come in.
    final canTap = block != null && (done || !prayer.time.isAfter(now));
    return Semantics(
      button: canTap,
      checked: done,
      onTap: canTap ? () => onTap(block) : null,
      label: '$name ${context.time(prayer.time)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: canTap ? () => onTap(block) : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              PrayerArch(done: done, width: 40),
              const SizedBox(height: 6),
              FittedBox(
                child: Text(name,
                    style: context.text.labelSmall
                        .weight(FontWeight.w600)
                        .copyWith(color: context.colors.ink)),
              ),
              Text(context.shortTime(prayer.time),
                  style: context.text.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of the day. Tapping it opens what can be done with it.
class TimelineRow extends StatelessWidget {
  final TimeBlock block;
  final VoidCallback? onTap;

  const TimelineRow({super.key, required this.block, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isPrayer = block.type == TimeBlockType.prayer;
    final quiet = block.isCompleted || block.isSkipped;
    final title = context.blockTitle(block);
    final subtitle = block.isSkipped
        ? context.l10n.blockSkipped
        : block.isCompleted
            ? context.l10n.habitCompleted
            : context.blockSubtitle(block);

    return Semantics(
      button: onTap != null,
      label: [
        title,
        context.time(block.startTime),
        context.duration(block.durationMinutes),
        if (subtitle != null) subtitle,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration:
              BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 50),
                child: Text(
                  context.shortTime(block.startTime),
                  style: context.text.bodyMedium.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(
                width: 34,
                child: Center(
                  child: isPrayer || block.isCompleted
                      ? PrayerArch(
                          done: block.isCompleted,
                          width: 18,
                          color: c.ink,
                          tickColor: c.ground,
                        )
                      : Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: block.isSkipped ? c.line : c.sky,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.bodyLarge
                          .weight(isPrayer ? FontWeight.w600 : FontWeight.w500)
                          .copyWith(
                            fontSize: 15,
                            height: 1.35,
                            color: quiet ? c.muted : c.ink,
                            decoration: block.isSkipped
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                    if (subtitle != null)
                      Text(subtitle,
                          style:
                              context.text.bodyMedium.copyWith(fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                context.duration(block.durationMinutes),
                style: context.text.bodyMedium.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum BlockAction { done, skip, reopen }

/// Done, skip or undo for one block.
Future<BlockAction?> showBlockActions(BuildContext context, TimeBlock block) {
  final open = !block.isCompleted && !block.isSkipped;
  // A prayer is never offered as something to skip.
  final isPrayer = block.type == TimeBlockType.prayer;
  final canSkip = open && !isPrayer;
  final tooEarly = isPrayer && block.startTime.isAfter(DateTime.now());
  return showModalBottomSheet<BlockAction>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sheet.blockTitle(block), style: sheet.text.displayMedium),
            const SizedBox(height: 4),
            Text(
              '${sheet.time(block.startTime)} – ${sheet.time(block.endTime)}',
              style: sheet.text.bodyLarge.copyWith(color: sheet.colors.muted),
            ),
            if (sheet.blockSubtitle(block) case final note?) ...[
              const SizedBox(height: 12),
              Text(note, style: sheet.text.bodyLarge),
            ],
            const SizedBox(height: 24),
            if (open && !tooEarly)
              ElevatedButton(
                onPressed: () => Navigator.pop(sheet, BlockAction.done),
                child: Text(sheet.l10n.markDone),
              )
            else if (!open)
              OutlinedButton(
                onPressed: () => Navigator.pop(sheet, BlockAction.reopen),
                child: Text(sheet.l10n.markNotDone),
              ),
            if (canSkip)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheet, BlockAction.skip),
                  child: Text(sheet.l10n.skipForToday),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// A short note the person writes to themselves: the morning's intention or
/// the evening's reflection.
class DayNote extends StatefulWidget {
  final String question;
  final String savedTitle;
  final String? saved;
  final ValueChanged<String> onSave;
  final int maxLines;

  const DayNote({
    super.key,
    required this.question,
    required this.savedTitle,
    required this.saved,
    required this.onSave,
    this.maxLines = 2,
  });

  @override
  State<DayNote> createState() => _DayNoteState();
}

class _DayNoteState extends State<DayNote> {
  late final _controller = TextEditingController(text: widget.saved ?? '');
  late bool _editing = (widget.saved ?? '').isEmpty;

  @override
  void didUpdateWidget(DayNote old) {
    super.didUpdateWidget(old);
    if (old.saved != widget.saved) {
      _controller.text = widget.saved ?? '';
      _editing = (widget.saved ?? '').isEmpty;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    widget.onSave(text);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _editing ? widget.question : widget.savedTitle,
                  style: context.text.titleMedium,
                ),
              ),
              if (!_editing)
                TextButton(
                  onPressed: () => setState(() => _editing = true),
                  child: Text(context.l10n.edit),
                ),
            ],
          ),
          if (_editing) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: widget.maxLines,
              maxLength: 280,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              style: context.text.bodyLarge,
              decoration: InputDecoration(
                hintText: context.l10n.intentionHint,
                counterText: '',
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (context, value, _) => value.text.trim().isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          onPressed: _save,
                          tooltip: context.l10n.buttonSave,
                          icon: Icon(Icons.check, color: c.ink),
                        ),
                ),
              ),
            ),
          ] else
            Text(_controller.text, style: context.text.bodyLarge),
        ],
      ),
    );
  }
}

/// Empty and error states share one calm layout with one way forward.
class TimelineMessage extends StatelessWidget {
  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;

  const TimelineMessage({
    super.key,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.headlineMedium),
            const SizedBox(height: 6),
            Text(body, style: context.text.bodyLarge),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      );
}

/// Placeholder lines while the day is being built.
class TimelineSkeleton extends StatelessWidget {
  const TimelineSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(6),
          ),
        );
    return Semantics(
      label: context.l10n.buildingDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 92,
            decoration: BoxDecoration(
              color: c.soft,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
          for (final width in const [150.0, 96.0, 180.0, 120.0])
            SizedBox(
              height: 60,
              child: Row(children: [
                bar(36, 12),
                const SizedBox(width: 52),
                bar(width, 14),
              ]),
            ),
        ],
      ),
    );
  }
}
