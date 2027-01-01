/// Checks the Quran files that ship with the app, against facts known from any
/// printed Madinah mushaf.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/features/quran/data/page_fonts.dart';
import 'package:productive_muslim/features/quran/data/quran_library.dart';
import 'package:productive_muslim/features/quran/domain/mushaf.dart';
import 'package:productive_muslim/features/quran/domain/quran_choices.dart';
import 'package:productive_muslim/features/quran/domain/quran_marks.dart';
import 'package:productive_muslim/features/quran/domain/quran_text.dart';
import 'package:productive_muslim/features/quran/domain/search_form.dart';
import 'package:productive_muslim/features/quran/presentation/cubit/recitation_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final library = QuranLibrary();
  late Mushaf mushaf;
  late QuranText text;

  setUpAll(() async {
    mushaf = await library.mushaf;
    text = await library.text;
  });

  int at(int surah, int ayah) => mushaf.surahs[surah - 1].first + ayah - 1;

  group('the pages', () {
    test('hold every ayah of the 114 surahs', () {
      expect(mushaf.surahs, hasLength(114));
      expect(mushaf.surahs.fold(0, (n, s) => n + s.ayahs), ayahCount);
      expect(mushaf.surahs.last.last, ayahCount - 1);
      var next = 1;
      for (var page = 1; page <= pageCount; page++) {
        final lines = mushaf.linesOf(page);
        expect(lines, hasLength(page <= 2 ? 8 : 15), reason: 'page $page');
        for (final line in lines.whereType<WordsLine>()) {
          expect(line.first, next, reason: 'page $page');
          next = line.last + 1;
        }
      }
      expect(next, 83669);
    });

    test('name each surah once, with a basmala for all but two', () {
      final lines = [
        for (var page = 1; page <= pageCount; page++) ...mushaf.linesOf(page),
      ];
      expect(lines.whereType<SurahTitleLine>().map((l) => l.surah),
          [for (var i = 1; i <= 114; i++) i]);
      expect(lines.whereType<BasmalaLine>(), hasLength(112));
    });

    test('open where the printed ones do', () {
      expect(mushaf.pageOf(at(2, 255)), 42);
      expect(mushaf.pageOf(at(18, 1)), 293);
      expect(mushaf.pageOf(at(36, 1)), 440);
      expect(mushaf.pageOf(at(67, 1)), 562);
      expect(mushaf.pageOf(at(114, 6)), 604);
      expect(mushaf.firstAyahOf(50), at(3, 1));
      expect(mushaf.lastAyahOf(49), at(2, 286));
    });

    test('find the page every ayah starts on', () {
      var page = 1;
      for (var ayah = 0; ayah < ayahCount; ayah++) {
        final found = mushaf.pageOf(ayah);
        expect(found, inInclusiveRange(page, page + 1));
        page = found;
      }
      expect(page, pageCount);
    });

    test('begin the juz where they begin', () {
      expect(mushaf.firstOfJuz(1), 0);
      expect(mushaf.firstOfJuz(2), at(2, 142));
      expect(mushaf.firstOfJuz(15), at(17, 1));
      expect(mushaf.firstOfJuz(30), at(78, 1));
      expect(mushaf.juzOf(at(78, 1) - 1), 29);
      expect(mushaf.juzOf(ayahCount - 1), 30);
    });
  });

  group('the text', () {
    test('is complete in all three forms', () {
      for (final form in [text.copy, text.hafs, text.search]) {
        expect(form, hasLength(ayahCount));
        expect(form.every((ayah) => ayah.trim().isNotEmpty), isTrue);
      }
    });

    test('comes with an explanation and a translation for each ayah', () async {
      expect(await library.offline(TafsirBook.muyassar, at(2, 255)),
          contains('آية الكرسي'));
      expect(await library.offline(TafsirBook.saheeh, at(1, 2)),
          contains('praise'));
      for (final book in [TafsirBook.muyassar, TafsirBook.saheeh]) {
        for (var ayah = 0; ayah < ayahCount; ayah += 97) {
          expect(await library.offline(book, ayah), isNotEmpty);
        }
        expect(await library.offline(book, ayahCount - 1), isNotEmpty);
      }
    });

    test('is found with or without marks and hamzas', () {
      expect(
          text.find('الله لا إله إلا هو الحي القيوم'), [at(2, 255), at(3, 2)]);
      expect(text.find('اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ'),
          [at(2, 255), at(3, 2)]);
      expect(text.find('فبأي آلاء ربكما تكذبان'), hasLength(31));
      expect(text.find('ا'), isEmpty);
      expect(searchForm('  ٱلْمُؤْمِنُونَ '), 'المومنون');
    });

    test('knows the ways people name an ayah', () {
      for (final typed in ['2:255', '٢:٢٥٥', 'البقرة 255', 'Baqarah 255']) {
        expect(ayahFromReference(mushaf, typed), at(2, 255), reason: typed);
      }
      expect(ayahFromReference(mushaf, 'سورة آل عمران ٢'), at(3, 2));
      expect(ayahFromReference(mushaf, '1:8'), isNull);
      expect(ayahFromReference(mushaf, '115:1'), isNull);
      expect(pageFromText('٦٠٤'), 604);
      expect(pageFromText('605'), isNull);
      expect(isNamed(mushaf.surahs[17], 'كهف'), isTrue);
      expect(isNamed(mushaf.surahs[17], 'al-kah'), isTrue);
      expect(isNamed(mushaf.surahs[17], 'مريم'), isFalse);
    });
  });

  group('a copy', () {
    test('of one ayah has its reference', () {
      final copy = copyOf(mushaf, text, AyahRange.single(at(112, 1)));
      expect(copy, startsWith('﴿قُلْ هُوَ'));
      expect(copy, endsWith('﴾ [الإخلاص: ١]'));
    });

    test('of several numbers each of them', () {
      final copy = copyOf(mushaf, text, AyahRange(at(112, 1), at(112, 4)));
      expect(RegExp(r'\([١٢٣٤]\)').allMatches(copy), hasLength(4));
      expect(copy, endsWith('[الإخلاص: ١-٤]'));
    });

    test('over two surahs names both', () {
      expect(copyOf(mushaf, text, AyahRange(at(113, 5), at(114, 1))),
          endsWith('[الفلق: ٥ - الناس: ١]'));
    });
  });

  test('tapping grows, shortens and clears a selection', () {
    const three = AyahRange(10, 12);
    expect(three.tapped(15), const AyahRange(10, 15));
    expect(three.tapped(7), const AyahRange(7, 12));
    expect(three.tapped(11), const AyahRange(10, 11));
    expect(three.tapped(12), const AyahRange(10, 11));
    expect(const AyahRange.single(10).tapped(10), isNull);
  });

  test('marks from a newer version or a damaged file do no harm', () {
    expect(QuranMarks.fromJson(const {}), const QuranMarks());
    expect(
        QuranMarks.fromJson(const {
          'page': 900,
          'bookmarks': [5, -1, 'x', 6236],
          'reciter': 'someone new',
        }),
        const QuranMarks(bookmarks: [5]));
    const marks = QuranMarks(
        page: 293,
        bookmarks: [1, 2],
        tajweed: false,
        book: TafsirBook.saadi,
        reciter: Reciter.dosari);
    expect(QuranMarks.fromJson(marks.toJson()), marks);
  });

  group('a recitation', () {
    List<(int, int, int)> queue(int from, int to) =>
        RecitationCubit.queueFor(mushaf, AyahRange(from, to));

    test('opens a surah with the basmala', () {
      expect(queue(at(112, 4), at(113, 1)), [
        (at(112, 4), 112, 4),
        (at(113, 1), 1, 1),
        (at(113, 1), 113, 1),
      ]);
    });

    test('but not Al-Fatihah, which has it, or At-Tawbah, which has none', () {
      expect(queue(0, 0), [(0, 1, 1)]);
      expect(queue(at(9, 1), at(9, 1)), [(at(9, 1), 9, 1)]);
    });

    test('has one address for each ayah', () {
      expect('${Reciter.husary.recording(2, 255)}',
          'https://everyayah.com/data/Husary_128kbps/002255.mp3');
    });
  });

  test('every page font is there and takes each of its colours', () {
    for (var page = 1; page <= pageCount; page++) {
      final file =
          File('assets/mushaf_fonts/p${'$page'.padLeft(3, '0')}.ttf.gz');
      expect(file.existsSync(), isTrue, reason: 'page $page');
    }
    final font = Uint8List.fromList(
        gzip.decode(File('assets/mushaf_fonts/p050.ttf.gz').readAsBytesSync()));
    final palettes = {
      for (final ink in PageInk.values)
        _firstPalette(withPalette(Uint8List.fromList(font), ink.palette)),
    };
    expect(palettes, hasLength(PageInk.values.length));
  });
}

/// The colours a font starts with, as text.
String _firstPalette(ByteData font) {
  for (var i = 0; i < font.getUint16(4); i++) {
    final entry = 12 + i * 16;
    if (font.getUint32(entry) != 0x4350414C) continue;
    final table = font.getUint32(entry + 8);
    final colours =
        table + font.getUint32(table + 8) + font.getUint16(table + 12) * 4;
    return [
      for (var c = 0; c < font.getUint16(table + 2); c++)
        font.getUint32(colours + c * 4),
    ].join(',');
  }
  return '';
}
