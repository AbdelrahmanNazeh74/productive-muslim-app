import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/compass.dart';
import '../../data/current_place.dart';
import '../../domain/qibla.dart';

class QiblaState extends Equatable {
  final double latitude;
  final double longitude;

  /// Whether the place is the phone's own, and not the city of the profile.
  final bool here;
  final bool locating;
  final PlaceProblem? problem;

  /// Null until the sensor speaks, and always on a phone without one.
  final double? heading;
  final CompassTrouble? trouble;
  final bool noCompass;
  final bool facing;

  const QiblaState({
    required this.latitude,
    required this.longitude,
    this.here = false,
    this.locating = false,
    this.problem,
    this.heading,
    this.trouble,
    this.noCompass = false,
    this.facing = false,
  });

  Qibla get qibla => Qibla.from(latitude, longitude);

  @override
  List<Object?> get props => [
        latitude, longitude, here, locating, problem, //
        heading, trouble, noCompass, facing,
      ];
}

/// Follows the phone as it turns, and says when it faces the qibla.
class QiblaCubit extends Cubit<QiblaState> {
  final CompassAt compass;
  final CurrentPlace currentPlace;
  StreamSubscription<CompassReading>? _turning;

  QiblaCubit({
    required double latitude,
    required double longitude,
    this.compass = phoneCompass,
    this.currentPlace = phonePlace,
  }) : super(QiblaState(latitude: latitude, longitude: longitude));

  /// Close enough to call it the qibla. A hand shakes by a degree or two, so it
  /// stays the qibla until the phone has clearly turned away.
  static const reach = 3.0;
  static const leave = 6.0;

  Future<void> start() async {
    resume();
    await locate(ask: false);
  }

  void resume() {
    _turning?.cancel();
    _turning = compass(state.latitude, state.longitude).listen(
      _onReading,
      onError: (_) => _emit(heading: () => null, noCompass: true),
      cancelOnError: true,
    );
  }

  /// The sensor uses the battery, so it rests while nobody looks.
  void pause() {
    _turning?.cancel();
    _turning = null;
  }

  /// Without [ask] nothing is asked, and a refusal is not worth a word.
  Future<void> locate({required bool ask}) async {
    if (state.locating) return;
    _emit(locating: true, problem: () => null);
    try {
      final (latitude, longitude) = await currentPlace(ask: ask);
      if (isClosed) return;
      emit(QiblaState(
        latitude: latitude,
        longitude: longitude,
        here: true,
        heading: state.heading,
        trouble: state.trouble,
        noCompass: state.noCompass,
      ));
      if (_turning != null && !state.noCompass) resume();
    } on PlaceProblem catch (problem) {
      _emit(locating: false, problem: () => ask ? problem : null);
    }
  }

  void _onReading(CompassReading reading) {
    final qibla = state.qibla;
    final off = turnTo(qibla.bearing, reading.heading).abs();
    _emit(
      heading: () => reading.heading,
      trouble: () => reading.trouble,
      facing: reading.trouble == null &&
          !qibla.tooClose &&
          off <= (state.facing ? leave : reach),
    );
  }

  void _emit({
    bool? locating,
    PlaceProblem? Function()? problem,
    double? Function()? heading,
    CompassTrouble? Function()? trouble,
    bool? noCompass,
    bool? facing,
  }) {
    if (isClosed) return;
    emit(QiblaState(
      latitude: state.latitude,
      longitude: state.longitude,
      here: state.here,
      locating: locating ?? state.locating,
      problem: problem == null ? state.problem : problem(),
      heading: heading == null ? state.heading : heading(),
      trouble: trouble == null ? state.trouble : trouble(),
      noCompass: noCompass ?? state.noCompass,
      facing: facing ?? state.facing,
    ));
  }

  @override
  Future<void> close() {
    _turning?.cancel();
    return super.close();
  }
}
