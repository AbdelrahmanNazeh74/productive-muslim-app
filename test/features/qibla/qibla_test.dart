import 'package:adhan/adhan.dart' as adhan;
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/constants/app_constants.dart';
import 'package:productive_muslim/features/qibla/domain/qibla.dart';

void main() {
  // Twice a year the sun stands right over the Kaaba. At that minute the sun's
  // direction is the qibla, everywhere it can be seen. The two are worked out
  // in ways that share nothing, so they can only agree when both are right.
  for (final (day, over) in [
    ('May', DateTime.utc(2026, 5, 28, 9, 18)),
    ('July', DateTime.utc(2026, 7, 16, 9, 27)),
  ]) {
    test('the sun over the Kaaba in $day points to it from every city', () {
      expect(
          SunPosition.at(over, 21.4225, 39.8262).altitude, greaterThan(89.6));
      var seen = 0;
      for (final city in CityConstants.cities) {
        final lat = city['lat'] as double, lng = city['lng'] as double;
        final sun = SunPosition.at(over, lat, lng);
        final qibla = Qibla.from(lat, lng);
        // Close to Mecca a hair's breadth in the sky is a wide angle.
        if (sun.altitude < 0 || qibla.kilometres < 1000) continue;
        seen++;
        expect(turnTo(qibla.bearing, sun.azimuth).abs(), lessThan(2),
            reason: '${city['label']}');
      }
      expect(seen, greaterThan(30));
    });
  }

  test('the qibla of places far apart', () {
    double from(double lat, double lng) => Qibla.from(lat, lng).bearing;
    expect(from(30.0444, 31.2357), closeTo(136.1, 0.2)); // Cairo
    expect(from(51.5074, -0.1278), closeTo(119.0, 0.2)); // London
    expect(from(40.7128, -74.0060), closeTo(58.5, 0.2)); // New York
    expect(from(-6.2088, 106.8456), closeTo(295.1, 0.2)); // Jakarta
    expect(from(21.4225, 30), closeTo(88.2, 0.2)); // due west of Mecca
  });

  test('the way to Mecca in kilometres', () {
    expect(Qibla.from(30.0444, 31.2357).kilometres, closeTo(1287, 8));
    expect(Qibla.from(21.4225, 39.8262).tooClose, isTrue);
    expect(Qibla.from(21.5433, 39.1728).tooClose, isFalse); // Jeddah
  });

  test('the sun sets and stands highest when the prayer times say so', () {
    final place = adhan.Coordinates(30.0444, 31.2357);
    for (final month in [1, 4, 7, 10]) {
      final times = adhan.PrayerTimes.utc(
          place,
          adhan.DateComponents(2027, month, 10),
          adhan.CalculationMethod.egyptian.getParameters());
      SunPosition at(DateTime t) =>
          SunPosition.at(t, place.latitude, place.longitude);
      expect(at(times.maghrib).altitude, closeTo(-0.83, 0.3));
      expect(at(times.sunrise).altitude, closeTo(-0.83, 0.3));
      expect(at(times.sunrise).azimuth, lessThan(180));
      expect(at(times.maghrib).azimuth, greaterThan(180));
      expect(at(times.dhuhr).azimuth, closeTo(180, 5));
    }
  });

  test('the turn goes the short way round', () {
    expect(turnTo(10, 350), 20);
    expect(turnTo(350, 10), -20);
    expect(turnTo(136, 136), 0);
    expect(turnTo(90, 200), -110);
  });
}
