import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:productive_muslim/shared/widgets/celebration_overlay.dart';
import 'package:productive_muslim/shared/widgets/app_splash_screen.dart';
import 'package:productive_muslim/shared/widgets/prayer_arch.dart';
import 'package:productive_muslim/features/timeline/domain/entities/time_block.dart';
import 'package:productive_muslim/features/timeline/presentation/widgets/timeline_widgets.dart';

import '../../helpers/localized_app.dart';

// ── Helpers ──────────────────────────────────────────────────────────────────

TimeBlock _block({
  bool isCompleted = false,
  bool isSkipped = false,
  TimeBlockType type = TimeBlockType.work,
  BlockPriority priority = BlockPriority.fixed,
  String title = 'Morning Work',
}) {
  final base = DateTime(2026, 1, 1, 9, 0);
  return TimeBlock(
    id: 'test-block',
    type: type,
    startTime: base,
    endTime: base.add(const Duration(hours: 1)),
    title: title,
    priority: priority,
    isCompleted: isCompleted,
    isSkipped: isSkipped,
  );
}

Widget _materialWrap(Widget child) =>
    localizedApp(home: Scaffold(body: child));

Widget _overlayWrap(Widget child) =>
    localizedApp(home: Scaffold(body: Builder(builder: (_) => child)));

GoRouter _splashRouter({String target = '/done'}) => GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => AppSplashScreen(targetRoute: target),
        ),
        GoRoute(
          path: '/done',
          builder: (_, __) => const Scaffold(body: SizedBox()),
        ),
      ],
    );

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  // ── Celebration overlay ───────────────────────────────────────────────────

  group('FullScreenCelebrationOverlay', () {
    Future<void> showOverlay(
      WidgetTester tester, {
      String habitName = 'Fajr Prayer',
      int streakCount = 30,
    }) async {
      await tester.pumpWidget(_overlayWrap(
        Builder(builder: (ctx) => ElevatedButton(
              onPressed: () => FullScreenCelebrationOverlay.show(
                ctx,
                habitName: habitName,
                streakCount: streakCount,
              ),
              child: const Text('show'),
            )),
      ));
      await tester.tap(find.text('show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    testWidgets('renders habit name', (tester) async {
      await showOverlay(tester, habitName: 'Fajr Prayer');
      expect(find.text('Fajr Prayer'), findsOneWidget);
    });

    testWidgets('renders streak count', (tester) async {
      await showOverlay(tester, streakCount: 15);
      expect(find.text('15 days in a row'), findsOneWidget);
    });

    testWidgets('says it is a new best', (tester) async {
      await showOverlay(tester);
      expect(find.text('A new best for you'), findsOneWidget);
    });

    testWidgets('paints the sky', (tester) async {
      await showOverlay(tester);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  // ── AppSplashScreen ───────────────────────────────────────────────────────

  group('AppSplashScreen', () {
    testWidgets('renders app name', (tester) async {
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter()));
      await tester.pump();
      expect(find.text('Productive Muslim'), findsOneWidget);
    });

    testWidgets('renders tagline', (tester) async {
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter()));
      await tester.pump();
      expect(find.text('Balance. Worship. Grow.'), findsOneWidget);
    });

    testWidgets('contains CustomPaint for the sky', (tester) async {
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter()));
      await tester.pump();
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('navigates away after animation completes', (tester) async {
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter(target: '/done')));
      await tester.pump(); // languages load
      await tester.pump(const Duration(milliseconds: 850));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('Productive Muslim'), findsNothing);
    });

    testWidgets('renders Arabic subtitle "المسلم المنتج"', (tester) async {
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter()));
      await tester.pump();
      expect(find.text('المسلم المنتج'), findsOneWidget);
    });

    testWidgets('tablet layout — renders without overflow at 800×1024',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1024));
      addTearDown(() async =>
          tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter()));
      await tester.pump();
      expect(find.text('Productive Muslim'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet layout — tagline renders at 800×1024', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1024));
      addTearDown(() async =>
          tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
          localizedRouterApp(routerConfig: _splashRouter()));
      await tester.pump();
      expect(find.text('Balance. Worship. Grow.'), findsOneWidget);
    });
  });

  // ── Timeline rows ─────────────────────────────────────────────────────────

  group('TimelineRow', () {
    testWidgets('names the block and its start time', (tester) async {
      await tester.pumpWidget(
          _materialWrap(TimelineRow(block: _block())));
      await tester.pump();
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('9:00'), findsOneWidget);
      expect(find.text('1h'), findsOneWidget);
    });

    testWidgets('says when a block is done', (tester) async {
      await tester.pumpWidget(
          _materialWrap(TimelineRow(block: _block())));
      await tester.pump();
      expect(find.text('Done today'), findsNothing);
      await tester.pumpWidget(
          _materialWrap(TimelineRow(block: _block(isCompleted: true))));
      await tester.pump();
      expect(find.text('Done today'), findsOneWidget);
    });

    testWidgets('a prayer is drawn as an arch', (tester) async {
      await tester.pumpWidget(_materialWrap(Column(children: [
        TimelineRow(block: _block()),
        TimelineRow(
            block: _block(type: TimeBlockType.prayer, title: 'Asr Prayer')),
      ])));
      await tester.pump();
      expect(find.byType(PrayerArch), findsOneWidget);
    });
  });

  group('NowPanel', () {
    testWidgets('shows what is on now, what is left, and Done',
        (tester) async {
      var done = 0;
      await tester.pumpWidget(_materialWrap(NowPanel(
        block: _block(),
        now: DateTime(2026, 1, 1, 9, 20),
        onDone: () => done++,
      )));
      await tester.pump();
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Now, 40 minutes left'), findsOneWidget);
      await tester.tap(find.text('Done'));
      expect(done, 1);
    });
  });
}
