import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../timeline/presentation/widgets/timeline_widgets.dart';
import '../../domain/entities/analytics_entities.dart';
import '../bloc/analytics_bloc.dart';
import '../widgets/analytics_widgets.dart';

/// Insights: how the prayers went, which one needs care, then the habits.
class AnalyticsDashboardPage extends StatefulWidget {
  const AnalyticsDashboardPage({super.key});

  @override
  State<AnalyticsDashboardPage> createState() => _AnalyticsDashboardPageState();
}

class _AnalyticsDashboardPageState extends State<AnalyticsDashboardPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load([AnalyticsPeriod period = AnalyticsPeriod.week]) =>
      context.read<AnalyticsBloc>().add(AnalyticsLoadRequested(period));

  String _headline(BuildContext context, List<PrayerReview> reviews) {
    final l = context.l10n;
    final done = reviews.fold(0, (sum, r) => sum + r.done);
    final total = reviews.fold(0, (sum, r) => sum + r.total);
    if (total == 0) return l.insightsNone;
    if (done == total) return context.digits(l.insightsAll('$total'));
    final care = prayerNeedingCare(reviews);
    return context.digits(care == null
        ? l.insightsOf('$done', '$total')
        : l.insightsCare('$done', '$total', context.prayer(care.prayer)));
  }

  /// "Fajr was missed on Tuesday and Thursday."
  String? _missedLine(
      BuildContext context, List<PrayerReview> reviews, DateTime end) {
    final care = prayerNeedingCare(reviews);
    if (care == null || care.days.length > 7) return null;
    final names = DateFormat('EEEE', context.l10n.localeName);
    return context.l10n.insightsMissedOn(
      context.prayer(care.prayer),
      context.joined([
        for (final (i, prayed) in care.days.indexed)
          if (prayed == false)
            names.format(DateTime(
                end.year, end.month, end.day - care.days.length + 1 + i)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalyticsBloc, AnalyticsState>(
      builder: (context, state) {
        final l = context.l10n;
        final snapshot = state.snapshot;
        final reviews =
            snapshot == null ? <PrayerReview>[] : PrayerReview.of(snapshot.prayers);
        final end = snapshot?.prayers.periodEnd ?? DateTime.now();
        final missed = _missedLine(context, reviews, end);

        return TintedPage(
          tint: context.colors.sunTint,
          eyebrow: snapshot == null
              ? context.longDate(DateTime.now())
              : '${context.shortDate(snapshot.prayers.periodStart)} – '
                  '${context.shortDate(end)}',
          trailing: PopupMenuButton<AnalyticsPeriod>(
            initialValue: state.period,
            onSelected: _load,
            itemBuilder: (_) => [
              for (final period in AnalyticsPeriod.values)
                PopupMenuItem(value: period, child: Text(_period(context, period))),
            ],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_period(context, state.period),
                      style: context.text.labelLarge),
                  Icon(Icons.expand_more,
                      size: 20, color: context.colors.ink),
                ],
              ),
            ),
          ),
          headline: snapshot == null ? l.navInsights : _headline(context, reviews),
          headerChild: reviews.isEmpty
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PrayerGrid(reviews: reviews, end: end),
                    if (missed != null) ...[
                      const SizedBox(height: 12),
                      Text(missed,
                          style: context.text.bodyLarge.copyWith(fontSize: 15)),
                    ],
                  ],
                ),
          children: snapshot == null
              ? [
                  if (state.status == AnalyticsStatus.error)
                    TimelineMessage(
                      title: l.insightsError,
                      body: l.errorTryAgainBody,
                      action: l.buttonRetry,
                      onAction: _load,
                    )
                  else
                    const TimelineSkeleton(),
                ]
              : _details(context, state, snapshot),
        );
      },
    );
  }

  String _period(BuildContext context, AnalyticsPeriod period) =>
      switch (period) {
        AnalyticsPeriod.week => context.l10n.periodWeek,
        AnalyticsPeriod.month => context.l10n.periodMonth,
        AnalyticsPeriod.quarter => context.l10n.periodQuarter,
      };

  List<Widget> _details(
      BuildContext context, AnalyticsState state, AnalyticsSnapshot snapshot) {
    final l = context.l10n;
    final stats = List.of(snapshot.habits.habitStats)
      ..sort((a, b) => b.completionRate.compareTo(a.completionRate));
    final heatmap = state.currentHeatmap ?? snapshot.heatmap;
    return [
      SectionTitle(l.insightsHabits),
      const SizedBox(height: 4),
      if (stats.isEmpty)
        Text(l.insightsNoHabits, style: context.text.bodyLarge),
      for (final stat in stats)
        HabitShare(key: ValueKey(stat.habitId), stat: stat),
      if (snapshot.weeklyScores.points.isNotEmpty) ...[
        const SizedBox(height: 32),
        SectionTitle(l.insightsScore),
        const SizedBox(height: 4),
        Text(l.insightsScoreNote, style: context.text.bodyMedium),
        const SizedBox(height: 16),
        WeeklyScoreBars(series: snapshot.weeklyScores),
      ],
      const SizedBox(height: 32),
      _monthBar(context, heatmap),
      Text(l.insightsCalendarNote, style: context.text.bodyMedium),
      const SizedBox(height: 16),
      MonthCalendar(month: heatmap),
    ];
  }

  Widget _monthBar(BuildContext context, MonthlyHeatmap month) {
    final l = context.l10n;
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    void go(int by) {
      final target = DateTime(month.year, month.month + by);
      context.read<AnalyticsBloc>().add(AnalyticsHeatmapMonthChanged(
          year: target.year, month: target.month));
    }

    return SectionTitle(
      context.digits(DateFormat('MMMM y', l.localeName)
          .format(DateTime(month.year, month.month))),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => go(-1),
            tooltip: l.previousMonth,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            onPressed: isCurrent ? null : () => go(1),
            tooltip: l.nextMonth,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
