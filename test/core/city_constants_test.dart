import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/constants/app_constants.dart';

void main() {
  test('the usual method follows the nearest known city', () {
    expect(CityConstants.usualMethod(31.04, 31.37), 'Egyptian'); // Mansoura
    expect(CityConstants.usualMethod(24.09, 32.90), 'Egyptian'); // Aswan
    expect(CityConstants.usualMethod(21.42, 39.83), 'UmmAlQura');
    expect(CityConstants.usualMethod(41.00, 28.98), 'Turkey');
    expect(CityConstants.usualMethod(51.51, -0.13), 'MuslimWorldLeague');
  });

  test('far from every city it falls back to the Muslim World League', () {
    expect(CityConstants.usualMethod(-77.85, 166.67), 'MuslimWorldLeague');
  });

  test('every suggested method is one the app offers', () {
    final offered = {
      for (final m in PrayerCalculationMethods.methods) m['id'],
    };
    for (final city in CityConstants.cities) {
      expect(
        offered,
        contains(CityConstants.usualMethod(
            city['lat'] as double, city['lng'] as double)),
      );
    }
  });
}
