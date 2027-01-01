import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The colours a page is written in.
enum PageInk {
  tajweed(0),
  tajweedNight(1),
  plain(3),
  plainNight(4);

  const PageInk(this.palette);

  /// Its place among the six palettes of every page font.
  final int palette;

  factory PageInk.of({required bool tajweed, required bool night}) => tajweed
      ? (night ? tajweedNight : PageInk.tajweed)
      : (night ? plainNight : plain);
}

/// Loads the fonts of the mushaf. Every page has a font of its own, in which
/// each word is one drawing with its tajweed colours.
class PageFonts {
  final AssetBundle _bundle;
  PageFonts([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  final _loading = <String, Future<void>>{};
  final _ready = <String>{};

  static String family(int page, PageInk ink) => 'mushaf_${page}_${ink.name}';

  bool isReady(int page, PageInk ink) => _ready.contains(family(page, ink));

  Future<void> load(int page, PageInk ink) {
    final name = family(page, ink);
    return _loading[name] ??= _load(name, page, ink).onError((e, s) {
      // The next attempt starts again.
      _loading.remove(name);
      Error.throwWithStackTrace(e!, s);
    });
  }

  Future<void> _load(String name, int page, PageInk ink) async {
    final file = 'assets/mushaf_fonts/p${'$page'.padLeft(3, '0')}.ttf.gz';
    final packed = await _bundle.load(file);
    final font = await compute(_inColours, (
      packed.buffer.asUint8List(packed.offsetInBytes, packed.lengthInBytes),
      ink.palette
    ));
    await (FontLoader(name)..addFont(Future.value(font))).load();
    _ready.add(name);
  }
}

ByteData _inColours((Uint8List, int) job) =>
    withPalette(Uint8List.fromList(gzip.decode(job.$1)), job.$2);

/// Flutter always draws a colour font with its first palette, so the one that
/// is wanted is put first.
@visibleForTesting
ByteData withPalette(Uint8List font, int palette) {
  final data = ByteData.sublistView(font);
  final tables = data.getUint16(4);
  for (var i = 0; i < tables; i++) {
    final entry = 12 + i * 16;
    if (data.getUint32(entry) != 0x4350414C) continue; // 'CPAL'
    final table = data.getUint32(entry + 8);
    final palettes = data.getUint16(table + 4);
    if (palette < palettes) {
      const starts = 12;
      data.setUint16(
          table + starts, data.getUint16(table + starts + palette * 2));
    }
    return data;
  }
  return data;
}
