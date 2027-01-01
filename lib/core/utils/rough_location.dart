/// A coordinate to about a kilometre. Prayer times change by seconds over that
/// distance, and the app has no reason to know more about where someone lives.
double roughly(double coordinate) => (coordinate * 100).round() / 100;
