import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/adhan_voice.dart';
import '../../features/habits/domain/entities/habit.dart';
import '../../features/prayer/domain/entities/prayer_times.dart';
import '../../features/ramadan/domain/entities/ramadan_entities.dart';
import '../../features/timeline/domain/entities/time_block.dart';
import '../../l10n/app_localizations.dart';

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

const _hijriMonthsAr = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', //
  'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

/// How the person wants dates and times shown. Set once above the app's pages.
class DisplayPrefs extends InheritedWidget {
  final bool use24Hour;
  final bool showHijri;

  /// Here so that a change shows at once; the converter itself applies it.
  final int hijriAdjustment;

  const DisplayPrefs({
    super.key,
    this.use24Hour = false,
    this.showHijri = true,
    this.hijriAdjustment = 0,
    required super.child,
  });

  static const _defaults = DisplayPrefs(child: SizedBox.shrink());

  static DisplayPrefs of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DisplayPrefs>() ?? _defaults;

  @override
  bool updateShouldNotify(DisplayPrefs old) =>
      old.use24Hour != use24Hour ||
      old.showHijri != showHijri ||
      old.hijriAdjustment != hijriAdjustment;
}

/// For code that runs without a screen: notifications and the widget.
String prayerNameIn(AppLocalizations l, PrayerName name) => switch (name) {
      PrayerName.fajr => l.prayerFajr,
      PrayerName.dhuhr => l.prayerDhuhr,
      PrayerName.asr => l.prayerAsr,
      PrayerName.maghrib => l.prayerMaghrib,
      PrayerName.isha => l.prayerIsha,
    };

