import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/mushaf.dart';
import '../domain/quran_choices.dart';
import 'quran_library.dart';

/// The explanation could not be fetched.
class TafsirUnavailable implements Exception {
  const TafsirUnavailable();
}

class TafsirSource {
  /// The same public collection at two addresses, for when one is down. The
  /// version is fixed, so the text can't change unseen.
  static const _addresses = [
    'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@v1.4.0/tafsir',
    'https://raw.githubusercontent.com/spa5k/tafsir_api/v1.4.0/tafsir',
  ];
  static const _patience = Duration(seconds: 12);

  final QuranLibrary _library;
  final HttpClient Function() _client;
  final _read = <(TafsirBook, int), String?>{};

  TafsirSource(this._library, {HttpClient Function()? client})
      : _client = client ?? HttpClient.new;

  /// What [book] says about an ayah. Null when it has no words of its own for
  /// it, because it was explained with the one before.
  Future<String?> read(TafsirBook book, int ayah) async {
    final slug = book.slug;
    if (slug == null) return _library.offline(book, ayah);
    final key = (book, ayah);
    if (_read.containsKey(key)) return _read[key];
    final mushaf = await _library.mushaf;
    return _read[key] = await _fetch('$slug/${_path(mushaf, ayah)}');
  }

  static String _path(Mushaf mushaf, int ayah) =>
      '${mushaf.surahOf(ayah).number}/${mushaf.numberInSurah(ayah)}.json';

  Future<String?> _fetch(String path) async {
    final client = _client()..connectionTimeout = _patience;
    try {
      for (final address in _addresses) {
        try {
          final text = await _get(client, Uri.parse('$address/$path'))
              .timeout(_patience);
          return text;
        } on Exception {
          continue;
        }
      }
      throw const TafsirUnavailable();
    } finally {
      client.close(force: true);
    }
  }

  Future<String?> _get(HttpClient client, Uri address) async {
    final answer = await (await client.getUrl(address)).close();
    if (answer.statusCode == HttpStatus.notFound) return null;
    if (answer.statusCode != HttpStatus.ok) throw const TafsirUnavailable();
    final body = await answer.transform(utf8.decoder).join();
    final text = (jsonDecode(body) as Map<String, dynamic>)['text'] as String;
    return text.trim().isEmpty ? null : text.trim();
  }
}
