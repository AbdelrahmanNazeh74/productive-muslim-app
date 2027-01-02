import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/sky/sky_look.dart';
import '../../../../shared/sky/sky_painter.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../../ramadan/domain/usecases/hijri_converter.dart';

SkyTimes skyTimesOf(DailyPrayerTimes? times, DateTime day) => times == null
    ? SkyTimes.typical(day)
    : SkyTimes(
        fajr: times.fajr.time,
        sunrise: times.sunrise.time,
        dhuhr: times.dhuhr.time,
        maghrib: times.maghrib.time,
        isha: times.isha.time,
      );

/// The sky at the top of the Today screen. It folds into a slim bar with the
/// next prayer when the list is scrolled.
class TodayHeader extends SliverPersistentHeaderDelegate {
  final DateTime date;

  /// The moment to show; null when [date] is not today.
  final DateTime? now;
  final DailyPrayerTimes? times;

  /// The prayer the headline talks about, with its time.
  final PrayerTime? next;
  final int sleepHours;
  final double topInset;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPickDay;
  final VoidCallback onToday;
  final VoidCallback onQibla;

  const TodayHeader({
    required this.date,
    required this.now,
    required this.times,
    required this.next,
    required this.sleepHours,
    required this.topInset,
    required this.onPrevious,
    required this.onNext,
    required this.onPickDay,
    required this.onToday,
    required this.onQibla,
  });

  static const _bar = 56.0;
  static const _sky = 386.0;

  @override
  double get minExtent => topInset + _bar;

