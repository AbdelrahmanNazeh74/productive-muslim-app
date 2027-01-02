import 'dart:math';

import 'package:adhan/adhan.dart' as adhan;

double _rad(double degrees) => degrees * pi / 180;
double _deg(double radians) => radians * 180 / pi;

/// Any angle as a compass direction, from 0 up to 360.
double compassAngle(double degrees) => (degrees % 360 + 360) % 360;

/// How far to turn from [heading] to reach [bearing], the short way round:
/// positive clockwise, negative the other way.
double turnTo(double bearing, double heading) =>
    compassAngle(bearing - heading + 180) - 180;

/// Where the Kaaba is, seen from one place on earth.
class Qibla {
  /// Clockwise from true north, along the shortest way over the globe.
  final double bearing;
  final double kilometres;

  const Qibla._(this.bearing, this.kilometres);

  factory Qibla.from(double latitude, double longitude) {
    final kaaba = adhan.Qibla.MAKKAH;
    final dLat = _rad(kaaba.latitude - latitude);
    final dLng = _rad(kaaba.longitude - longitude);
    final a = pow(sin(dLat / 2), 2) +
        cos(_rad(latitude)) * cos(_rad(kaaba.latitude)) * pow(sin(dLng / 2), 2);
    return Qibla._(
      compassAngle(
          adhan.Qibla(adhan.Coordinates(latitude, longitude)).direction),
      2 * 6371.0088 * asin(sqrt(a)),
    );
  }

  /// The phone tells the app where it is to about two kilometres. This close to
  /// the Kaaba that can turn the direction by more than ten degrees.
  bool get tooClose => kilometres < 10;
}

/// Where the sun stands, seen from one place at one moment. It needs no
/// sensor, so it can prove a compass right or wrong.
class SunPosition {
  /// Clockwise from true north.
  final double azimuth;

  /// Above the horizon; negative when the sun is down.
  final double altitude;

  const SunPosition._(this.azimuth, this.altitude);

  /// The Astronomical Almanac's low precision formula, good to about a
  /// hundredth of a degree until 2050.
  factory SunPosition.at(DateTime time, double latitude, double longitude) {
    final days =
        time.toUtc().difference(DateTime.utc(2000, 1, 1, 12)).inMilliseconds /
            Duration.millisecondsPerDay;
    final anomaly = _rad(357.529 + 0.98560028 * days);
    final ecliptic = _rad(280.459 +
        0.98564736 * days +
        1.915 * sin(anomaly) +
        0.020 * sin(2 * anomaly));
    final tilt = _rad(23.439 - 0.00000036 * days);
    final ascension = atan2(cos(tilt) * sin(ecliptic), cos(ecliptic));
    final declination = asin(sin(tilt) * sin(ecliptic));
    final sidereal = (18.697374558 + 24.06570982441908 * days) * 15;
    final hour = _rad(sidereal + longitude) - ascension;
    final lat = _rad(latitude);
    return SunPosition._(
      compassAngle(_deg(atan2(
          -sin(hour), tan(declination) * cos(lat) - sin(lat) * cos(hour)))),
      _deg(asin(sin(lat) * sin(declination) +
          cos(lat) * cos(declination) * cos(hour))),
    );
  }

  /// Too low hides behind houses, and near the top of the sky it has no clear
  /// direction.
  bool get showsDirection => altitude > 3 && altitude < 70;
}
