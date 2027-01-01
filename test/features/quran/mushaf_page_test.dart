import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/di/app_dependencies.dart';
import 'package:productive_muslim/features/quran/data/page_fonts.dart';
import 'package:productive_muslim/features/quran/data/quran_marks_store.dart';
import 'package:productive_muslim/features/quran/domain/mushaf.dart';
import 'package:productive_muslim/features/quran/domain/quran_choices.dart';
import 'package:productive_muslim/features/quran/domain/quran_marks.dart';
import 'package:productive_muslim/features/quran/domain/quran_text.dart';
import 'package:productive_muslim/features/quran/presentation/pages/quran_page.dart';
import 'package:productive_muslim/features/quran/presentation/widgets/mushaf_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_app.dart';

/// The Quran was loaded outside the test's own clock, so what waits for it
/// needs a moment of real time.
Future<void> settle(WidgetTester tester) async {
  final waiting = find.byType(CircularProgressIndicator);
  for (var i = 0; i < 2 || (i < 200 && waiting.evaluate().isNotEmpty); i++) {
    await tester.pump(const Duration(milliseconds: 400));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
  }
  await tester.pumpAndSettle();
}

/// Set to a folder to look at the screens: `SHOTS=/tmp/shots flutter test ...`.
final _shots = Platform.environment['SHOTS'];