  @override
  double get maxExtent => topInset + _sky;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final folded = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final skyTimes = skyTimesOf(times, date);
    // Another day is drawn at noon, with the whole path ahead.
    final moment = now ?? skyTimes.dhuhr;
    final look = SkyLook.at(moment, skyTimes);
    final c = context.colors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (folded > 0.9
              ? Theme.of(context).brightness == Brightness.light
              : look.prefersDarkInk)
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          ColoredBox(color: c.ground),
          // The sky keeps its size and slides up behind the bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: maxExtent,
            child: ExcludeSemantics(
              excluding: folded > 0.6,
              child: _Sky(
                look: look,
                sun: now == null ? 0 : skyTimes.sunProgress(moment),
                times: times,
                skyTimes: skyTimes,
                showPath: now == null ||
                    (moment.isAfter(skyTimes.fajr) &&
                        moment.isBefore(
                            skyTimes.maghrib.add(const Duration(minutes: 15)))),
                moonDay: const HijriConverter().toHijri(date).day,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: topInset - shrinkOffset * 0.5,
            child: IgnorePointer(
              ignoring: folded > 0.3,
              child: ExcludeSemantics(
                excluding: folded > 0.6,
                child: Opacity(
                  opacity: (1 - folded * 2.2).clamp(0.0, 1.0),
                  child: _Headline(header: this, look: look),
                ),
              ),
            ),
          ),
          if (folded > 0.6)
            Opacity(
              opacity: ((folded - 0.6) / 0.4).clamp(0.0, 1.0),
              child: Container(
                padding: EdgeInsets.only(top: topInset, left: 24, right: 24),
                decoration: BoxDecoration(
                  color: c.ground,
                  border: Border(bottom: BorderSide(color: c.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _title(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (now != null && next != null)
                      Text(
                        context.countdown(next!.time.difference(now!)),
                        style: context.text.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _title(BuildContext context) => now != null && next != null
      ? context.l10n
          .prayerAt(context.prayer(next!.name), context.time(next!.time))
      : context.longDate(date);

  @override
  bool shouldRebuild(TodayHeader old) =>
      old.date != date ||
      old.now != now ||
      old.times != times ||
      old.next != next ||
      old.topInset != topInset ||
      old.sleepHours != sleepHours;
}

class _Headline extends StatelessWidget {
  final TodayHeader header;
  final SkyLook look;
  const _Headline({required this.header, required this.look});

  @override
  Widget build(BuildContext context) {
    final ink = look.ink;
    final text = context.text;
    final now = header.now;
    final next = header.next;
    final hijri = const HijriConverter().toHijri(header.date);
    final small = text.labelLarge.weight(FontWeight.w500).copyWith(color: ink);

    String? line;
    if (now != null && next != null) {
      final afterIsha = header.times != null &&
          now.isAfter(header.times!.isha.time) &&
          next.name == PrayerName.fajr;
      line = afterIsha
          ? context.digits(context.l10n.sleepBy(
              context.time(
                  next.time.subtract(Duration(hours: header.sleepHours))),
              header.sleepHours))
          : context.countdown(next.time.difference(now));
    }

    // Very large text would push the headline over the city.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Transform.translate(
                    offset: Offset(context.isArabic ? 14 : -14, 0),
                    child: _Arrow(
                      icon: Icons.chevron_left,
                      label: context.l10n.previousDay,
                      color: ink,
                      onTap: header.onPrevious,
                    ),
                  ),
                  Expanded(
                    child: Transform.translate(
                      offset: Offset(context.isArabic ? 14 : -14, 0),
                      child: Row(
                        children: [
                          Flexible(
                            child: Semantics(
                              button: true,
                              label:
                                  '${context.longDate(header.date)}. ${context.l10n.pickDay}',
                              excludeSemantics: true,
                              child: InkWell(
                                onTap: header.onPickDay,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                child: SizedBox(
                                  height: 48,
                                  child: Align(
                                    alignment:
                                        AlignmentDirectional.centerStart,
                                    widthFactor: 1,
                                    child: Text(
                                      context.longDate(header.date),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: small.weight(FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _Arrow(
                            icon: Icons.chevron_right,
                            label: context.l10n.nextDay,
                            color: ink,
                            onTap: header.onNext,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (DisplayPrefs.of(context).showHijri)
                    Text(context.hijriDate(hijri), style: small),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Semantics(
              header: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  header._title(context),
                  maxLines: 1,
                  style: text.displayLarge.copyWith(
                    color: ink,
                    letterSpacing: context.isArabic ? 0 : -1,
                  ),
                ),
              ),
            ),
            if (now != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(line ?? '',
                        style:
                            text.bodyLarge.copyWith(color: ink, fontSize: 18)),
                  ),
                  TextButton.icon(
                    onPressed: header.onQibla,
                    style: TextButton.styleFrom(
                      foregroundColor: ink,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      textStyle: text.titleMedium,
                    ),
                    icon: const Icon(Icons.explore_outlined, size: 22),
                    label: Text(context.l10n.qibla),
                  ),
                ],
              ),
            if (now == null)
              TextButton(
                onPressed: header.onToday,
                style: TextButton.styleFrom(
                  foregroundColor: ink,
                  padding: EdgeInsets.zero,
                  textStyle: text.titleMedium,
                ),
                child: Text(
                  context.l10n.backToToday,
                  style: const TextStyle(decoration: TextDecoration.underline),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Arrow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        tooltip: label,
        color: color,
        iconSize: 22,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        icon: Icon(icon),
      );
}

/// Lets the sun climb to its place the first time the screen opens.
class _Sky extends StatelessWidget {
  final SkyLook look;
  final double sun;
  final DailyPrayerTimes? times;
  final SkyTimes skyTimes;
  final bool showPath;
  final int moonDay;

  const _Sky({
    required this.look,
    required this.sun,
    required this.times,
    required this.skyTimes,
    required this.showPath,
    required this.moonDay,
  });

  @override
  Widget build(BuildContext context) {
    final t = times;
    final marks = t == null
        ? const <SkyMark>[]
        : [
            for (final p in [t.dhuhr, t.asr, t.maghrib])
              SkyMark(
                progress: skyTimes.sunProgress(p.time),
                name: context.prayer(p.name),
                time: context.shortTime(p.time),
              ),
          ];
    final label = t == null
        ? ''
        : context.l10n.skySemantics(t.ordered
            .map((p) => '${context.prayer(p.name)} ${context.time(p.time)}')
            .join(', '));
    final still = MediaQuery.disableAnimationsOf(context);
    final target = sun.clamp(-0.12, 1.12);

    return Semantics(
      label: label,
      image: true,
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? target : 0, end: target),
          duration: still ? Duration.zero : const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, value, __) => CustomPaint(
            size: Size.infinite,
            painter: SkyPainter(
              look: look,
              sun: value,
              showPath: showPath,
              marks: marks,
              moonDay: moonDay,
              ground: context.colors.ground,
              rtl: Directionality.of(context) == TextDirection.rtl,
              labelStyle: context.text.labelSmall
                  .weight(FontWeight.w600)
                  .copyWith(height: 1.25),
            ),
          ),
        ),
      ),
    );
  }
}
