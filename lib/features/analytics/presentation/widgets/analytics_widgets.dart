import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../../shared/widgets/prayer_arch.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../domain/entities/analytics_entities.dart';

/// How each prayer went, without counting today's prayers that can still be
/// prayed or the days before the app was in use.
class PrayerReview {
  final PrayerName prayer;

  /// Oldest first, ending today. Null where there was nothing to keep.
  final List<bool?> days;

  const PrayerReview(this.prayer, this.days);

  static List<PrayerReview> of(PrayerAnalytics analytics) => [
        for (final name in PrayerName.values)
          for (final stat in analytics.byPrayer)
            if (stat.prayerName == name.name && stat.days.isNotEmpty)
              PrayerReview(name, [
                ...stat.days.take(stat.days.length - 1),
                if (stat.days.last == true) true else null,
              ]),
      ];

  int get done => days.where((d) => d == true).length;
  int get missed => days.where((d) => d == false).length;
  int get total => done + missed;
}

/// The prayer missed most, when one stands out.
PrayerReview? prayerNeedingCare(List<PrayerReview> reviews) {
  final missed = reviews.where((r) => r.missed > 0).toList()
    ..sort((a, b) => b.missed.compareTo(a.missed));
  if (missed.isEmpty) return null;
  if (missed.length > 1 && missed[0].missed == missed[1].missed) return null;
  return missed.first;
}

/// Prayers down the side, days across. A week is drawn as arches; longer
/// periods as bars.
class PrayerGrid extends StatelessWidget {
  final List<PrayerReview> reviews;
  final DateTime end;

  const PrayerGrid({super.key, required this.reviews, required this.end});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) return const SizedBox.shrink();
    final count = reviews.first.days.length;
    final isWeek = count <= 7;
    final c = context.colors;
    final small = context.text.labelSmall.copyWith(color: c.muted);
    // Names share one width, so the days line up.
    final nameWidth = MediaQuery.textScalerOf(context).scale(66);

    return Column(
      children: [
        if (isWeek)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: nameWidth, bottom: 6),
              child: Row(
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: Text(
                        DateFormat('EEEEE', context.l10n.localeName).format(
                            DateTime(end.year, end.month,
                                end.day - count + 1 + i)),
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                    ),
                ],
              ),
            ),
          ),
        for (final review in reviews)
          Semantics(
            label: context.digits(context.l10n.insightsPrayerDays(
                context.prayer(review.prayer),
                '${review.done}',
                '${review.total}')),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: nameWidth,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        context.prayer(review.prayer),
                        style: context.text.labelLarge,
                      ),
                    ),
                  ),
                  if (isWeek)
                    for (final day in review.days)
                      Expanded(
                        child: Center(
                          child: PrayerArch(
                            done: day ?? false,
                            missed: day == false,
                            showTick: false,
                            width: 24,
                            outline: c.ink.withValues(alpha: 0.28),
                          ),
                        ),
                      )
                  else ...[
                    Expanded(child: _Bars(days: review.days)),
                    SizedBox(
                      width: 52,
                      child: Text(
                        context.digits('${review.done}/${review.total}'),
                        textAlign: TextAlign.end,
                        style: small,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A month as one bar a day; longer periods as one bar a week.
class _Bars extends StatelessWidget {
  final List<bool?> days;
  const _Bars({required this.days});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = days.length > 31 ? 7 : 1;
    final shares = <double?>[];
    for (var end = days.length; end > 0; end -= size) {
      final part = days.sublist(end - size < 0 ? 0 : end - size, end);
      final counted = part.whereType<bool>();
      shares.insert(
          0,
          counted.isEmpty
              ? null
              : counted.where((d) => d).length / counted.length);
    }
    return SizedBox(
      height: 32,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final share in shares)
            Expanded(
              child: Container(
                margin: EdgeInsetsDirectional.only(end: size == 1 ? 2 : 4),
                height: share == null ? 3 : 5 + share * 27,
                decoration: BoxDecoration(
                  color: share == null
                      ? c.ink.withValues(alpha: 0.18)
                      : share == 0
                          ? c.error
                          : c.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One habit over the period: how many of the planned days were kept.
class HabitShare extends StatelessWidget {
  final HabitStat stat;
  const HabitShare({super.key, required this.stat});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = context.habitName(stat.name);
    final count = context.digits(
        context.l10n.prayersOfTotal('${stat.completedDays}', '${stat.targetDays}'));
    return Semantics(
      label: '$name, $count',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: context.text.labelLarge)),
                const SizedBox(width: 12),
                Text(count, style: context.text.bodyMedium),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: stat.completionRate,
                minHeight: 8,
                color: c.sky,
                backgroundColor: c.soft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The weekly score, one bar a week with its number on top.
class WeeklyScoreBars extends StatelessWidget {
  final WeeklyScoreSeries series;
  const WeeklyScoreBars({super.key, required this.series});

  static const _height = 96.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final points = series.points;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, point) in points.indexed)
            // A lone week does not stretch across the page.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 56),
              child: SizedBox(
                width: (MediaQuery.sizeOf(context).width -
                        2 * pageSide(context)) /
                    (points.length < 6 ? 6 : points.length),
                child: Semantics(
                  label: '${context.shortDate(point.weekStart)}: '
                      '${context.digits(point.totalScore)}',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.digits(point.totalScore),
                            style: context.text.labelSmall
                                .weight(FontWeight.w600)
                                .copyWith(color: c.ink)),
                        const SizedBox(height: 4),
                        Container(
                          height: 4 + _height * point.totalScore / 100,
                          decoration: BoxDecoration(
                            color: i == points.length - 1 ? c.primary : c.sky,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          child: Text(context.shortDate(point.weekStart),
                              style: context.text.labelSmall),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A month where every day is an arch, filled as far as the day went.
class MonthCalendar extends StatelessWidget {
  final MonthlyHeatmap month;
  const MonthCalendar({super.key, required this.month});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = context.l10n.localeName;
    // 0 is Sunday here and 7 in DateTime.
    final firstWeekday =
        MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final first = DateTime(month.year, month.month);
    final blanks = (first.weekday % 7 - firstWeekday) % 7;
    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        ExcludeSemantics(
          child: Text(
            // 4 January 2026 was a Sunday.
            DateFormat('EEEEE', locale)
                .format(DateTime(2026, 1, 4 + firstWeekday + i)),
            textAlign: TextAlign.center,
            style: context.text.labelSmall,
          ),
        ),
      for (var i = 0; i < blanks; i++) const SizedBox(),
      for (final day in month.days)
        Semantics(
          label: day.hasPassed
              ? context.digits(context.l10n.insightsDayLabel(
                  context.shortDate(day.date), '${(day.score * 100).round()}'))
              : context.shortDate(day.date),
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                PrayerArch(
                  level: day.score,
                  width: 26,
                  color: c.sky,
                  outline: day.hasPassed ? c.hint : c.line,
                ),
                const SizedBox(height: 2),
                Text(
                  context.digits(day.date.day),
                  style: context.text.labelSmall.copyWith(
                      color: day.hasPassed ? c.muted : c.hint),
                ),
              ],
            ),
          ),
        ),
    ];
    return Table(
      children: [
        for (var i = 0; i < cells.length; i += 7)
          TableRow(children: [
            for (var j = i; j < i + 7; j++)
              j < cells.length ? cells[j] : const SizedBox(),
          ]),
      ],
    );
  }
}
