/// The explanations and the translation that can be read for each ayah.
enum TafsirBook {
  muyassar('التفسير الميسر', 'Al-Muyassar'),
  saadi('تفسير السعدي', 'As-Saadi', 'ar-tafseer-al-saddi'),
  jalalayn('تفسير الجلالين', 'Al-Jalalayn', 'ar-tafsir-al-jalalayn'),
  ibnKathir('تفسير ابن كثير', 'Ibn Kathir', 'ar-tafsir-ibn-kathir'),
  baghawi('تفسير البغوي', 'Al-Baghawi', 'ar-tafsir-al-baghawi'),
  qurtubi('تفسير القرطبي', 'Al-Qurtubi', 'ar-tafseer-al-qurtubi'),
  tabari('تفسير الطبري', 'At-Tabari', 'ar-tafsir-al-tabari'),
  saheeh('Saheeh International', 'Saheeh International', null, true),
  ibnKathirEn('Ibn Kathir (English)', 'Ibn Kathir (English)',
      'en-tafisr-ibn-kathir', true);

  const TafsirBook(this.nameAr, this.nameEn,
      [this.slug, this.isEnglish = false]);

  final String nameAr;
  final String nameEn;

  /// Its folder in the online collection, or null when it is in the app.
  final String? slug;
  final bool isEnglish;

  bool get isOffline => slug == null;
}

/// Readers on everyayah.com, where every ayah is a file of its own.
enum Reciter {
  husary('محمود خليل الحصري', 'Mahmoud Khalil Al-Husary', 'Husary_128kbps'),
  husaryTeacher('الحصري (المصحف المعلّم)', 'Al-Husary (teaching)',
      'Husary_Muallim_128kbps'),
  minshawi('محمد صديق المنشاوي', 'Mohamed Siddiq Al-Minshawi',
      'Minshawy_Murattal_128kbps'),
  abdulBasit('عبد الباسط عبد الصمد', 'Abdul Basit Abdus Samad',
      'Abdul_Basit_Murattal_192kbps'),
  dosari('ياسر الدوسري', 'Yasser Al-Dosari', 'Yasser_Ad-Dussary_128kbps'),
  alafasy('مشاري راشد العفاسي', 'Mishary Rashid Alafasy', 'Alafasy_128kbps'),
  muaiqly('ماهر المعيقلي', 'Maher Al-Muaiqly', 'MaherAlMuaiqly128kbps'),
  ghamdi('سعد الغامدي', 'Saad Al-Ghamdi', 'Ghamadi_40kbps');

  const Reciter(this.nameAr, this.nameEn, this.folder);

  final String nameAr;
  final String nameEn;
  final String folder;

  Uri recording(int surah, int ayah) {
    String three(int n) => '$n'.padLeft(3, '0');
    return Uri.https(
        'everyayah.com', '/data/$folder/${three(surah)}${three(ayah)}.mp3');
  }
}
