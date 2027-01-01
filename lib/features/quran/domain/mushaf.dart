import 'package:equatable/equatable.dart';

/// Ayahs are counted through the whole Quran, from 0 to 6235, and words from 1
/// to 83668, where each ayah's numbered end mark counts as its last word.
const ayahCount = 6236;
const pageCount = 604;

class Surah extends Equatable {
  final int number;
  final String nameAr;
  final String nameEn;
  final int ayahs;
  final bool isMadani;

  /// Its first ayah in the whole Quran.
  final int first;

  const Surah({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.ayahs,
    required this.isMadani,
    required this.first,
  });

  int get last => first + ayahs - 1;

  @override
  List<Object?> get props => [number];
}

/// One of the lines of a printed page.
sealed class MushafLine {
  const MushafLine();
}

class SurahTitleLine extends MushafLine {
  final int surah;
  const SurahTitleLine(this.surah);
}

class BasmalaLine extends MushafLine {
  const BasmalaLine();
}

class WordsLine extends MushafLine {
  final int first;
  final int last;

  /// Ends of surahs and the two opening pages are centred; every other line
  /// fills the width.
  final bool isCentred;
  const WordsLine(this.first, this.last, {this.isCentred = false});
}

/// Ayahs that follow each other.
class AyahRange extends Equatable {
  final int first;
  final int last;
  const AyahRange(this.first, this.last) : assert(first <= last);
  const AyahRange.single(int ayah) : this(ayah, ayah);

  /// Both ends, in whichever order they were touched.
  factory AyahRange.between(int a, int b) =>
      a <= b ? AyahRange(a, b) : AyahRange(b, a);

  int get length => last - first + 1;
  bool contains(int ayah) => ayah >= first && ayah <= last;

  /// What tapping [ayah] makes of this selection: it grows to an ayah outside
  /// and ends at one inside. Tapping a lone ayah again clears it.
  AyahRange? tapped(int ayah) {
    if (ayah < first) return AyahRange(ayah, last);
    if (ayah > last) return AyahRange(first, ayah);
    if (length == 1) return null;
    return AyahRange(first, ayah == last ? last - 1 : ayah);
  }

  @override
  List<Object?> get props => [first, last];
}

/// The Madinah mushaf: what stands on each line of its 604 pages.
class Mushaf {
  final List<List<MushafLine>> _pages;
  final List<List<String>> _glyphs;
  final List<Surah> surahs;

  /// First ayah of each of the 240 quarters of a hizb. Eight make a juz.
  final List<int> quarters;

  /// The first word of each ayah.
  final List<int> _firstWord;

  /// The first ayah that starts on each page or runs on to it.
  final List<int> _firstAyah;

  Mushaf._(this._pages, this._glyphs, this.surahs, this.quarters,
      this._firstWord, this._firstAyah);

  factory Mushaf({
    required List<List<MushafLine>> pages,
    required List<List<String>> glyphs,
    required List<Surah> surahs,
    required List<int> quarters,
  }) {
    final firstWord = <int>[];
    var word = 1;
    for (final ayah in glyphs) {
      firstWord.add(word);
      word += ayah.length;
    }
    return Mushaf._(pages, glyphs, surahs, quarters, firstWord, [
      for (final page in pages)
        _lastAtOrBefore(firstWord, page.whereType<WordsLine>().first.first),
    ]);
  }

  /// The index of the last entry of [sorted] that is not above [value].
  static int _lastAtOrBefore(List<int> sorted, int value) {
    var low = 0, high = sorted.length - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (sorted[middle] <= value) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  List<MushafLine> linesOf(int page) => _pages[page - 1];

  int ayahOfWord(int word) => _lastAtOrBefore(_firstWord, word);

  /// How the page's own font writes a word.
  String glyphOf(int word) {
    final ayah = ayahOfWord(word);
    return _glyphs[ayah][word - _firstWord[ayah]];
  }

  /// The page an ayah starts on.
  int pageOf(int ayah) {
    final page = _lastAtOrBefore(_firstAyah, ayah);
    // An ayah that only runs on to a page started on an earlier one.
    var at = page;
    while (at > 0 &&
        _pages[at].whereType<WordsLine>().first.first > _firstWord[ayah]) {
      at--;
    }
    return at + 1;
  }

  /// Where the page opens: the first ayah that has words on it.
  int firstAyahOf(int page) => _firstAyah[page - 1];

  int lastAyahOf(int page) =>
      ayahOfWord(_pages[page - 1].whereType<WordsLine>().last.last);

  Surah surahOf(int ayah) => surahs.lastWhere((s) => s.first <= ayah);

  int numberInSurah(int ayah) => ayah - surahOf(ayah).first + 1;

  /// From 1 to 30.
  int juzOf(int ayah) => _lastAtOrBefore(quarters, ayah) ~/ 8 + 1;
  int firstOfJuz(int juz) => quarters[(juz - 1) * 8];

  /// The surah named at the top of a page: the one that is being read there.
  Surah surahOfPage(int page) => surahOf(firstAyahOf(page));
}
