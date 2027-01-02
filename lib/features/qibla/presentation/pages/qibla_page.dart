import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/sky/sky_look.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../data/compass.dart';
import '../../data/current_place.dart';
import '../../domain/qibla.dart';
import '../cubit/qibla_cubit.dart';
import '../widgets/qibla_dial.dart';

/// Which way to turn for the qibla.
class QiblaPage extends StatefulWidget {
  /// The saved city, in the reader's language.
  final String city;
  final SkyTimes sky;
  final DateTime Function() clock;

  const QiblaPage({
    super.key,
    required this.city,
    required this.sky,
    this.clock = DateTime.now,
  });

  static Future<void> open(
          BuildContext context, UserProfile profile, SkyTimes sky) =>
      Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (_) => QiblaCubit(
              latitude: profile.latitude, longitude: profile.longitude)
            ..start(),
          child: QiblaPage(city: context.cityName(profile.city), sky: sky),
        ),
      ));

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<QiblaCubit>();
    _lifecycle = AppLifecycleListener(
      onHide: cubit.pause,
      onShow: () {
        cubit.resume();
        // Perhaps back from allowing the location.
        if (!cubit.state.here) cubit.locate(ask: false);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<QiblaCubit, QiblaState>(
        listenWhen: (before, after) => !before.facing && after.facing,
        listener: (_, __) => HapticFeedback.mediumImpact(),
        builder: (context, state) {
          final now = widget.clock();
          final sun = SunPosition.at(now, state.latitude, state.longitude);
          return _view(context, state, SkyLook.at(now, widget.sky),
              sun.showsDirection ? sun.azimuth : null);
        },
      );

  Widget _view(
      BuildContext context, QiblaState state, SkyLook look, double? sun) {
    final l = context.l10n;
    final side = pageSide(context);
    final ink = look.ink;
    final qibla = state.qibla;
    // Without a compass the person lines the phone up with the sun, or north.
    final heading = state.heading ?? (state.noCompass ? sun : null) ?? 0;
    final (headline, line) = _words(context, state, sun);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: look.prefersDarkInk
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // The words stay on the part of the sky their ink is made for.
                  colors: [look.top, look.middle, look.low],
                  stops: const [0, 0.55, 1],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    side, MediaQuery.paddingOf(context).top + 4, side, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Transform.translate(
                      offset: Offset(context.isArabic ? 12 : -12, 0),
                      child: Row(
                        children: [
                          BackButton(color: ink),
                          Text(l.qibla,
                              style: context.text.headlineMedium
                                  .copyWith(color: ink)),
                        ],
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(headline,
                            maxLines: 1,
                            style: context.text.displayMedium
                                .copyWith(color: ink, fontSize: 36)),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Text(line,
                          style: context.text.bodyLarge.copyWith(color: ink)),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                            maxWidth: min(
                                360, MediaQuery.sizeOf(context).height * 0.5)),
                        child: QiblaDial(
                          bearing: qibla.bearing,
                          heading: heading,
                          facing: state.facing,
                          sun: sun,
                          pointer: ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(side, 16, side, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _place(context, state),
                  _Fact(
                    l.qiblaDirection,
                    context.digits(
                        l.qiblaDirectionValue('${qibla.bearing.round()}')),
                  ),
                  _Fact(
                    l.qiblaDistance,
                    context.digits(l.qiblaKilometres(
                        NumberFormat('#,##0').format(qibla.kilometres))),
                  ),
                  if (sun != null && state.heading != null)
                    _Fact(l.qiblaSunTitle, l.qiblaSunSub),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The one thing to do now, and a line about it.
  (String, String) _words(BuildContext context, QiblaState s, double? sun) {
    final l = context.l10n;
    final bearing = s.qibla.bearing;
    final fromNorth = context.digits(l.qiblaFromNorth('${bearing.round()}'));
    if (s.qibla.tooClose) return (l.qiblaClose, l.qiblaCloseSub);
    if (s.noCompass) {
      return sun == null
          ? (fromNorth, '${l.qiblaNoCompass}. ${l.qiblaNoCompassNorth}')
          : (l.qiblaToSun, '${l.qiblaNoCompass}. ${l.qiblaNoCompassSun}');
    }
    final heading = s.heading;
    if (heading == null) return (fromNorth, '');
    switch (s.trouble) {
      case CompassTrouble.uncalibrated:
        return (l.qiblaCalibrate, context.digits(l.qiblaCalibrateSub));
      case CompassTrouble.magnet:
        return (l.qiblaMagnet, l.qiblaMagnetSub);
      case null:
        break;
    }
    if (s.facing) return (l.qiblaFacing, fromNorth);
    final turn = turnTo(bearing, heading);
    final degrees = '${max(1, turn.abs().round())}';
    return (
      context.digits(
          turn > 0 ? l.qiblaTurnRight(degrees) : l.qiblaTurnLeft(degrees)),
      fromNorth,
    );
  }

  Widget _place(BuildContext context, QiblaState state) {
    final l = context.l10n;
    final cubit = context.read<QiblaCubit>();
    if (state.here || state.locating) {
      return _Fact(
          l.qiblaPlace, state.locating ? l.qiblaLocating : l.qiblaHere);
    }
    final problem = state.problem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Fact(l.qiblaPlace, widget.city),
        LinkRow(
          title: l.qiblaUseHere,
          note: switch (problem) {
            null => l.qiblaUseHereSub(widget.city),
            PlaceProblem.off => l.qiblaPlaceOff,
            PlaceProblem.refused => l.qiblaPlaceRefused(widget.city),
            PlaceProblem.blocked => l.qiblaPlaceBlocked,
            PlaceProblem.notFound => l.qiblaPlaceNotFound,
          },
          onTap: () {
            problem == PlaceProblem.blocked
                ? Geolocator.openAppSettings()
                : cubit.locate(ask: true);
          },
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  final String name;
  final String value;
  const _Fact(this.name, this.value);

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.text.titleMedium),
              const SizedBox(height: 2),
              Text(value, style: context.text.bodyMedium),
            ],
          ),
        ),
      );
}
