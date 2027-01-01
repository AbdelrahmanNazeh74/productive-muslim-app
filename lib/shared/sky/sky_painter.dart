import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'sky_look.dart';

/// A prayer drawn on the sun's path.
class SkyMark {
  /// 0 at sunrise, 1 at sunset.
  final double progress;
  final String name;
  final String time;

  const SkyMark({
    required this.progress,
    required this.name,
    required this.time,
  });

  @override
  bool operator ==(Object other) =>
      other is SkyMark &&
      other.progress == progress &&
      other.name == name &&
      other.time == time;

  @override
  int get hashCode => Object.hash(progress, name, time);
}

/// Paints the sky, the sun's path with the day's prayers on it, and the
/// rooftops of Cairo. Drawn once a minute at most.
class SkyPainter extends CustomPainter {
  final SkyLook look;

  /// 0 at sunrise, 1 at sunset.
  final double sun;
  final bool showPath;
  final List<SkyMark> marks;

  /// Day of the lunar month, which sets how full the moon is.
  final int moonDay;

  /// Colour of the nearest rooftops: the page under the sky.
  final Color ground;
  final bool rtl;
  final TextStyle labelStyle;

  const SkyPainter({
    required this.look,
    required this.sun,
    required this.marks,
    required this.moonDay,
    required this.ground,
    required this.labelStyle,
    this.showPath = true,
    this.rtl = false,
  });

