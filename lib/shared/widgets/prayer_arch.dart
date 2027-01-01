import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The mihrab shape that stands for a prayer or a habit across the app:
/// an outline while it is open, filled with a tick once it is done.
class PrayerArch extends StatelessWidget {
  final bool done;
  final double width;

  /// Fills the arch part of the way, without a tick, from 0 to 1.
  final double? level;

  /// Draws the outline in the warning colour.
  final bool missed;
  final bool showTick;
  final Color? color;
  final Color? tickColor;

  /// Line colour while open; quieter than the text by default.
  final Color? outline;

  const PrayerArch({
    super.key,
    this.done = false,
    this.level,
    this.width = 34,
    this.missed = false,
    this.showTick = true,
    this.color,
    this.tickColor,
    this.outline,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final base = color ?? c.primary;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: level ?? (done ? 1 : 0)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (_, fill, __) => CustomPaint(
          size: Size(width, width * 1.24),
          painter: _ArchPainter(
            fill: fill,
            color: base,
            outline: missed ? c.error : (done ? base : outline ?? c.hint),
            tick: showTick && level == null
                ? tickColor ?? (color == null ? c.onPrimary : c.panel)
                : null,
          ),
        ),
      ),
    );
  }
}

class _ArchPainter extends CustomPainter {
  final double fill;
  final Color color;
  final Color outline;
  final Color? tick;

  const _ArchPainter({
    required this.fill,
    required this.color,
    required this.outline,
    required this.tick,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 34, size.height / 42);
    final arch = Path()
      ..moveTo(2, 41)
      ..lineTo(2, 18)
      ..cubicTo(2, 9, 11, 8, 17, 1.5)
      ..cubicTo(23, 8, 32, 9, 32, 18)
      ..lineTo(32, 41)
      ..close();
    if (fill > 0) {
      canvas.save();
      canvas.clipPath(arch);
      // Fills from the ground up.
      canvas.drawRect(
        Rect.fromLTRB(0, 42 - 42 * fill, 34, 42),
        Paint()..color = color,
      );
      canvas.restore();
    }
    canvas.drawPath(
      arch,
      Paint()
        ..color = fill > 0 ? Color.lerp(outline, color, fill)! : outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    if (tick != null && fill > 0.5) {
      canvas.drawPath(
        Path()
          ..moveTo(10.5, 25)
          ..lineTo(15.5, 30)
          ..lineTo(24, 20),
        Paint()
          ..color = tick!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ArchPainter old) =>
      old.fill != fill ||
      old.color != color ||
      old.outline != outline ||
      old.tick != tick;
}
