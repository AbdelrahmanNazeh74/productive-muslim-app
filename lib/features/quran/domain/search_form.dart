/// Arabic the way the search compares it: no marks, and letters that people
/// swap when typing written as one. `tool/mushaf/build_data.py` does the same
/// to the ayahs.
String searchForm(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final mark = (rune >= 0x0610 && rune <= 0x061A) ||
        (rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        rune == 0x0640 ||
        (rune >= 0x06D6 && rune <= 0x06ED);
    if (mark) continue;
    out.write(switch (String.fromCharCode(rune)) {
      'أ' || 'إ' || 'آ' || 'ٱ' => 'ا',
      'ى' || 'ئ' => 'ي',
      'ة' => 'ه',
      'ؤ' => 'و',
      final other => other,
    });
  }
  return out.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}
