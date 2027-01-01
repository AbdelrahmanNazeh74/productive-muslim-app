import 'mushaf.dart';
import 'search_form.dart';

/// The words of the Quran, in the three ways the app needs them.
class QuranText {
  /// Standard letters that look right in every app, for copying.
  final List<String> copy;

  /// For the Uthmanic Hafs font, where one ayah stands alone.
  final List<String> hafs;

  /// What [searchForm] leaves of the everyday spelling.
  final List<String> search;

  const QuranText(
      {required this.copy, required this.hafs, required this.search});

  /// The ayahs that contain what was typed. Empty below two letters.
  List<int> find(String typed) {
    final query = searchForm(typed);
    if (query.length < 2) return const [];
    return [
      for (var i = 0; i < search.length; i++)
        if (search[i].contains(query)) i,
    ];
  }
}

const _digits = '٠١٢٣٤٥٦٧٨٩';

String arabicNumber(int n) =>
    '$n'.split('').map((d) => _digits[int.parse(d)]).join();

/// Reads "2:255", "٢:٢٥٥" and "البقرة 255" as an ayah. Null for other text.
int? ayahFromReference(Mushaf mushaf, String typed) {
  final text = typed
      .trim()
      .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${_digits.indexOf(m[0]!)}');
  final match = RegExp(r'^(.+?)[\s:/،,-]+(\d{1,3})$').firstMatch(text);
  if (match == null) return null;
  final surah = switch (int.tryParse(match[1]!)) {
    final number? => mushaf.surahs.where((s) => s.number == number),
    null => mushaf.surahs.where((s) => isNamed(s, match[1]!, whole: true)),
  }
      .firstOrNull;
  final ayah = int.parse(match[2]!);
  if (surah == null || ayah < 1 || ayah > surah.ayahs) return null;
  return surah.first + ayah - 1;
}

/// A page number typed on its own.
int? pageFromText(String typed) {
  final page = int.tryParse(typed
      .trim()
      .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${_digits.indexOf(m[0]!)}'));
  return page != null && page >= 1 && page <= pageCount ? page : null;
}

String _latin(String text) =>
    text.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

/// Whether [typed] is the name of [surah], or the start of it. "سورة" and "ال"
/// may be left out.
bool isNamed(Surah surah, String typed, {bool whole = false}) {
  bool fits(String name, String query) =>
      query.isNotEmpty && (whole ? name == query : name.startsWith(query));
  String bare(String name) =>
      name.startsWith('ال') && name.length > 3 ? name.substring(2) : name;

  final arabic = searchForm(typed).replaceFirst(RegExp('^سوره '), '');
  final name = searchForm(surah.nameAr);
  if (fits(name, arabic) || fits(bare(name), bare(arabic))) return true;
  final english = _latin(typed);
  return fits(_latin(surah.nameEn), english) ||
      fits(_latin(surah.nameEn.split('-').last), english);
}

/// "﴿…﴾ [البقرة: 255-257]". Always in Arabic, like the ayahs themselves.
String copyOf(Mushaf mushaf, QuranText text, AyahRange range) {
  final ayahs = [for (var i = range.first; i <= range.last; i++) i];
  final single = ayahs.length == 1;
  final body = single
      ? text.copy[range.first]
      : ayahs
          .map((i) =>
              '${text.copy[i]} (${arabicNumber(mushaf.numberInSurah(i))})')
          .join(' ');
  return '﴿$body﴾ [${referenceAr(mushaf, range)}]';
}

String referenceAr(Mushaf mushaf, AyahRange range) =>
    _reference(mushaf, range, (s) => s.nameAr, arabicNumber);

String referenceEn(Mushaf mushaf, AyahRange range) =>
    _reference(mushaf, range, (s) => s.nameEn, (n) => '$n');

String _reference(Mushaf mushaf, AyahRange range, String Function(Surah) name,
    String Function(int) number) {
  final from = mushaf.surahOf(range.first), to = mushaf.surahOf(range.last);
  final first = number(mushaf.numberInSurah(range.first));
  final last = number(mushaf.numberInSurah(range.last));
  if (from != to) return '${name(from)}: $first - ${name(to)}: $last';
  return range.length == 1
      ? '${name(from)}: $first'
      : '${name(from)}: $first-$last';
}
