import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../features/ramadan/domain/usecases/hijri_converter.dart';
import '../l10n/labels.dart';
import '../sky/sky_look.dart';
import '../sky/sky_painter.dart';
import '../theme/app_theme.dart';

/// Opens the app on the sky of this hour, then moves to [targetRoute].
///
/// It waits for [appInitFuture] when there is one, and never holds a ready app
/// longer than [minimumTime].
class AppSplashScreen extends StatefulWidget {
  final String targetRoute;
  final Future<void>? appInitFuture;

  static const minimumTime = Duration(milliseconds: 1100);

  const AppSplashScreen({
    super.key,
    required this.targetRoute,
    this.appInitFuture,
  });

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final _rise =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  final _now = DateTime.now();
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _leave();
    });
    _controller.forward();
  }

  Future<void> _leave() async {
    try {
      await widget.appInitFuture;
      await Future<void>.delayed(
          AppSplashScreen.minimumTime - _controller.duration!);
      if (mounted) context.go(widget.targetRoute);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = SkyLook.at(_now, SkyTimes.typical(_now));
    final ink = look.ink;
    final text = context.text;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: look.prefersDarkInk
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _rise,
              builder: (_, __) => CustomPaint(
                painter: SkyPainter(
                  look: look,
                  sun: look.night > 0.3 ? -1 : 0.5 * _rise.value,
                  showPath: false,
                  marks: const [],
                  moonDay: const HijriConverter().toHijri(_now).day,
                  ground: context.colors.ground,
                  labelStyle: text.labelSmall,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 72, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Productive Muslim',
                        style: text.displayMedium.copyWith(color: ink)),
                    const SizedBox(height: 4),
                    Text(
                      'المسلم المنتج',
                      textDirection: TextDirection.rtl,
                      style: text.headlineMedium.copyWith(color: ink),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _failed
                          ? context.l10n.splashOffline
                          : context.l10n.splashTagline,
                      style: text.bodyLarge.copyWith(color: ink),
                    ),
                    if (_failed) ...[
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => context.go(widget.targetRoute),
                        child: Text(context.l10n.buttonContinue),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
