import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/prayer_arch.dart';
import '../../domain/qibla.dart';

/// The horizon around the person, seen from above, with the top of the phone at
/// the top. It turns as the phone turns, so the mihrab on it stays at the
/// qibla.
class QiblaDial extends StatelessWidget {
  final double bearing;

  /// Where the top of the phone points.
  final double heading;
  final bool facing;

  /// The sun's direction while it can help; null at night.
  final double? sun;

  /// The mark for the top of the phone, which stands on the sky.
  final Color pointer;

  const QiblaDial({
    super.key,
    required this.bearing,
    required this.heading,
    required this.facing,
    required this.pointer,
    this.sun,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return Semantics(
      image: true,
      label: context.digits(l.qiblaDial('${bearing.round()}')),
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _DialPainter(
                    heading: heading,
                    bearing: bearing,
                    sun: sun,
                    facing: facing,
                    pointer: pointer,
                    colors: c,
                    letters: [
                      l.qiblaNorth, l.qiblaEast, l.qiblaSouth, l.qiblaWest, //
                    ],
                    letterStyle: context.text.titleMedium,
                  ),
                ),
                Transform.rotate(
                  angle: turnTo(bearing, heading) * pi / 180,
                  child: Align(
                    alignment: const Alignment(0, -0.62),
                    child: PrayerArch(
                      width: 54,
                      done: facing,
                      outline: c.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double heading;
  final double bearing;
  final double? sun;
  final bool facing;
  final Color pointer;
  final AppPalette colors;
  final List<String> letters;
  final TextStyle letterStyle;

  const _DialPainter({
    required this.heading,
    required this.bearing,
    required this.sun,
    required this.facing,
    required this.pointer,
    required this.colors,
    required this.letters,
    required this.letterStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    // Leaves room for the sun and the pointer on the rim.
    final radius = size.width / 2 - 16;
    Offset at(double direction, double r) {
      final a = (direction - heading) * pi / 180;
      return centre + Offset(sin(a), -cos(a)) * r;
    }

    canvas.drawCircle(centre, radius, Paint()..color = colors.ground);
    final tick = Paint()
      ..color = colors.hint
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var d = 0; d < 360; d += 10) {
      if (d % 90 == 0) continue;
      canvas.drawLine(at(d + 0.0, radius - 8),
          at(d + 0.0, radius - (d % 30 == 0 ? 18 : 13)), tick);
    }
    for (var i = 0; i < 4; i++) {
      // The mihrab takes the place of a letter it would cover.
      if (turnTo(bearing, i * 90).abs() < 14) continue;
      final text = TextPainter(
        text: TextSpan(
          text: letters[i],
          style: letterStyle.copyWith(
              color: i == 0 ? colors.accentText : colors.muted, height: 1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas,
          at(i * 90, radius - 20) - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }

    canvas.drawLine(
      centre,
      at(bearing, radius * 0.42),
      Paint()
        ..color = colors.ink
        ..strokeWidth = facing ? 4 : 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(centre, 5, Paint()..color = colors.ink);

    final sun = this.sun;
    if (sun != null) {
      canvas.drawCircle(at(sun, radius), 15, Paint()..color = colors.ground);
      canvas.drawCircle(at(sun, radius), 12, Paint()..color = colors.accent);
    }

    // Where the phone points.
    final top = centre - Offset(0, radius);
    canvas.drawPath(
      Path()
        ..moveTo(top.dx - 11, top.dy - 13)
        ..lineTo(top.dx + 11, top.dy - 13)
        ..lineTo(top.dx, top.dy + 5)
        ..close(),
      Paint()..color = pointer,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.heading != heading ||
      old.bearing != bearing ||
      old.sun != sun ||
      old.facing != facing ||
      old.pointer != pointer ||
      old.colors != colors ||
      old.letterStyle != letterStyle;
}
