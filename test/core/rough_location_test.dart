import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/utils/rough_location.dart';

void main() {
  test('a place is kept to about a kilometre', () {
    expect(roughly(30.044420), 30.04);
    expect(roughly(-0.127758), -0.13);
    expect(roughly(179.999), 180.0);
  });
}
