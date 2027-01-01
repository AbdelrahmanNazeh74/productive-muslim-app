import 'package:flutter/painting.dart';

/// The moments that shape the sky on one day.
class SkyTimes {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime maghrib;
  final DateTime isha;

  const SkyTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.maghrib,
    required this.isha,
  });

  /// A plain day for when the prayer times are not known yet.
  factory SkyTimes.typical(DateTime day) {
    DateTime at(int h) => DateTime(day.year, day.month, day.day, h);
    return SkyTimes(
      fajr: at(5),
      sunrise: at(6),
      dhuhr: at(12),
      maghrib: at(18),
      isha: at(19),
    );
  }

  /// 0 at sunrise, 1 at sunset; below 0 or above 1 when the sun is down.
  double sunProgress(DateTime t) =>
      t.difference(sunrise).inSeconds / maghrib.difference(sunrise).inSeconds;
}

/// The colours of the sky at one moment. Pure, so it can be tested without a
/// screen.
class SkyLook {
  final Color top;
  final Color middle;
  final Color low;
  final Color farCity;
  final Color nearCity;

  /// 0 to 1. Stars and lit windows fade in together.
  final double night;

  const SkyLook({
    required this.top,
    required this.middle,
    required this.low,
    required this.farCity,
    required this.nearCity,
    this.night = 0,
  });

  static const _night = SkyLook(
    top: Color(0xFF141B45),
    middle: Color(0xFF38377A),
    low: Color(0xFF8A5A8C),
    farCity: Color(0xFF4A3F78),
    nearCity: Color(0xFF2C2A5C),
    night: 1,
  );
  static const _dawn = SkyLook(
    top: Color(0xFF2E3A78),
    middle: Color(0xFF6A5C9C),
    low: Color(0xFFF2A98C),
    farCity: Color(0xFF8A6A94),
    nearCity: Color(0xFF55477E),
    night: 0.35,
  );
  static const _morning = SkyLook(
    top: Color(0xFFA5D2EC),
    middle: Color(0xFFDCEBF0),
    low: Color(0xFFFFDDB0),
    farCity: Color(0xFFDCC4B0),
    nearCity: Color(0xFFB8937A),
  );
  static const _day = SkyLook(
    top: Color(0xFF8CC4E8),
    middle: Color(0xFFCFE6F0),
    low: Color(0xFFFBE3B8),
    farCity: Color(0xFFD9C6A8),
    nearCity: Color(0xFFB99B78),
  );
  static const _golden = SkyLook(
    top: Color(0xFF9CC6DF),
    middle: Color(0xFFF7DDB4),
    low: Color(0xFFFFC07A),
    farCity: Color(0xFFD3A682),
    nearCity: Color(0xFFA2745C),
  );
  static const _sunset = SkyLook(
    top: Color(0xFFF5B98F),
    middle: Color(0xFFF7C79A),
    low: Color(0xFFF08A5D),
    farCity: Color(0xFFB0697A),
    nearCity: Color(0xFF7A4768),
    night: 0.1,
  );
  static const _dusk = SkyLook(
    top: Color(0xFF2B2A66),
    middle: Color(0xFF6B4482),
    low: Color(0xFFE08A7A),
    farCity: Color(0xFF6D4A80),
    nearCity: Color(0xFF3F3264),
    night: 0.6,
  );

  static SkyLook at(DateTime now, SkyTimes t) {
    DateTime between(DateTime a, DateTime b, double f) =>
        a.add(Duration(seconds: (b.difference(a).inSeconds * f).round()));

    final frames = <(DateTime, SkyLook)>[
      (t.fajr, _night),
      (between(t.fajr, t.sunrise, 0.7), _dawn),
      (t.sunrise.add(const Duration(minutes: 15)), _morning),
      (t.dhuhr, _day),
      (between(t.dhuhr, t.maghrib, 0.6), _day),
      (between(t.dhuhr, t.maghrib, 0.88), _golden),
      (t.maghrib, _sunset),
      (between(t.maghrib, t.isha, 0.35), _dusk),
      (t.isha, _night),
    ];
    if (!now.isAfter(frames.first.$1)) return _night;
    for (var i = 1; i < frames.length; i++) {
      final (end, next) = frames[i];
      if (now.isAfter(end)) continue;
      final (start, previous) = frames[i - 1];
      final span = end.difference(start).inSeconds;
      if (span <= 0) return next;
      return _mix(previous, next, now.difference(start).inSeconds / span);
    }
    return _night;
  }

  static SkyLook _mix(SkyLook a, SkyLook b, double t) => SkyLook(
        top: Color.lerp(a.top, b.top, t)!,
        middle: Color.lerp(a.middle, b.middle, t)!,
        low: Color.lerp(a.low, b.low, t)!,
        farCity: Color.lerp(a.farCity, b.farCity, t)!,
        nearCity: Color.lerp(a.nearCity, b.nearCity, t)!,
        night: a.night + (b.night - a.night) * t,
      );

  static const darkInk = Color(0xFF0E1C2C);
  static const lightInk = Color(0xFFFFFFFF);

  /// Whichever ink reads better over the part of the sky behind the headline.
  bool get prefersDarkInk =>
      _worstContrast(darkInk) >= _worstContrast(lightInk);

  Color get ink => prefersDarkInk ? darkInk : lightInk;

  /// Lowest contrast of [ink] across the headline area.
  double get inkContrast => _worstContrast(ink);

  double _worstContrast(Color ink) {
    final headlineEnd = Color.lerp(top, middle, 0.6)!;
    final a = contrast(ink, top);
    final b = contrast(ink, headlineEnd);
    return a < b ? a : b;
  }

  static double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }
}