  /// The scene is designed at this height and scales with it.
  static const designHeight = 440.0;
  static const _side = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / designHeight;
    final width = size.width / s;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(s);
    _paintSky(canvas, width);
    if (look.night > 0.3) _paintMoon(canvas, width);
    _paintSun(canvas, width);
    _paintCity(canvas, width);
    if (showPath) _paintMarks(canvas, width);
    canvas.restore();
  }

  Offset _onPath(double t, double width) {
    final bounded = t.clamp(-0.12, 1.12);
    final x = _side + (width - 2 * _side) * bounded;
    final y = 364 - 140 * math.sin(math.pi * bounded);
    return Offset(rtl ? width - x : x, y);
  }

  void _paintSky(Canvas canvas, double width) {
    final rect = Rect.fromLTWH(0, 0, width, designHeight);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, designHeight),
          [look.top, look.middle, look.low],
          const [0, 0.62, 1],
        ),
    );

    if (look.night > 0) {
      // A fixed seed keeps every star in its place between repaints.
      final random = math.Random(5);
      final paint = Paint();
      for (var i = 0; i < 80; i++) {
        final at =
            Offset(random.nextDouble() * width, 20 + random.nextDouble() * 310);
        final radius = 0.7 + random.nextDouble();
        final strength = 0.4 + random.nextDouble() * 0.55;
        paint.color = Colors.white.withValues(alpha: strength * look.night);
        canvas.drawCircle(at, radius, paint);
      }
    }

    final day = (1 - look.night * 2).clamp(0.0, 1.0);
    if (day > 0) {
      final cloud = Paint()..color = Colors.white.withValues(alpha: 0.42 * day);
      _cloud(canvas, Offset(width * 0.2, 268), 1, cloud);
      _cloud(canvas, Offset(width * 0.86, 198), 0.85, cloud);
    }
  }

  void _cloud(Canvas canvas, Offset c, double k, Paint paint) {
    final path = Path()
      ..moveTo(c.dx - 88 * k, c.dy + 8 * k)
      ..cubicTo(c.dx - 52 * k, c.dy - 10 * k, c.dx - 30 * k, c.dy + 2 * k,
          c.dx - 2 * k, c.dy - 9 * k)
      ..cubicTo(c.dx + 24 * k, c.dy - 20 * k, c.dx + 66 * k, c.dy - 14 * k,
          c.dx + 90 * k, c.dy + 2 * k)
      ..cubicTo(c.dx + 104 * k, c.dy + 16 * k, c.dx + 48 * k, c.dy + 14 * k,
          c.dx - 2 * k, c.dy + 14 * k)
      ..cubicTo(c.dx - 44 * k, c.dy + 14 * k, c.dx - 74 * k, c.dy + 22 * k,
          c.dx - 88 * k, c.dy + 8 * k)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _paintMoon(Canvas canvas, double width) {
    const r = 21.0;
    final center = Offset(rtl ? width * 0.2 : width * 0.8, 238);
    final alpha = ((look.night - 0.3) / 0.5).clamp(0.0, 1.0);
    final phase = ((moonDay - 1) / 29.0).clamp(0.0, 1.0);
    // How far the terminator is from the centre, from 1 (new) to -1 (full).
    final edge = math.cos(2 * math.pi * phase);
    final waxing = phase <= 0.5;

    canvas.drawCircle(center, r,
        Paint()..color = Colors.white.withValues(alpha: 0.08 * alpha));
    final lit = Path()
      ..moveTo(center.dx, center.dy - r)
      ..arcToPoint(Offset(center.dx, center.dy + r),
          radius: const Radius.circular(r), clockwise: waxing)
      ..arcToPoint(
        Offset(center.dx, center.dy - r),
        radius: Radius.elliptical(math.max(0.5, r * edge.abs()), r),
        clockwise: waxing ? edge < 0 : edge > 0,
      )
      ..close();
    canvas.drawPath(
        lit, Paint()..color = const Color(0xFFFFF3D6).withValues(alpha: alpha));
  }

  void _paintSun(Canvas canvas, double width) {
    final up = sun > -0.1 && sun < 1.1;
    final sunAt = _onPath(sun, width);
    final ink = look.ink;

    if (showPath) {
      final stroke = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      const steps = 60;
      final walked = Path();
      final end = sun.clamp(0.0, 1.0);
      for (var i = 0; i <= steps; i++) {
        final p = _onPath(end * i / steps, width);
        i == 0 ? walked.moveTo(p.dx, p.dy) : walked.lineTo(p.dx, p.dy);
      }
      if (end > 0) canvas.drawPath(walked, stroke);
      final dot = Paint()..color = ink.withValues(alpha: 0.5);
      for (var t = end + 0.02; t <= 1; t += 0.02) {
        canvas.drawCircle(_onPath(t, width), 1.1, dot);
      }
    }

    if (up) {
      canvas.drawCircle(sunAt, 40, Paint()..color = const Color(0x8CFFF3C9));
      canvas.drawCircle(sunAt, 17, Paint()..color = const Color(0xFFFFB21A));
    }
  }

  // After the city, so that a minaret never cuts through a name.
  void _paintMarks(Canvas canvas, double width) {
    final up = sun > -0.1 && sun < 1.1;
    final sunAt = _onPath(sun, width);
    final ink = look.ink;
    for (final mark in marks) {
      final at = _onPath(mark.progress, width);
      final passed = mark.progress <= sun;
      canvas.drawCircle(at, 5, Paint()..color = passed ? ink : look.middle);
      canvas.drawCircle(
        at,
        5,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _paintMark(canvas, mark, at, width,
          sunAt: up && (at - sunAt).distance < 40 ? sunAt : null);
    }
  }

  void _paintMark(Canvas canvas, SkyMark mark, Offset at, double width,
      {required Offset? sunAt}) {
    // Close to sunset the sun sits where this name would go; the headline
    // already says it.
    final inside = mark.progress > 0.9;
    if (inside && sun > 0.8 && sun < 1.05) return;
    final text = TextPainter(
      text: TextSpan(
        text: '${mark.name}\n${mark.time}',
        style: labelStyle.copyWith(color: look.ink),
      ),
      textAlign: TextAlign.center,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
    const gap = 11.0;
    const clear = 24.0; // Past the edge of the sun.
    final Offset where;
    if (mark.progress > 0.35 && mark.progress < 0.6) {
      where = Offset(at.dx - text.width / 2,
          math.min(at.dy - gap, (sunAt?.dy ?? 999) - clear) - text.height);
    } else {
      // Labels sit inside the arc near its ends, outside on its shoulders.
      final toRight = inside == rtl;
      where = Offset(
        toRight
            ? math.max(at.dx + gap, (sunAt?.dx ?? -999) + clear)
            : math.min(at.dx - gap, (sunAt?.dx ?? 9999) - clear) - text.width,
        inside ? at.dy - text.height + 4 : at.dy - text.height / 2 - 4,
      );
    }
    text.paint(
      canvas,
      Offset(where.dx.clamp(6.0, width - text.width - 6), where.dy),
    );
    text.dispose();
  }

  void _paintCity(Canvas canvas, double width) {
    const tile = 390.0;
    final far = Paint()..color = look.farCity;
    final mid = Paint()..color = look.nearCity;
    final front = Paint()..color = ground;
    final window = Paint()
      ..color = const Color(0xFFFFC857).withValues(alpha: look.night);
    final (farPath, midPath, frontPath) = _city;

    canvas.save();
    if (rtl) {
      canvas.translate(width, 0);
      canvas.scale(-1, 1);
    }
    // One layer at a time with a small overlap, so tiles meet without a seam.
    void along(void Function() paint) {
      for (var x = 0.0; x < width; x += tile - 1) {
        canvas.save();
        canvas.translate(x, 0);
        paint();
        canvas.restore();
      }
    }

    along(() => canvas.drawPath(farPath, far));
    along(() => canvas.drawPath(midPath, mid));
    if (look.night > 0) {
      along(() {
        for (final w in _windows) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
                w & const Size(4, 6), const Radius.circular(2)),
            window,
          );
        }
      });
    }
    along(() => canvas.drawPath(frontPath, front));
    canvas.restore();
  }

  static const _windows = [
    Offset(10, 408), Offset(54, 399), Offset(64, 399), //
    Offset(144, 405), Offset(154, 405), Offset(216, 410),
    Offset(260, 403), Offset(272, 403), Offset(312, 406),
    Offset(322, 406), Offset(376, 412),
  ];

  static final (Path, Path, Path) _city = _buildCity();

  static (Path, Path, Path) _buildCity() {
    const base = 430.0;

    void dome(Path p, double x, double w, double h) {
      final r = w / 2, top = base - h;
      p
        ..moveTo(x - r, base)
        ..lineTo(x - r, top)
        ..cubicTo(
            x - r, top - r * .9, x - r * .25, top - r * 1.15, x, top - r * 1.5)
        ..cubicTo(x + r * .25, top - r * 1.15, x + r, top - r * .9, x + r, top)
        ..lineTo(x + r, base)
        ..close();
    }

    void minaret(Path p, double x, double h, double k) {
      final w = 7 * k;
      // Two balconies and a pointed cap, widest at the bottom.
      p
        ..addRect(Rect.fromLTRB(x - w, base - h * .5, x + w, base))
        ..addRect(Rect.fromLTRB(
            x - w - 3 * k, base - h * .5 - 4 * k, x + w + 3 * k, base - h * .5))
        ..addRect(Rect.fromLTRB(
            x - w * .75, base - h * .78, x + w * .75, base - h * .5))
        ..addRect(Rect.fromLTRB(x - w * .75 - 3 * k, base - h * .78 - 3.5 * k,
            x + w * .75 + 3 * k, base - h * .78))
        ..addRect(Rect.fromLTRB(
            x - w * .45, base - h * .92, x + w * .45, base - h * .78))
        ..moveTo(x - w * .45, base - h * .9)
        ..cubicTo(x - w * .9, base - h * .95, x - w * .3, base - h * .98, x,
            base - h * 1.07)
        ..cubicTo(x + w * .3, base - h * .98, x + w * .9, base - h * .95,
            x + w * .45, base - h * .9)
        ..close();
    }

    void roofs(Path p, List<Offset> tops, double bottom) {
      p.moveTo(tops.first.dx, bottom);
      for (var i = 0; i < tops.length; i++) {
        p.lineTo(tops[i].dx, tops[i].dy);
        final nextX = i + 1 < tops.length ? tops[i + 1].dx : 390.0;
        p.lineTo(nextX, tops[i].dy);
      }
      p
        ..lineTo(390, bottom)
        ..close();
    }

    final far = Path();
    dome(far, 70, 54, 24);
    dome(far, 246, 40, 30);
    minaret(far, 28, 104, .7);
    minaret(far, 214, 92, .7);
    roofs(
        far,
        const [
          Offset(0, 412), Offset(88, 388), Offset(150, 396), //
          Offset(196, 408), Offset(266, 384), Offset(300, 392),
          Offset(352, 410),
        ],
        base + 2);

    final mid = Path();
    dome(mid, 150, 64, 18);
    dome(mid, 318, 46, 16);
    minaret(mid, 104, 98, .95);
    minaret(mid, 196, 80, .85);
    roofs(
        mid,
        const [
          Offset(0, 402), Offset(44, 394), Offset(76, 404), //
          Offset(112, 416), Offset(206, 406), Offset(252, 398),
          Offset(286, 408),
        ],
        base + 2);

    final front = Path();
    roofs(
        front,
        const [
          Offset(0, 424), Offset(26, 418), Offset(60, 426), //
          Offset(132, 420), Offset(170, 427), Offset(236, 419),
          Offset(268, 425), Offset(330, 417), Offset(366, 424),
        ],
        441);
    return (far, mid, front);
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.sun != sun ||
      old.look.top != look.top ||
      old.look.low != look.low ||
      old.look.night != look.night ||
      old.ground != ground ||
      old.rtl != rtl ||
      old.moonDay != moonDay ||
      old.showPath != showPath ||
      old.labelStyle != labelStyle ||
      old.marks.length != marks.length ||
      Iterable.generate(marks.length).any((i) => old.marks[i] != marks[i]);
}
