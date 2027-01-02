// Draws the Play Store feature graphic with the app's own sky:
//   flutter test tool/store/graphics_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/shared/sky/sky_look.dart';
import 'package:productive_muslim/shared/sky/sky_painter.dart';

void main() {
  for (final (language, name, line) in [
    ('ar', 'بين الصلوات', 'يومك يترتب حول الصلاة'),
    ('en', 'Between Prayers', 'Your day, arranged around prayer'),
  ]) {
    testWidgets('feature graphic, $language', (tester) async {
      await (FontLoader('Alexandria')
            ..addFont(rootBundle.load('assets/fonts/Alexandria.ttf')))
          .load();
      tester.view
        ..physicalSize = const Size(1024, 500)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final now = DateTime(2027, 2, 10, 16, 20);
      final look = SkyLook.at(now, SkyTimes.typical(now));
      final rtl = language == 'ar';
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: Stack(fit: StackFit.expand, children: [
            CustomPaint(
              painter: SkyPainter(
                look: look,
                sun: 0.8,
                marks: [
                  for (final at in [0.5, 0.74, 1.0])
                    SkyMark(progress: at, name: '', time: ''),
                ],
                moonDay: 10,
                ground: const Color(0xFF14263A),
                rtl: rtl,
                labelStyle: const TextStyle(fontSize: 1),
              ),
            ),
            PositionedDirectional(
              start: 64,
              top: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: TextStyle(
                          fontFamily: 'Alexandria',
                          fontSize: 76,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                          color: look.ink)),
                  const SizedBox(height: 4),
                  Text(line,
                      style: TextStyle(
                          fontFamily: 'Alexandria',
                          fontSize: 32,
                          height: 1.4,
                          color: look.ink)),
                ],
              ),
            ),
          ]),
        ),
      ));
      await tester.runAsync(() async {
        final box =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('docs/store/feature_$language.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
