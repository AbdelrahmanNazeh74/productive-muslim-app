import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/features/qibla/data/compass.dart';
import 'package:productive_muslim/features/qibla/data/current_place.dart';
import 'package:productive_muslim/features/qibla/presentation/cubit/qibla_cubit.dart';
import 'package:productive_muslim/features/qibla/presentation/pages/qibla_page.dart';
import 'package:productive_muslim/shared/sky/sky_look.dart';
import 'package:productive_muslim/shared/widgets/prayer_arch.dart';

import '../../helpers/localized_app.dart';

/// Set to a folder to look at the screens: `SHOTS=/tmp/shots flutter test ...`.
final _shots = Platform.environment['SHOTS'];

void main() {
  late StreamController<CompassReading> compass;
  late List<(double, double)> asked;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (family, file) in [
      ('Alexandria', 'assets/fonts/Alexandria.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(file))).load();
    }
  });

  setUp(() {
    compass = StreamController.broadcast();
    asked = [];
  });
  tearDown(() => compass.close());

  final afternoon = DateTime.utc(2027, 1, 10, 13);

  Future<void> open(
    WidgetTester tester, {
    CurrentPlace? place,
    DateTime? now,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(localizedApp(
      locale: locale,
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: RepaintBoundary(key: const Key('shot'), child: child),
      ),
      home: BlocProvider(
        create: (_) => QiblaCubit(
          latitude: 30.0444,
          longitude: 31.2357,
          compass: (lat, lng) {
            asked.add((lat, lng));
            return compass.stream;
          },
          currentPlace:
              place ?? ({required ask}) async => throw PlaceProblem.refused,
        )..start(),
        child: QiblaPage(
          city: locale.languageCode == 'ar' ? 'القاهرة' : 'Cairo',
          sky: SkyTimes(
            fajr: DateTime.utc(2027, 1, 10, 3, 20),
            sunrise: DateTime.utc(2027, 1, 10, 4, 52),
            dhuhr: DateTime.utc(2027, 1, 10, 10, 3),
            maghrib: DateTime.utc(2027, 1, 10, 15, 13),
            isha: DateTime.utc(2027, 1, 10, 16, 35),
          ),
          clock: () => now ?? afternoon,
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> turn(WidgetTester tester, CompassReading reading) async {
    compass.add(reading);
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shots == null) return;
    final boundary = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  bool filled(WidgetTester tester) =>
      tester.widget<PrayerArch>(find.byType(PrayerArch)).done;

  testWidgets('says which way to turn, and when it is there', (tester) async {
    await open(tester);
    expect(find.text('136° from north'), findsOneWidget);
    await turn(tester, const CompassReading(100));
    expect(find.text('Turn right 36°'), findsOneWidget);
    await shot(tester, 'turn_en');
    await turn(tester, const CompassReading(200));
    expect(find.text('Turn left 64°'), findsOneWidget);
    expect(filled(tester), isFalse);

    await turn(tester, const CompassReading(134));
    expect(find.text('You face the qibla'), findsOneWidget);
    expect(filled(tester), isTrue);
    await shot(tester, 'facing_en');
    // A shaking hand does not lose it, turning away does.
    await turn(tester, const CompassReading(131));
    expect(filled(tester), isTrue);
    await turn(tester, const CompassReading(128));
    expect(filled(tester), isFalse);
    await turn(tester, const CompassReading(131));
    expect(filled(tester), isFalse);
  });

  testWidgets('never says it is right while the compass is wrong',
      (tester) async {
    await open(tester, locale: const Locale('ar'));
    await turn(tester, const CompassReading(136, CompassTrouble.uncalibrated));
    expect(find.text('البوصلة تحتاج ضبطًا'), findsOneWidget);
    expect(filled(tester), isFalse);
    await shot(tester, 'calibrate_ar');
    await turn(tester, const CompassReading(136, CompassTrouble.magnet));
    expect(find.text('يوجد مغناطيس قريب'), findsOneWidget);
    expect(filled(tester), isFalse);
    await turn(tester, const CompassReading(136));
    expect(find.text('أنت باتجاه القبلة'), findsOneWidget);
    await turn(tester, const CompassReading(170));
    expect(find.text('استدر يسارًا ٣٤°'), findsOneWidget);
    await shot(tester, 'turn_ar');
  });

  testWidgets('uses where the phone is, for the compass too', (tester) async {
    await open(tester, place: ({required ask}) async => (51.5074, -0.1278));
    expect(asked, [(30.0444, 31.2357), (51.5074, -0.1278)]);
    expect(find.text('119° from north'), findsOneWidget);
    expect(find.text('Where you are now'), findsOneWidget);
  });

  testWidgets('a refused place keeps the city and says so', (tester) async {
    final asks = <bool>[];
    await open(tester, place: ({required ask}) async {
      asks.add(ask);
      throw PlaceProblem.refused;
    });
    // Opening the page asks nothing and complains about nothing.
    expect(asks, [false]);
    expect(find.textContaining('was not allowed'), findsNothing);
    await tester.scrollUntilVisible(find.text('Use where I am now'), 200);
    await tester.tap(find.text('Use where I am now'));
    await tester.pumpAndSettle();
    expect(asks, [false, true]);
    expect(find.textContaining('was not allowed'), findsOneWidget);
    expect(find.text('136° from north'), findsOneWidget);
  });

  testWidgets('without a compass the sun shows the way, and north at night',
      (tester) async {
    await open(tester, locale: const Locale('ar'));
    compass.addError(PlatformException(code: 'no_compass'));
    await tester.pumpAndSettle();
    expect(find.text('وجّه أعلى الهاتف للشمس'), findsOneWidget);
    expect(filled(tester), isFalse);
    await shot(tester, 'no_compass_ar');

    await open(tester, now: DateTime.utc(2027, 1, 10, 20));
    compass.addError(PlatformException(code: 'no_compass'));
    await tester.pumpAndSettle();
    expect(find.textContaining('to true north'), findsOneWidget);
  });

  testWidgets('near the Kaaba it sends people to the mosque', (tester) async {
    await open(tester, place: ({required ask}) async => (21.43, 39.83));
    await turn(tester, const CompassReading(136));
    expect(find.text('You are near the Kaaba'), findsOneWidget);
    expect(filled(tester), isFalse);
  });

  testWidgets('the sensor rests while the app is away', (tester) async {
    await open(tester);
    expect(compass.hasListener, isTrue);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    expect(compass.hasListener, isFalse);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(compass.hasListener, isTrue);
  });

  testWidgets('fits a small phone with large text, and the night',
      (tester) async {
    await open(tester,
        locale: const Locale('ar'), size: const Size(320, 568), textScale: 1.5);
    await turn(tester, const CompassReading(20, CompassTrouble.magnet));
    await shot(tester, 'small_ar');
    await open(tester,
        themeMode: ThemeMode.dark, now: DateTime.utc(2027, 1, 10, 20));
    await turn(tester, const CompassReading(100));
    await shot(tester, 'night_en');
  });

  test('the phone knows when its compass is wrong', () {
    CompassTrouble? of(int status, double field) =>
        CompassReading.of(heading: 0, status: status, field: field, earth: 44)
            .trouble;
    expect(of(3, 44), isNull);
    expect(of(2, 52), isNull);
    expect(of(1, 44), CompassTrouble.uncalibrated);
    expect(of(3, 90), CompassTrouble.magnet);
    expect(of(3, 20), CompassTrouble.magnet);
  });
}
