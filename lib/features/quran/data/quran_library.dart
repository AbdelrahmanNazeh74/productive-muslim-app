import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/mushaf.dart';
import '../domain/quran_choices.dart';
import '../domain/quran_text.dart';

/// The parts of the Quran that come with the app. Each is read once, away from
/// the screen's own thread.
class QuranLibrary {
  final AssetBundle _bundle;
  QuranLibrary([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  late final Future<Mushaf> mushaf = _read('mushaf', _toMushaf);
  late final Future<QuranText> text = _read('text', _toText);
  late final Future<List<String>> _muyassar = _read('muyassar', _toList);
  late final Future<List<String>> _saheeh = _read('saheeh', _toList);

  /// An explanation or translation that needs no internet.
  Future<String> offline(TafsirBook book, int ayah) async =>
      (await (book == TafsirBook.saheeh ? _saheeh : _muyassar))[ayah];

  Future<T> _read<T>(String name, T Function(Uint8List) parse) async {
    final data = await _bundle.load('assets/quran/$name.json.gz');
    return compute(
        parse, data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }
}

Object? _unpack(Uint8List bytes) => jsonDecode(utf8.decode(gzip.decode(bytes)));

List<String> _toList(Uint8List bytes) =>
    (_unpack(bytes) as List).cast<String>();

QuranText _toText(Uint8List bytes) {
  final m = _unpack(bytes) as Map<String, dynamic>;
  List<String> part(String key) => (m[key] as List).cast<String>();
  return QuranText(
      copy: part('copy'), hafs: part('hafs'), search: part('search'));
}

Mushaf _toMushaf(Uint8List bytes) {
  final m = _unpack(bytes) as Map<String, dynamic>;
  final surahs = <Surah>[];
  for (final s in m['surahs'] as List) {
    final [nameAr, nameEn, ayahs, madani] = s as List;
    surahs.add(Surah(
      number: surahs.length + 1,
      nameAr: nameAr as String,
      nameEn: nameEn as String,
      ayahs: ayahs as int,
      isMadani: madani == 1,
      first: surahs.isEmpty ? 0 : surahs.last.last + 1,
    ));
  }
  return Mushaf(
    surahs: surahs,
    quarters: (m['quarters'] as List).cast<int>(),
    glyphs: [
      for (final ayah in m['glyphs'] as List) (ayah as String).split(' '),
    ],
    pages: [
      for (final page in m['pages'] as List)
        [
          for (final line in page as List)
            switch ((line as List).cast<int>()) {
              [] => const BasmalaLine(),
              [final surah] => SurahTitleLine(surah),
              [final first, final last, final centred] =>
                WordsLine(first, last, isCentred: centred == 1),
              _ => throw const FormatException('Unknown line'),
            },
        ],
    ],
  );
}