void main() {
  late Mushaf mushaf;
  late QuranText text;
  String? copied;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    mushaf = await AppDependencies.quran.mushaf;
    text = await AppDependencies.quran.text;
    await AppDependencies.quran.offline(TafsirBook.muyassar, 0);
    for (final ink in [PageInk.tajweed, PageInk.tajweedNight]) {
      for (final page in [1, 41, 42, 43, 603, 604]) {
        await AppDependencies.pageFonts.load(page, ink);
      }
    }
    // With the real fonts, lines are as long as on a phone.
    for (final (family, file) in [
      (hafsFont, 'assets/mushaf_fonts/UthmanicHafs.ttf'),
      ('Alexandria', 'assets/fonts/Alexandria.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(file))).load();
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppDependencies.quranMarks =
        QuranMarksStore(await SharedPreferences.getInstance());
    copied = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
  });

  int at(int surah, int ayah) => mushaf.surahs[surah - 1].first + ayah - 1;

  final screen = GlobalKey();

  Future<void> shoot(WidgetTester tester, String name) async {
    if (_shots == null) return;
    await tester.runAsync(() async {
      final box =
          screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> start(
    WidgetTester tester, {
    QuranMarks marks = const QuranMarks(page: 42),
    Locale locale = const Locale('ar'),
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    useScreen(tester);
    await AppDependencies.quranMarks.save(marks);
    await tester.pumpWidget(RepaintBoundary(
      key: screen,
      child: localizedApp(
          locale: locale, themeMode: themeMode, home: const QuranPage()),
    ));
    await settle(tester);
  }

  Future<void> openMushaf(WidgetTester tester) async {
    await tester.tap(find.bySubtype<FilledButton>());
    await settle(tester);
  }

  /// The middle of the first line that [ayah] is on.
  Offset placeOf(WidgetTester tester, int ayah) {
    final sheet = find.byType(MushafSheet);
    final widget = tester.widget<MushafSheet>(sheet);
    final layout = PageLayout(mushaf, widget.page, tester.getSize(sheet),
        widget.ink, MushafColors.day);
    return tester.getTopLeft(sheet) +
        layout.boxesOf(AyahRange.single(ayah)).first.center;
  }

  testWidgets('a long press and a tap select ayahs, and copy takes them',
      (tester) async {
    await start(tester);
    await shoot(tester, 'index_ar');
    await openMushaf(tester);
    await shoot(tester, 'reader_ar');

    await tester.longPressAt(placeOf(tester, at(2, 255)));
    await settle(tester);
    expect(find.text('البقرة: ٢٥٥'), findsOneWidget);
    await shoot(tester, 'selected_one');

    await tester.tapAt(placeOf(tester, at(2, 254)));
    await settle(tester);
    expect(find.text('البقرة: ٢٥٤-٢٥٥ · آيتان'), findsOneWidget);

    await tester.tap(find.text('نسخ'));
    await settle(tester);
    for (final ayah in [at(2, 254), at(2, 255)]) {
      expect(copied, contains(text.copy[ayah]));
    }
    expect(copied, endsWith('[البقرة: ٢٥٤-٢٥٥]'));
    expect(find.text('نسخ'), findsNothing);
  });

  testWidgets('holding and dragging selects up to the finger', (tester) async {
    await start(tester, locale: const Locale('en'));
    await openMushaf(tester);
    final finger = await tester.startGesture(placeOf(tester, at(2, 255)));
    await tester.pump(const Duration(milliseconds: 700));
    await finger.moveTo(placeOf(tester, at(2, 256)));
    await tester.pump();
    await finger.up();
    await settle(tester);
    expect(find.text('Al-Baqarah: 255-256 · 2 ayahs'), findsOneWidget);
    await shoot(tester, 'selected_two_en');
  });

  testWidgets('a selection goes on over the page', (tester) async {
    await start(tester, locale: const Locale('en'));
    await openMushaf(tester);
    await tester.longPressAt(placeOf(tester, at(2, 256)));
    await settle(tester);
    // Pages turn from left to right.
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
    await settle(tester);
    expect(AppDependencies.quranMarks.load().page, 43);
    await tester.tapAt(placeOf(tester, at(2, 257)));
    await settle(tester);
    expect(find.text('Al-Baqarah: 256-257 · 2 ayahs'), findsOneWidget);
  });

  testWidgets('back lets go of the selection before it leaves', (tester) async {
    await start(tester, locale: const Locale('en'));
    await openMushaf(tester);
    await tester.longPressAt(placeOf(tester, at(2, 255)));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Copy'), findsNothing);
    expect(find.byType(MushafSheet), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(MushafSheet), findsNothing);
  });

  testWidgets('the tafsir opens for the ayah and moves to the next',
      (tester) async {
    await start(tester);
    await openMushaf(tester);
    await tester.longPressAt(placeOf(tester, at(2, 255)));
    await settle(tester);
    await tester.tap(find.text('التفسير'));
    await settle(tester);
    expect(find.textContaining('آية الكرسي'), findsOneWidget);
    await shoot(tester, 'tafsir');
    await tester.tap(find.text('نسخ').last);
    await settle(tester);
    expect(copied, contains('التفسير الميسر:\n'));

    await tester.tap(find.byTooltip('الآية التالية'));
    await settle(tester);
    expect(find.textContaining('آية الكرسي'), findsNothing);
  });

  testWidgets('a bookmark is listed and leads back to its page',
      (tester) async {
    await start(tester);
    await openMushaf(tester);
    await tester.longPressAt(placeOf(tester, at(2, 255)));
    await settle(tester);
    await tester.tap(find.text('علامة'));
    await settle(tester);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('العلامات'));
    await settle(tester);
    await shoot(tester, 'bookmarks');
    await tester.tap(find.textContaining('البقرة: ٢٥٥'));
    await settle(tester);
    expect(tester.widget<MushafSheet>(find.byType(MushafSheet)).page, 42);
  });

  testWidgets('the search finds words without their marks', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('ابحث في القرآن'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'لا اكراه في الدين');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(find.text('نتيجة واحدة'), findsOneWidget);
    await shoot(tester, 'search');
    await tester.tap(find.textContaining('البقرة: ٢٥٦'));
    await settle(tester);
    expect(tester.widget<MushafSheet>(find.byType(MushafSheet)).page, 42);
  });

  testWidgets('the last page opens, by night too', (tester) async {
    await start(tester,
        marks: const QuranMarks(page: 604), themeMode: ThemeMode.dark);
    await shoot(tester, 'index_night');
    await openMushaf(tester);
    await shoot(tester, 'reader_night');
    await tester.tap(find.byTooltip('خيارات المصحف'));
    await settle(tester);
    expect(find.text('قلقلة'), findsOneWidget);
    await shoot(tester, 'options_night');
  });

  testWidgets('large text on a small phone fits', (tester) async {
    await start(tester, locale: const Locale('en'));
    useScreen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    await openMushaf(tester);
    await shoot(tester, 'small');
    await tester.longPressAt(placeOf(tester, at(2, 255)));
    await settle(tester);
    await tester.tap(find.text('Tafsir'));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
