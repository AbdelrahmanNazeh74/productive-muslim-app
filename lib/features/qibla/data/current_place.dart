import 'package:geolocator/geolocator.dart';

/// Why the phone's place is not known.
enum PlaceProblem { off, refused, blocked, notFound }

typedef CurrentPlace = Future<(double, double)> Function({required bool ask});

/// Where the phone is now. Throws a [PlaceProblem] when it can't be known.
///
/// With [ask] false it never shows Android's question. The place is used on
/// the screen and not saved.
Future<(double, double)> phonePlace({required bool ask}) async {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied && ask) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw PlaceProblem.blocked;
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.unableToDetermine) {
    throw PlaceProblem.refused;
  }
  if (!await Geolocator.isLocationServiceEnabled()) throw PlaceProblem.off;
  try {
    // Not the last known place: after a flight that is the other city.
    final p = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
      timeLimit: const Duration(seconds: 15),
    );
    return (p.latitude, p.longitude);
  } on Exception {
    throw PlaceProblem.notFound;
  }
}