/// Words, numbers and dates in the language of the screen.
extension LabelContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isArabic => l10n.localeName.startsWith('ar');

  /// Swaps Western digits for Arabic ones on Arabic screens.
  String digits(Object value) {
    final text = '$value';
    if (!isArabic) return text;
    return text.replaceAllMapped(
        RegExp('[0-9]'), (m) => _arabicDigits[int.parse(m[0]!)]);
  }

  /// "2:48 PM", or "14:48" when the person chose the 24-hour clock.
  String time(DateTime t) => digits(DateFormat(
          DisplayPrefs.of(this).use24Hour ? 'HH:mm' : 'h:mm a',
          l10n.localeName)
      .format(t));

  /// "2:48"
  String shortTime(DateTime t) => digits(
      DateFormat(DisplayPrefs.of(this).use24Hour ? 'HH:mm' : 'h:mm',
              l10n.localeName)
          .format(t));

  /// "1 Jan, 2:48 PM"
  String dateAndTime(DateTime t) =>
      '${shortDate(t)}${isArabic ? '،' : ','} ${time(t)}';

  /// "Cairo, Egypt" in the reader's language when it is one of ours.
  String cityName(String saved) {
    final first = saved.split(',').first.trim();
    for (final city in CityConstants.cities) {
      if (city['label'] == first || city['ar'] == first) return labelOf(city);
    }
    return saved;
  }

  String minutes(int m) => digits(l10n.minutesOf(m));
  String hours(int h) => digits(l10n.hoursOf(h));
  String pages(int n) => digits(l10n.pagesOf(n));

  /// How long a goal of [pages] a day takes to finish the Quran's 604 pages.
  String? khatm(int pages) =>
      pages <= 0 ? null : digits(l10n.khatmIn((604 / pages).ceil()));

  /// The name of an entry in app_constants.dart.
  String labelOf(Map<String, dynamic> entry, [String key = 'label']) =>
      entry[isArabic ? (key == 'label' ? 'ar' : '${key}Ar') : key] as String;

  /// "Friday 1 January"
  String longDate(DateTime d) =>
      digits(DateFormat('EEEE d MMMM', l10n.localeName).format(d));

  String shortDate(DateTime d) =>
      digits(DateFormat('d MMM', l10n.localeName).format(d));

  /// "22 Rajab 1448"
  String hijriDate(HijriDate h) => isArabic
      ? digits('${h.day} ${_hijriMonthsAr[h.month - 1]} ${h.year}')
      : '${h.day} ${h.monthName} ${h.year}';

  /// "1h 24m"
  String duration(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    return digits(h == 0
        ? l10n.durMinutes('$m')
        : m == 0
            ? l10n.durHours('$h')
            : l10n.durHoursMinutes('$h', '$m'));
  }

  /// "in 1 hour 38 min". Part of a minute counts as a whole one, so it never
  /// shows zero before the time has come.
  String countdown(Duration left) {
    final minutes = (left.inSeconds / 60).ceil();
    final h = minutes ~/ 60, m = minutes % 60;
    return digits(h == 0
        ? l10n.inMinutes(m)
        : m == 0
            ? l10n.inHours(h)
            : l10n.inHoursMinutes(h, m));
  }

  /// "4 days"
  String days(int n) => digits(l10n.streakDays(n));

  /// "Mon, Tue and Fri"
  String joined(List<String> parts) => parts.length < 2
      ? parts.join()
      : l10n.listAnd(
          parts.sublist(0, parts.length - 1).join(isArabic ? '، ' : ', '),
          parts.last);

  /// Seeded habits are saved in English; the person's own keep their name.
  String habitName(String saved) {
    final name = saved.toLowerCase();
    for (final p in PrayerName.values) {
      if (name == '${p.name} prayer') return l10n.habitPrayerNamed(prayer(p));
    }
    return switch (name) {
      'quran reading' => l10n.seedQuran,
      'morning adhkar' => l10n.seedMorningAdhkar,
      'evening adhkar' => l10n.seedEveningAdhkar,
      'sleep early' => l10n.seedSleepEarly,
      'drink 8 glasses of water' => l10n.seedWater,
      'qaylula nap' => l10n.seedQaylula,
      'workout session' => l10n.seedWorkout,
      'gratitude journal' => l10n.seedGratitude,
      'read / learn' => l10n.seedRead,
      _ => saved,
    };
  }

  String habitCategory(HabitCategory c) => switch (c) {
        HabitCategory.spiritual => l10n.catSpiritual,
        HabitCategory.fitness => l10n.catFitness,
        HabitCategory.health => l10n.catHealth,
        HabitCategory.work => l10n.catWork,
        HabitCategory.personal => l10n.catPersonal,
      };

  String habitTarget(int perWeek) =>
      perWeek >= 7 ? l10n.everyDay : digits(l10n.habitTimesWeek(perWeek));

  String pauseReason(StreakPauseReason r) => switch (r) {
        StreakPauseReason.illness => l10n.excuseIllness,
        StreakPauseReason.travel => l10n.excuseTravel,
        StreakPauseReason.cycle => l10n.excuseCycle,
        StreakPauseReason.ramadan => l10n.excuseRamadan,
        StreakPauseReason.excused || StreakPauseReason.none => l10n.excuseOther,
      };

  String prayer(PrayerName name) => prayerNameIn(l10n, name);

  String adhanVoice(AdhanVoice voice) => switch (voice) {
        AdhanVoice.khalafOne => l10n.adhanKhalafOne,
        AdhanVoice.khalafTwo => l10n.adhanKhalafTwo,
        AdhanVoice.aaqib => l10n.adhanAaqib,
        AdhanVoice.asim => l10n.adhanAsim,
        AdhanVoice.own => l10n.adhanOwn,
        AdhanVoice.phone => l10n.adhanPhone,
      };

  /// What to call a block. Saved blocks carry an English title, so the words
  /// come from the block's type; a workout keeps its own name in English.
  String blockTitle(TimeBlock b) {
    final linked = b.linkedPrayer;
    final saved = withoutEmoji(b.title);
    final lower = saved.toLowerCase();
    bool named(String word) => lower.contains(word);
    return switch (b.type) {
      TimeBlockType.prayer =>
        // The night prayers of Ramadan are not one of the five.
        named('tarawih')
            ? l10n.blockTarawih
            : named('witr')
                ? l10n.blockWitr
                : named('qiyam')
                    ? l10n.blockQiyam
                    : linked == null
                        ? saved
                        : prayer(linked),
      TimeBlockType.prayerBuffer =>
        linked == null ? saved : l10n.blockPrepare(prayer(linked)),
      TimeBlockType.sleep => l10n.blockSleep,
      TimeBlockType.goldenHour => l10n.blockGoldenHour,
      TimeBlockType.work => named('study') ? l10n.blockStudy : l10n.blockWork,
      TimeBlockType.deepWork => l10n.blockDeepWork,
      TimeBlockType.break_ => l10n.blockBreak,
      TimeBlockType.gym => isArabic || saved.isEmpty ? l10n.blockWorkout : saved,
      TimeBlockType.qaylula => l10n.blockQaylula,
      TimeBlockType.quran => l10n.blockQuran,
      TimeBlockType.dhikr =>
        linked == null ? l10n.blockDhikr : l10n.blockDhikrAfter(prayer(linked)),
      TimeBlockType.meal => named('suhoor')
          ? l10n.blockSuhoor
          : named('iftar')
              ? l10n.blockIftar
              : named('breakfast')
                  ? l10n.blockBreakfast
                  : named('lunch')
                      ? l10n.blockLunch
                      : named('dinner')
                          ? l10n.blockDinner
                          : l10n.blockMeal,
      TimeBlockType.freeTime => l10n.blockFreeTime,
      TimeBlockType.morningRoutine => l10n.blockMorning,
      TimeBlockType.eveningRoutine => l10n.blockEvening,
    };
  }

  /// A second line, only where it says something the title does not.
  String? blockSubtitle(TimeBlock b) => switch (b.type) {
        TimeBlockType.prayerBuffer => l10n.blockPrepareSub,
        TimeBlockType.goldenHour => l10n.blockGoldenHourSub,
        TimeBlockType.deepWork => l10n.blockDeepWorkSub,
        TimeBlockType.qaylula => l10n.blockQaylulaSub,
        TimeBlockType.quran => l10n.blockQuranSub,
        TimeBlockType.dhikr => l10n.blockDhikrSub,
        TimeBlockType.freeTime => l10n.blockFreeTimeSub,
        _ => null,
      };
}

/// Saved titles from earlier versions may start with an emoji.
String withoutEmoji(String text) => text
    .replaceAll(
        RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
            unicode: true),
        '')
    .trim();
