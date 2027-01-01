import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../../timeline/presentation/bloc/timeline_bloc.dart';
import '../../../timeline/presentation/widgets/timeline_widgets.dart';
import '../../domain/entities/ramadan_entities.dart';
import '../bloc/ramadan_bloc.dart';
import 'ramadan_settings_page.dart';

/// Ramadan: how long until iftar or suhoor, then the day built around both.
class RamadanDashboardPage extends StatefulWidget {
  final UserProfile profile;

  const RamadanDashboardPage({super.key, required this.profile});

  @override
  State<RamadanDashboardPage> createState() => _RamadanDashboardPageState();
}

class _RamadanDashboardPageState extends State<RamadanDashboardPage> {
  DateTime _now = DateTime.now();
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    if (context.read<RamadanBloc>().state.timeline == null) _load();
    _waitForNextMinute();
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _load() =>
      context.read<RamadanBloc>().add(RamadanInitialised(widget.profile));

  void _waitForNextMinute() {
    _clock = Timer(Duration(seconds: 60 - DateTime.now().second), () {
      final before = _now;
      setState(() => _now = DateTime.now());
      if (before.day != _now.day) {
        context.read<RamadanBloc>().add(RamadanDateChanged(
            date: _now, userProfile: widget.profile));
      }
      _waitForNextMinute();
    });
  }

  String _headline(BuildContext context, RamadanDayContext? day) {
    final l = context.l10n;
    if (day == null) return l.tabRamadan;
    final times = day.times;
    if (_now.isBefore(times.suhoorEnd)) {
      return l.ramSuhoorEnds(
          context.countdown(times.suhoorEnd.difference(_now)));
    }
    if (_now.isBefore(times.iftarTime)) {
      return l.ramIftarIn(context.countdown(times.iftarTime.difference(_now)));
    }
    return l.ramFastDone;
  }

  void _openSettings() => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<RamadanBloc>(),
            child: RamadanSettingsPage(profile: widget.profile),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BlocBuilder<RamadanBloc, RamadanState>(
      builder: (context, state) {
        final hijri = state.todayHijri;
        final day = state.dayContext;
        return TintedPage(
          tint: c.panel,
          onTint: c.onPanel,
          eyebrow: hijri == null
              ? context.longDate(_now)
              : context.hijriDate(hijri),
          trailing: IconButton(
            onPressed: _openSettings,
            tooltip: context.l10n.ramSettings,
            color: c.onPanel,
            icon: const Icon(Icons.tune),
          ),
          headline: _headline(context, day),
          headerChild: day == null ? null : _FastLine(day: day, now: _now),
          children: _content(context, state),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, RamadanState state) {
    final l = context.l10n;
    final timeline = state.timeline;
    if (timeline == null) {
      return [
        if (state.status == RamadanStatus.error)
          TimelineMessage(
            title: l.dayLoadError,
            body: l.dayLoadErrorBody,
            action: l.buttonRetry,
            onAction: _load,
          )
        else
          Semantics(
              label: l.ramBuilding, child: const TimelineSkeleton()),
      ];
    }
    final blocks = List.of(timeline.blocks)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return [
      // Prayers are kept in one place: the day on the Today tab.
      BlocBuilder<TimelineBloc, TimelineState>(
        builder: (context, today) {
          final times = today.prayerTimes;
          final day = today.timeline;
          if (times == null ||
              day == null ||
              !DateUtils.isSameDay(times.date, _now)) {
            return const SizedBox.shrink();
          }
          return Transform.translate(
            offset: const Offset(0, -24),
            child: PrayerStrip(
              prayerTimes: times,
              prayerBlocks: day.prayerBlocks,
              now: _now,
              onTap: (b) => context.read<TimelineBloc>().add(b.isCompleted
                  ? TimelineBlockReopened(b.id)
                  : TimelineBlockCompleted(b.id)),
            ),
          );
        },
      ),
      for (final block in blocks)
        if (block.endTime.isAfter(_now))
          TimelineRow(key: ValueKey(block.id), block: block),
    ];
  }
}

/// The fast as one line from suhoor to iftar, with the night's times below.
class _FastLine extends StatelessWidget {
  final RamadanDayContext day;
  final DateTime now;
  const _FastLine({required this.day, required this.now});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final times = day.times;
    final total = times.iftarTime.difference(times.suhoorEnd);
    final passed = now.difference(times.suhoorEnd);
    final small = context.text.labelSmall.copyWith(color: c.onPanelMuted);

    Widget time(String label, DateTime at, CrossAxisAlignment align) => Column(
          crossAxisAlignment: align,
          children: [
            Text(label, style: small),
            Text(context.time(at),
                style: context.text.titleMedium.copyWith(color: c.onPanel)),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (passed.inSeconds / total.inSeconds).clamp(0.0, 1.0),
            minHeight: 6,
            color: c.accent,
            backgroundColor: c.onPanel.withValues(alpha: 0.2),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            time(l.ramSuhoorEnd, times.suhoorEnd, CrossAxisAlignment.start),
            time(l.iftar, times.iftarTime, CrossAxisAlignment.center),
            time(l.tarawih, times.tarawihStart, CrossAxisAlignment.end),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          [
            l.ramFastLength(context.duration(total.inMinutes)),
            if (day.isLastTenNights)
              day.isOddNight ? l.ramLastTenOdd : l.ramLastTen,
          ].join(context.isArabic ? '، ' : ', '),
          style: small.copyWith(fontSize: 13),
        ),
      ],
    );
  }
}
