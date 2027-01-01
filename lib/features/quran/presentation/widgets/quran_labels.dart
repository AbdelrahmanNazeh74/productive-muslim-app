import 'package:flutter/widgets.dart';

import '../../../../shared/l10n/labels.dart';
import '../../domain/mushaf.dart';
import '../../domain/quran_choices.dart';
import '../../domain/quran_text.dart';

/// Names and numbers of the mushaf in the language of the screen.
extension QuranLabels on BuildContext {
  String surahName(Surah surah) => isArabic ? surah.nameAr : surah.nameEn;
  String bookName(TafsirBook book) => isArabic ? book.nameAr : book.nameEn;
  String reciterName(Reciter reciter) =>
      isArabic ? reciter.nameAr : reciter.nameEn;
  String pageNumber(int page) => l10n.quranPageNumber(digits(page));
  String juzNumber(int juz) => l10n.quranJuzNumber(digits(juz));

  /// "البقرة: ٢٥٥-٢٥٧"
  String reference(Mushaf mushaf, AyahRange range) =>
      isArabic ? referenceAr(mushaf, range) : referenceEn(mushaf, range);
}
