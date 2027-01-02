import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../../qibla/presentation/pages/qibla_page.dart';
import '../../../ramadan/presentation/bloc/ramadan_bloc.dart';
import '../../../ramadan/presentation/widgets/ramadan_widgets.dart';
import '../../domain/entities/time_block.dart';
import '../bloc/timeline_bloc.dart';
import '../widgets/timeline_widgets.dart';
import '../widgets/today_header.dart';

/// Today: the sky, what this moment is for, and what comes next.
class TimelineDashboardPage extends StatefulWidget {
  final UserProfile? profile;

  const TimelineDashboardPage({super.key, this.profile});

  @override
  State<TimelineDashboardPage> createState() => _TimelineDashboardPageState();
}

class _TimelineDashboardPageState extends State<TimelineDashboardPage> {
  UserProfile get _profile => widget.profile ?? _placeholderProfile();
  DateTime _now = DateTime.now();
  late DateTime _date = _dayOf(_now);
  bool _showEarlier = false;
  Timer? _clock;

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  bool get _isToday => _date == _dayOf(_now);

  @override
  void initState() {
    super.initState();
    context
        .read<TimelineBloc>()
        .add(TimelineLoadRequested(profile: _profile, date: _date));
    _waitForNextMinute();
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _waitForNextMinute() {
    _clock = Timer(Duration(seconds: 60 - DateTime.now().second), () {
      final wasToday = _isToday;
      setState(() => _now = DateTime.now());
      // Past midnight, a screen left on today moves to the new day.
      if (wasToday && !_isToday) {
        _goTo(_dayOf(_now));
        if (_profile.isRamadanMode) {
          context
              .read<RamadanBloc>()
              .add(RamadanDateChanged(date: _now, userProfile: _profile));
        }
      }
      _waitForNextMinute();
    });
  }

  void _goTo(DateTime day) {
    setState(() {
      _now = DateTime.now();
      _date = _dayOf(day);
      _showEarlier = false;
    });
    context
        .read<TimelineBloc>()
        .add(TimelineDateChanged(profile: _profile, date: _date));
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_now.year - 1, _now.month, _now.day),
      lastDate: DateTime(_now.year + 1, _now.month, _now.day),
    );
    if (picked != null && mounted) _goTo(picked);
  }

  void _generate() => context
      .read<TimelineBloc>()
      .add(TimelineGenerateRequested(profile: _profile, date: _date));

  Future<void> _rebuild() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.l10n.rebuildConfirmTitle),
        content: Text(dialog.l10n.rebuildConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(dialog.l10n.buttonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(dialog.l10n.rebuild),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _generate();
  }

  void _complete(TimeBlock block) {
    HapticFeedback.lightImpact();
    context.read<TimelineBloc>().add(TimelineBlockCompleted(block.id));
  }

  void _reopen(TimeBlock block) =>
      context.read<TimelineBloc>().add(TimelineBlockReopened(block.id));

  Future<void> _open(TimeBlock block) async {
    final action = await showBlockActions(context, block);
    if (!mounted) return;
    switch (action) {
      case BlockAction.done:
        _complete(block);
      case BlockAction.skip:
        context.read<TimelineBloc>().add(TimelineBlockSkipped(block.id));
      case BlockAction.reopen:
        _reopen(block);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final side = width > 720 ? (width - 672) / 2 : 24.0;

    return BlocBuilder<TimelineBloc, TimelineState>(
      builder: (context, state) {
        final times = state.prayerTimes;
        final timesMatch = times != null && _dayOf(times.date) == _date;
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: TodayHeader(
                  date: _date,
                  now: _isToday ? _now : null,
                  times: timesMatch ? times : null,
                  next: _isToday && timesMatch
                      ? state.nextPrayerAfter(_now)
                      : null,
                  sleepHours: _profile.targetSleepHours,
                  topInset: MediaQuery.paddingOf(context).top,
                  onPrevious: () =>
                      _goTo(DateTime(_date.year, _date.month, _date.day - 1)),
                  onNext: () =>
                      _goTo(DateTime(_date.year, _date.month, _date.day + 1)),
                  onPickDay: _pickDay,
                  onToday: () => _goTo(DateTime.now()),
                  onQibla: () => QiblaPage.open(context, _profile,
                      skyTimesOf(timesMatch ? times : null, _date)),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, 32),
                sliver: SliverList.list(children: _content(context, state)),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, TimelineState state) {
    final timeline = state.timeline;
    return switch (state.status) {
      TimelineStatus.loaded when timeline != null =>
        _day(context, state, timeline),
      TimelineStatus.error => [
          TimelineMessage(
            title: context.l10n.dayLoadError,
            body: context.l10n.dayLoadErrorBody,
            action: context.l10n.buttonRetry,
            onAction: () => _goTo(_date),
          ),
        ],
      TimelineStatus.initial => [
          TimelineMessage(
            title: context.l10n.noDayYet,
            body: context.l10n.noDayYetBody,
            action: context.l10n.buildDay,
            onAction: _generate,
          ),
        ],
      _ => const [TimelineSkeleton()],
    };
  }

  List<Widget> _day(
      BuildContext context, TimelineState state, DailyTimeline timeline) {
    final bloc = context.read<TimelineBloc>();
    final blocks = List.of(timeline.blocks)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    TimeBlock? current;
    var earlier = const <TimeBlock>[];
    var ahead = blocks;
    if (_isToday) {
      earlier = [for (final b in blocks) if (!b.endTime.isAfter(_now)) b];
      ahead = [for (final b in blocks) if (b.startTime.isAfter(_now)) b];
      current = blocks
          .where((b) => !b.startTime.isAfter(_now) && b.endTime.isAfter(_now))
          .lastOrNull;
    }

    final lastPrayer = earlier
        .where((b) => b.type == TimeBlockType.prayer && b.linkedPrayer != null)
        .lastOrNull;
    final times = state.prayerTimes;
    final evening =
        _isToday && times != null && _now.isAfter(times.maghrib.time);
    final strip = times == null
        ? null
        : PrayerStrip(
            prayerTimes: times,
            prayerBlocks: timeline.prayerBlocks,
            now: _now,
            onTap: (b) => b.isCompleted ? _reopen(b) : _complete(b),
          );
    final note = evening
        ? DayNote(
            key: const ValueKey('reflection'),
            question: context.l10n.reflectionQuestion,
            savedTitle: context.l10n.reflectionTitle,
            saved: timeline.eveningReflection,
            maxLines: 4,
            onSave: (t) => bloc.add(TimelineEveningReflectionSet(t)),
          )
        : DayNote(
            key: const ValueKey('intention'),
            question: context.l10n.intentionQuestion,
            savedTitle: context.l10n.intentionTitle,
            saved: timeline.morningIntention,
            onSave: (t) => bloc.add(TimelineMorningIntentionSet(t)),
          );

    return [
      if (current != null)
        NowPanel(
          block: current,
          now: _now,
          onDone: () => _complete(current!),
        ),
      if (lastPrayer != null && lastPrayer.isActive)
        MissedPrayerPrompt(
          block: lastPrayer,
          onPrayed: () => _complete(lastPrayer),
        ),
      RamadanModeToggleCard(
        profile: _profile,
        isRamadanMode: _profile.isRamadanMode,
        onToggle: (enabled) => context.read<RamadanBloc>().add(
            RamadanModeToggled(enabled: enabled, userProfile: _profile)),
      ),
      const IftarMiniCountdown(),
      // In the evening the day's prayers and reflection matter more than the
      // little that is left of the schedule.
      if (evening) ...[if (strip != null) strip, note],
      if (evening && ahead.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child:
              Text(context.l10n.upNext, style: context.text.headlineMedium),
        )
      else
        const SizedBox(height: 8),
      for (final b in ahead)
        TimelineRow(key: ValueKey(b.id), block: b, onTap: () => _open(b)),
      if (earlier.isNotEmpty) ...[
        InkWell(
          onTap: () => setState(() => _showEarlier = !_showEarlier),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Row(
              children: [
                Expanded(
                  child: Text(context.l10n.earlierToday,
                      style: context.text.labelLarge),
                ),
                Text(
                  context.digits(context.l10n.blocksCount(earlier.length)),
                  style: context.text.bodyMedium,
                ),
                Icon(_showEarlier ? Icons.expand_less : Icons.expand_more,
                    color: context.colors.muted),
              ],
            ),
          ),
        ),
        if (_showEarlier)
          for (final b in earlier)
            TimelineRow(key: ValueKey(b.id), block: b, onTap: () => _open(b)),
      ],
      if (!evening) ...[if (strip != null) strip, note],
      const SizedBox(height: 16),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: _rebuild,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          icon: const Icon(Icons.refresh, size: 20),
          label: Text(context.l10n.rebuildDay),
        ),
      ),
    ];
  }

  UserProfile _placeholderProfile() {
    return UserProfile(
      name: 'Friend',
      gender: 'male',
      occupationId: 'other',
      occupationLabel: 'Other',
      occupationType: 'office',
      workStartHour: 9,
      workStartMinute: 0,
      workEndHour: 17,
      workEndMinute: 0,
      workDays: const [0, 1, 2, 3, 4],
      latitude: 51.5074,
      longitude: -0.1278,
      city: 'London',
      timezone: 'Europe/London',
      calculationMethod: 'MuslimWorldLeague',
      madhab: 'shafi',
      prayerBufferMinutes: 10,
      fitnessActivityIds: const [],
      gymDays: const [],
      gymDurationMinutes: 60,
      preferredGymTime: 'evening',
      targetSleepHours: 7,
      wakeUpOffsetFromFajrMinutes: -30,
      dailyQuranPagesGoal: 2,
      isRamadanMode: false,
      cycleAwareStreaks: false,
      createdAt: DateTime.now(),
      isOnboardingComplete: true,
    );
  }
}
