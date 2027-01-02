import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What keeps a compass from being trusted.
enum CompassTrouble {
  /// The phone itself says its sensor needs the figure of eight.
  uncalibrated,

  /// The magnetic field is not the earth's: a magnet or metal is near.
  magnet,
}

class CompassReading {
  /// Where the top of the phone points, clockwise from true north.
  final double heading;
  final CompassTrouble? trouble;

  const CompassReading(this.heading, [this.trouble]);

  /// [status] is Android's own word on the sensor, 0 to 3. [field] is the
  /// strength it measures and [earth] what it should be here, in microtesla.
  factory CompassReading.of({
    required double heading,
    required int status,
    required double field,
    required double earth,
  }) =>
      CompassReading(
        heading,
        status < 2
            ? CompassTrouble.uncalibrated
            : (field - earth).abs() > earth * 0.35
                ? CompassTrouble.magnet
                : null,
      );
}

/// The phone's compass. The stream ends with an error on a phone without one.
typedef CompassAt = Stream<CompassReading> Function(
    double latitude, double longitude);

const _channel = EventChannel('productive_muslim/compass');

/// The place matters: a needle points to magnetic north, which is off true
/// north by an angle that differs from city to city.
Stream<CompassReading> phoneCompass(double latitude, double longitude) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return Stream.error(UnsupportedError('No compass here'));
  }
  return _channel.receiveBroadcastStream([latitude, longitude]).map((event) {
    final values = (event as List).cast<double>();
    return CompassReading.of(
      heading: values[0],
      status: values[1].round(),
      field: values[2],
      earth: values[3],
    );
  });
}
