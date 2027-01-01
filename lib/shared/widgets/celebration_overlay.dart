import 'package:flutter/material.dart';

import '../l10n/labels.dart';
import '../sky/sky_look.dart';
import '../sky/sky_painter.dart';
import '../theme/app_theme.dart';
import 'prayer_arch.dart';

/// Shown when a habit reaches a milestone: the sun comes up over the city and
/// the arch fills. Closes by itself or with a tap.
class FullScreenCelebrationOverlay extends StatefulWidget {
  final String habitName;
  final int streakCount;
  final bool isBest;
  final VoidCallback onDismiss;

  static const visibleFor = Duration(milliseconds: 4200);

  const FullScreenCelebrationOverlay({
    super.key,
    required this.habitName,
    required this.streakCount,
    required this.onDismiss,
    this.isBest = true,
  });

  static void show(
    BuildContext context, {
    required String habitName,
    required int streakCount,
    bool isBest = true,
  }) {
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => FullScreenCelebrationOverlay(
        habitName: habitName,
        streakCount: streakCount,
        isBest: isBest,
        onDismiss: entry.remove,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  @override
  State<FullScreenCelebrationOverlay> createState() =>
      _FullScreenCelebrationOverlayState();
}

class _FullScreenCelebrationOverlayState
    extends State<FullScreenCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: FullScreenCelebrationOverlay.visibleFor,
  );
  late final _fade = CurvedAnimation(
      parent: _controller, curve: const Interval(0, 0.07));
  late final _rise = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.4, curve: Curves.easeOutCubic));
  bool _closed = false;

  // Mid-morning, whatever the clock says: this is a bright moment.
  static final _day = DateTime(2000, 1, 1, 9);
  static final _look = SkyLook.at(_day, SkyTimes.typical(_day));

  @override
  void initState() {
    super.initState();
    _controller.forward().then((_) => _close());
  }

  // A tap and the timer can both ask; an overlay entry is removed once.
  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    widget.onDismiss();
  }

  @override
  void dispose() {
    _fade.dispose();
    _rise.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    final still = MediaQuery.disableAnimationsOf(context);
    return FadeTransition(
      opacity: _fade,
      child: Material(
        child: Semantics(
          button: true,
          liveRegion: true,
          hint: l.buttonDismiss,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
            child: AnimatedBuilder(
              animation: _rise,
              builder: (context, child) {
                final t = still ? 1.0 : _rise.value;
                return CustomPaint(
                  painter: SkyPainter(
                    look: _look,
                    sun: 0.5 * t,
                    showPath: false,
                    marks: const [],
                    moonDay: 1,
                    ground: context.colors.ground,
                    labelStyle: text.labelSmall,
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PrayerArch(level: t, width: 44),
                          const SizedBox(height: 20),
                          child!,
                        ],
                      ),
                    ),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.celebrateTitle(context.days(widget.streakCount)),
                    style: text.displayLarge.copyWith(color: _look.ink),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.habitName,
                      style: text.headlineMedium.copyWith(color: _look.ink)),
                  if (widget.isBest) ...[
                    const SizedBox(height: 4),
                    Text(l.celebrateBest,
                        style: text.bodyLarge.copyWith(color: _look.ink)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
