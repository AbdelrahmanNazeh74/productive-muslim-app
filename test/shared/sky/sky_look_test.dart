import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/shared/sky/sky_look.dart';

void main() {
  // The headline sits on the sky, and the sky changes all day.
  for (final month in [1, 4, 7, 10]) {
    test('the headline is readable at every minute of a day in month $month',
        () {
      final day = DateTime(2026, month, 15);
      final times = SkyTimes.typical(day);
      var dim = 0;
      for (var m = 0; m < 24 * 60; m++) {
        final now = DateTime(2026, month, 15, 0, m);
        final contrast = SkyLook.at(now, times).inkContrast;
        // Large text needs 3 all day. The small line under it wants 4.5,
        // which dips for a few minutes while the ink turns at dawn and dusk.
        expect(contrast, greaterThanOrEqualTo(3), reason: '$now');
        if (contrast < 4.5) dim++;
      }
      expect(dim, lessThanOrEqualTo(15));
    });
  }
}
