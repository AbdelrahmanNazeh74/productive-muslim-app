// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'بين الصلوات';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabHabits => 'العادات';

  @override
  String get tabAnalytics => 'التحليلات';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get tabTimeline => 'الجدول اليومي';

  @override
  String get tabRamadan => 'رمضان';

  @override
  String get tabProfile => 'الملف الشخصي';

  @override
  String get onboardingWelcomeTitle => 'السلام عليكم';

  @override
  String get onboardingWelcomeSubtitle => 'لنبني حياتك الإسلامية المنتجة';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingOccupation => 'المهنة';

  @override
  String get onboardingWorkSchedule => 'جدول العمل';

  @override
  String get onboardingPrayerSettings => 'مواقيت الصلاة';

  @override
  String get onboardingFitnessGoals => 'أهداف اللياقة';

  @override
  String get onboardingSleepQuran => 'النوم والقرآن';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get prayerTimesTitle => 'مواقيت الصلاة';

  @override
  String get profileTitle => 'تعديل الملف الشخصي';

  @override
  String get buttonSave => 'حفظ';

  @override
  String get buttonCancel => 'إلغاء';

  @override
  String get buttonContinue => 'متابعة';

  @override
  String get buttonDone => 'تم';

  @override
  String get buttonRetry => 'إعادة المحاولة';

  @override
  String get buttonBack => 'رجوع';

  @override
  String get buttonSkip => 'تخطي';

  @override
  String get buttonSignOut => 'تسجيل الخروج';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerNext => 'الصلاة القادمة';

  @override
  String get todaySchedule => 'جدول اليوم';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get markComplete => 'تمييز كمكتمل';

  @override
  String get timeRemaining => 'الوقت المتبقي';

  @override
  String get myHabits => 'عاداتي';

  @override
  String get weeklyScore => 'النتيجة الأسبوعية';

  @override
  String get habitCompleted => 'تم اليوم';

  @override
  String get habitMissed => 'فائت';

  @override
  String get habitExcellent => 'ممتاز';

  @override
  String habitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام متواصلة',
      many: '$count يوماً متواصلاً',
      few: '$count أيام متواصلة',
      two: 'يومان متواصلان',
      one: 'يوم واحد متواصل',
      zero: 'لا أيام',
    );
    return '$_temp0';
  }

  @override
  String get ramadanMode => 'وضع رمضان';

  @override
  String get suhoor => 'السحور';

  @override
  String get iftar => 'الإفطار';

  @override
  String get tarawih => 'التراويح';

  @override
  String get timeToIftar => 'الوقت حتى الإفطار';

  @override
  String get language => 'اللغة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get systemDefault => 'إعداد الجهاز';

  @override
  String get signInWithGoogle => 'المتابعة مع Google';

  @override
  String get continueAsGuest => 'المتابعة كضيف';

  @override
  String get cloudBackup => 'النسخ الاحتياطي';

  @override
  String get backUpNow => 'نسخ احتياطي الآن';

  @override
  String get lastBackup => 'آخر نسخة احتياطية';

  @override
  String get analyticsOverview => 'نظرة عامة';

  @override
  String get analyticsPrayers => 'الصلوات';

  @override
  String get analyticsHabits => 'العادات';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get last3Months => 'آخر 3 أشهر';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get errorGeneric => 'حدث خطأ ما';

  @override
  String get locationNotSet => 'الموقع غير مُحدَّد — يرجى تحديثه من الإعدادات.';

  @override
  String get minutes => 'د';

  @override
  String get hours => 'س';

  @override
  String get splashTagline => 'توازن. عبادة. نمو.';

  @override
  String get errorLocationPermission =>
      'تم رفض إذن الموقع. يرجى تفعيله من الإعدادات.';

  @override
  String get errorLocationDisabled =>
      'خدمات الموقع معطّلة. يرجى تفعيل الموقع من الإعدادات.';

  @override
  String get errorLocationTimeout =>
      'انتهت مهلة طلب الموقع. يرجى المحاولة مجدداً.';

  @override
  String get errorCouldNotGetLocation =>
      'تعذّر الحصول على موقعك. يرجى المحاولة مجدداً.';

  @override
  String get onboardingNameGenderRequired =>
      'يرجى إدخال اسمك (حرفان على الأقل) وتحديد جنسك.';

  @override
  String get onboardingOccupationRequired => 'يرجى تحديد مهنتك.';

  @override
  String get onboardingWorkScheduleRequired =>
      'يرجى تحديد يوم عمل واحد على الأقل ونطاق زمني صحيح.';

  @override
  String get onboardingLocationRequired =>
      'اضغط على \'استخدام موقعي\' لجلب إحداثياتك قبل المتابعة.';

  @override
  String get onboardingFieldsRequired => 'يرجى إكمال جميع الحقول المطلوبة.';

  @override
  String get profileSavedSuccess => 'تم حفظ الملف الشخصي بنجاح';

  @override
  String get backupSuccess => 'اكتملت النسخة الاحتياطية';

  @override
  String get backupFailed => 'فشلت النسخة الاحتياطية. يرجى المحاولة مجدداً.';

  @override
  String get backupInProgress => 'جارٍ النسخ الاحتياطي…';

  @override
  String get noHabitsYet => 'لا توجد عادات بعد';

  @override
  String get noHabitsMessage =>
      'اضغط + لإضافة أول عادة، أو سنقترح عادات روحية من ملفك الشخصي.';

  @override
  String get addHabit => 'إضافة عادة';

  @override
  String get editHabit => 'تعديل العادة';

  @override
  String get newHabit => 'عادة جديدة';

  @override
  String get addNewHabit => 'إضافة عادة جديدة';

  @override
  String get excuseToday => 'عذر اليوم؟';

  @override
  String get excuseTodayMessage =>
      'سيتم الحفاظ على سلسلة أيامك لكن اليوم لن يُحسب ضمنها.';

  @override
  String get allStreaks => 'جميع السلاسل';

  @override
  String get todayHabits => 'عادات اليوم';

  @override
  String get weeklyScoreTab => 'النتيجة الأسبوعية';

  @override
  String get ramadanMubarak => 'رمضان مبارك';

  @override
  String get enableRamadanMode => 'تفعيل';

  @override
  String get disableRamadanMode => 'تعطيل';

  @override
  String get ramadanModeDisableTitle => 'تعطيل وضع رمضان؟';

  @override
  String get ramadanModeDisableMessage =>
      'سيعود جدولك إلى الجدول اليومي المعتاد.';

  @override
  String get signOutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get signOutConfirmMessage =>
      'ستعود إلى شاشة تسجيل الدخول. بياناتك محفوظة في حسابك، وتفتح من جديد عندما تسجل الدخول.';

  @override
  String get guestModeWarning =>
      'وضع الضيف: جميع البيانات محلية فقط. سجّل دخولك لاحقاً لتفعيل النسخ الاحتياطي.';

  @override
  String get prayerDebugTitle => 'تشخيص الصلاة';

  @override
  String get prayerDebugRewarm => 'إعادة تحميل ذاكرة التخزين (30 يوماً)';

  @override
  String get prayerDebugLocation => 'الموقع';

  @override
  String get prayerDebugCalculation => 'طريقة الحساب';

  @override
  String get prayerDebugTodayTimes => 'مواقيت صلاة اليوم';

  @override
  String get navToday => 'اليوم';

  @override
  String get navInsights => 'التقدّم';

  @override
  String get navYou => 'حسابي';

  @override
  String prayerAt(String prayer, String time) {
    return '$prayer $time';
  }

  @override
  String inHours(int h) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h ساعة',
      few: '$h ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    return 'بعد $_temp0';
  }

  @override
  String inMinutes(int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m دقيقة',
      few: '$m دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return 'بعد $_temp0';
  }

  @override
  String inHoursMinutes(int h, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h ساعة',
      few: '$h ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m دقيقة',
      few: '$m دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return 'بعد $_temp0 و$_temp1';
  }

  @override
  String get timeNow => 'حان وقت الصلاة';

  @override
  String durHours(String h) {
    return '$h س';
  }

  @override
  String durMinutes(String m) {
    return '$m د';
  }

  @override
  String durHoursMinutes(String h, String m) {
    return '$h س $m د';
  }

  @override
  String sleepBy(String time, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ساعة',
      few: '$hours ساعات',
      two: 'ساعتين',
      one: 'ساعة',
    );
    return 'نَم قبل $time لتنام $_temp0';
  }

  @override
  String minutesLeft(int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: 'باقي $m دقيقة',
      few: 'باقي $m دقائق',
      two: 'باقي دقيقتان',
      one: 'باقي دقيقة',
    );
    return '$_temp0';
  }

  @override
  String nowUntil(String time) {
    return 'الآن، حتى $time';
  }

  @override
  String nowLeft(String left) {
    return 'الآن، $left';
  }

  @override
  String didYouPray(String prayer) {
    return 'هل صليت $prayer؟';
  }

  @override
  String get yesPrayed => 'نعم';

  @override
  String get upNext => 'التالي';

  @override
  String get earlierToday => 'في وقت سابق اليوم';

  @override
  String blocksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n بندًا',
      few: '$n بنود',
      two: 'بندان',
      one: 'بند واحد',
    );
    return '$_temp0';
  }

  @override
  String get todaysPrayers => 'صلوات اليوم';

  @override
  String prayersOf5(String n) {
    return '$n من 5';
  }

  @override
  String get blockSkipped => 'تم التخطي';

  @override
  String get markDone => 'تم إنجازه';

  @override
  String get skipForToday => 'تخطَّ اليوم';

  @override
  String get intentionQuestion => 'ما نيتك اليوم؟';

  @override
  String get intentionHint => 'يكفي سطر واحد';

  @override
  String get intentionTitle => 'نيتك';

  @override
  String get edit => 'تعديل';

  @override
  String get reflectionQuestion => 'كيف كان يومك؟';

  @override
  String get reflectionTitle => 'يومك';

  @override
  String get rebuildDay => 'أعد بناء هذا اليوم';

  @override
  String get rebuildConfirmTitle => 'هل تعيد بناء هذا اليوم؟';

  @override
  String get rebuildConfirmBody =>
      'سيُبنى الجدول من إعداداتك من جديد، وستُمسح البنود التي أنجزتها أو تخطيتها اليوم.';

  @override
  String get rebuild => 'أعد البناء';

  @override
  String get buildingDay => 'نبني يومك حول الصلوات';

  @override
  String get noDayYet => 'لا يوجد جدول لهذا اليوم';

  @override
  String get noDayYetBody => 'ابنِه من مواقيت صلاتك وإعداداتك.';

  @override
  String get buildDay => 'ابنِ هذا اليوم';

  @override
  String get dayLoadError => 'تعذّر تحميل هذا اليوم';

  @override
  String get dayLoadErrorBody =>
      'راجع موقعك في حسابي ثم مواقيت الصلاة، وحاول مجددًا.';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get pickDay => 'اختر يومًا';

  @override
  String get backToToday => 'العودة إلى اليوم';

  @override
  String skySemantics(String times) {
    return 'مواقيت الصلاة: $times';
  }

  @override
  String get blockSleep => 'النوم';

  @override
  String blockPrepare(String prayer) {
    return 'استعد لصلاة $prayer';
  }

  @override
  String get blockPrepareSub => 'توضأ وأنهِ ما بيدك';

  @override
  String get blockGoldenHour => 'الساعة الذهبية';

  @override
  String get blockGoldenHourSub => 'تركيز هادئ حتى الشروق';

  @override
  String get blockWork => 'العمل';

  @override
  String get blockStudy => 'الدراسة';

  @override
  String get blockDeepWork => 'عمل عميق';

  @override
  String get blockDeepWorkSub => 'دون مقاطعة';

  @override
  String get blockBreak => 'استراحة';

  @override
  String get blockWorkout => 'التمرين';

  @override
  String get blockQaylula => 'القيلولة';

  @override
  String get blockQaylulaSub => 'غفوة قصيرة قبل العصر';

  @override
  String get blockQuran => 'القرآن';

  @override
  String get blockQuranSub => 'وِردك اليومي';

  @override
  String get blockDhikr => 'الذِّكر';

  @override
  String blockDhikrAfter(String prayer) {
    return 'أذكار بعد $prayer';
  }

  @override
  String get blockDhikrSub => 'سبحان الله، الحمد لله، الله أكبر';

  @override
  String get blockBreakfast => 'الفطور';

  @override
  String get blockLunch => 'الغداء';

  @override
  String get blockDinner => 'وجبة العشاء';

  @override
  String get blockSuhoor => 'السحور';

  @override
  String get blockIftar => 'الإفطار';

  @override
  String get blockTarawih => 'التراويح';

  @override
  String get blockMeal => 'وجبة';

  @override
  String get blockFreeTime => 'وقت حر';

  @override
  String get blockFreeTimeSub => 'لا شيء مخطط';

  @override
  String get blockMorning => 'روتين الصباح';

  @override
  String get blockEvening => 'تهدئة المساء';

  @override
  String get markNotDone => 'لم يتم بعد';

  @override
  String get splashOffline =>
      'تعذّر تحميل بعض البيانات. يمكنك المتابعة دون إنترنت.';

  @override
  String get ramadanOnBody => 'جدولك الكامل في تبويب رمضان.';

  @override
  String get ramadanOfferBody => 'رتّب يومك حول السحور والإفطار والتراويح.';

  @override
  String get ramadanOffTitle => 'هل توقف وضع رمضان؟';

  @override
  String get ramadanOffBody => 'يعود يومك إلى الجدول المعتاد.';

  @override
  String prayedToGo(String done, String left) {
    return 'صليت $done، باقي $left';
  }

  @override
  String get allPrayed => 'صليت الخمس كلها';

  @override
  String get nonePrayed => 'خمس صلوات اليوم';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get habitNoStreak => 'لم تبدأ بعد';

  @override
  String habitInARow(String days) {
    return '$days على التوالي';
  }

  @override
  String habitBest(String days) {
    return 'الأفضل: $days';
  }

  @override
  String get habitExcusedToday => 'معذور اليوم';

  @override
  String get habitLast14 => 'آخر ١٤ يومًا';

  @override
  String habitDaysDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا منجزًا',
      few: '$n أيام منجزة',
      two: 'يومان منجزان',
      one: 'يوم واحد منجز',
      zero: 'لا أيام منجزة',
    );
    return '$_temp0';
  }

  @override
  String get habitRowHint => 'يفتح التفاصيل';

  @override
  String get habitsEmptyBody => 'ابدأ بشيء صغير تقدر تداوم عليه كل يوم.';

  @override
  String get habitsLoadError => 'تعذر تحميل عاداتك';

  @override
  String get errorTryAgainBody => 'لم يضع شيء. حاول مرة أخرى.';

  @override
  String get habitExcuse => 'عذر اليوم';

  @override
  String get habitExcuseBody => 'تبقى سلسلتك كما هي. ما سبب العذر اليوم؟';

  @override
  String get excuseIllness => 'مرض';

  @override
  String get excuseTravel => 'سفر';

  @override
  String get excuseCycle => 'الدورة الشهرية';

  @override
  String get excuseRamadan => 'رمضان';

  @override
  String get excuseOther => 'سبب آخر';

  @override
  String get habitDelete => 'حذف العادة';

  @override
  String get habitDeleteConfirm => 'حذف هذه العادة؟';

  @override
  String get habitDeleteBody =>
      'سيُحذف سجلها وسلسلتها أيضًا، ولا يمكن التراجع.';

  @override
  String get buttonDelete => 'حذف';

  @override
  String get habitName => 'اسم العادة';

  @override
  String get habitNameHint => 'مثال: قراءة ١٠ صفحات';

  @override
  String get habitNameMissing => 'اكتب اسم العادة أولًا.';

  @override
  String get habitKind => 'النوع';

  @override
  String get habitTarget => 'كم مرة';

  @override
  String habitTimesWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا في الأسبوع',
      few: '$n أيام في الأسبوع',
      two: 'يومان في الأسبوع',
      one: 'مرة في الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get catSpiritual => 'عبادة';

  @override
  String get catFitness => 'رياضة';

  @override
  String get catHealth => 'صحة';

  @override
  String get catWork => 'عمل ودراسة';

  @override
  String get catPersonal => 'شخصي';

  @override
  String habitPrayerNamed(String prayer) {
    return 'صلاة $prayer';
  }

  @override
  String get seedQuran => 'قراءة القرآن';

  @override
  String get seedMorningAdhkar => 'أذكار الصباح';

  @override
  String get seedEveningAdhkar => 'أذكار المساء';

  @override
  String get seedSleepEarly => 'النوم المبكر';

  @override
  String get seedWater => 'شرب ٨ أكواب ماء';

  @override
  String get seedQaylula => 'القيلولة';

  @override
  String get seedWorkout => 'التمرين';

  @override
  String get seedGratitude => 'دفتر الامتنان';

  @override
  String get seedRead => 'قراءة أو تعلم';

  @override
  String celebrateTitle(String days) {
    return '$days على التوالي';
  }

  @override
  String get celebrateBest => 'رقم جديد لك';

  @override
  String get tapToClose => 'المس أي مكان للإغلاق';

  @override
  String get periodWeek => 'أسبوع';

  @override
  String get periodMonth => 'شهر';

  @override
  String get periodQuarter => '٣ أشهر';

  @override
  String insightsOf(String done, String total) {
    return '$done من $total صلاة';
  }

  @override
  String insightsCare(String done, String total, String prayer) {
    return '$done من $total صلاة، و$prayer تحتاج عناية';
  }

  @override
  String insightsAll(String total) {
    return 'كل الصلوات: $total';
  }

  @override
  String get insightsNone => 'أول صلاة تسجلها تبدأ هذه الصفحة';

  @override
  String insightsMissedOn(String prayer, String days) {
    return 'فاتتك $prayer يوم $days.';
  }

  @override
  String insightsPrayerDays(String prayer, String done, String total) {
    return '$prayer: $done من $total يومًا';
  }

  @override
  String get insightsHabits => 'العادات';

  @override
  String get insightsNoHabits => 'العادات التي تداوم عليها تظهر هنا.';

  @override
  String get insightsScore => 'أسبوعًا بعد أسبوع';

  @override
  String get insightsScoreNote =>
      'من ١٠٠. نصفها للصلاة، ثم القرآن والعادات والتمرين.';

  @override
  String get insightsCalendar => 'التقويم';

  @override
  String get insightsCalendarNote => 'كلما امتلأ القوس كان يومك أكمل.';

  @override
  String insightsDayLabel(String date, String percent) {
    return '$date: $percent بالمئة';
  }

  @override
  String get insightsError => 'تعذر تحميل الإحصاءات';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String listAnd(String a, String b) {
    return '$a و$b';
  }

  @override
  String ramTitle(String day) {
    return '$day رمضان';
  }

  @override
  String get ramLastTen => 'العشر الأواخر';

  @override
  String get ramLastTenOdd => 'ليلة وترية من العشر الأواخر';

  @override
  String ramIftarIn(String countdown) {
    return 'الإفطار $countdown';
  }

  @override
  String ramSuhoorEnds(String countdown) {
    return 'ينتهي السحور $countdown';
  }

  @override
  String get ramFastDone => 'تم الصيام';

  @override
  String ramFastLength(String duration) {
    return '$duration صيام';
  }

  @override
  String get ramSuhoorEnd => 'نهاية السحور';

  @override
  String get ramSettings => 'إعدادات رمضان';

  @override
  String get ramBuilding => 'جارٍ تجهيز يومك في رمضان';

  @override
  String get ramEmpty => 'لا يوجد جدول لرمضان بعد';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get insightsNoCalendar => 'لا شيء مسجل';

  @override
  String prayersOfTotal(String n, String total) {
    return '$n من $total';
  }

  @override
  String get setPersonal => 'أنت';

  @override
  String get setPrayer => 'الصلاة';

  @override
  String get setApp => 'التطبيق';

  @override
  String get setData => 'بياناتك';

  @override
  String get setProfileSub => 'الاسم ومواعيد العمل والنوم وورد القرآن';

  @override
  String get setPrayerTitle => 'مواقيت الصلاة';

  @override
  String get setPrayerSub => 'طريقة الحساب والعصر ووقت الاستعداد';

  @override
  String get setRamadanSub => 'السحور والإفطار والتراويح';

  @override
  String get setNotifSub => 'أي الصلوات والتذكيرات تصلك';

  @override
  String get setAppearanceSub => 'المظهر واللغة والتاريخ والوقت';

  @override
  String get setDataTitle => 'النسخ الاحتياطي والخصوصية';

  @override
  String get setDataSub => 'النسخ السحابي والخصوصية وإعادة الضبط';

  @override
  String get setDebug => 'فحص المواقيت';

  @override
  String get setLoadError => 'تعذر تحميل الإعدادات';

  @override
  String setVersion(String v) {
    return 'الإصدار $v';
  }

  @override
  String get syncGuest => 'على هذا الجهاز فقط';

  @override
  String get syncBusy => 'جارٍ النسخ الاحتياطي';

  @override
  String syncDone(String when) {
    return 'آخر نسخة $when';
  }

  @override
  String get syncNone => 'لا توجد نسخة احتياطية بعد';

  @override
  String get agoNow => 'الآن';

  @override
  String agoMinutes(String m) {
    return 'منذ $m دقيقة';
  }

  @override
  String agoHours(String h) {
    return 'منذ $h ساعة';
  }

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'مثل الهاتف';

  @override
  String get theme => 'المظهر';

  @override
  String get dateTime => 'التاريخ والوقت';

  @override
  String get showHijri => 'التاريخ الهجري';

  @override
  String get showHijriSub => 'بجانب التاريخ في شاشة اليوم';

  @override
  String get use24h => 'نظام ٢٤ ساعة';

  @override
  String get use24hSub => '١٤:٣٠ بدلًا من ٢:٣٠ م';

  @override
  String get notifPrayers => 'الصلوات';

  @override
  String get notifPrayersSub => 'تنبيه للاستعداد وآخر عند دخول الوقت.';

  @override
  String get notifReminders => 'التذكيرات';

  @override
  String get notifHabits => 'العادات';

  @override
  String notifHabitsSub(String time) {
    return 'كل مساء الساعة $time';
  }

  @override
  String get notifQuran => 'القرآن';

  @override
  String get notifQuranSub => 'بعد الفجر بنصف ساعة';

  @override
  String get quietHours => 'ساعات الهدوء';

  @override
  String get quietHoursSub => 'لا تنبيهات في هذه الفترة، حتى الصلوات';

  @override
  String get quietFrom => 'من';

  @override
  String get quietTo => 'إلى';

  @override
  String get calcMethod => 'طريقة الحساب';

  @override
  String get calcMethodSub => 'اختر الطريقة التي يتبعها مسجدك.';

  @override
  String get asrTime => 'وقت العصر';

  @override
  String get prepareTime => 'وقت الاستعداد';

  @override
  String get prepareTimeSub => 'وقت فارغ قبل كل صلاة للوضوء.';

  @override
  String minutesOf(int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m دقيقة',
      few: '$m دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
      zero: 'بدون',
    );
    return '$_temp0';
  }

  @override
  String hoursOf(int h) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h ساعة',
      few: '$h ساعات',
      two: 'ساعتان',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String get saveRebuilds =>
      'الحفظ يعيد بناء يومك حسب التغييرات، وتبقى الصلوات التي سجلتها.';

  @override
  String get saveFailed => 'تعذر حفظ التغييرات. حاول مرة أخرى.';

  @override
  String get fieldName => 'الاسم';

  @override
  String get fieldCity => 'المدينة';

  @override
  String get nameRequired => 'اكتب اسمك.';

  @override
  String get fieldWork => 'العمل أو الدراسة';

  @override
  String get fieldWorkStart => 'يبدأ';

  @override
  String get fieldWorkEnd => 'ينتهي';

  @override
  String get fieldWorkDays => 'الأيام';

  @override
  String get fieldGoals => 'الأهداف';

  @override
  String get quranADay => 'ورد القرآن اليومي';

  @override
  String pagesOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صفحة',
      few: '$n صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'بدون هدف',
    );
    return '$_temp0';
  }

  @override
  String khatmIn(int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d يومًا',
      few: '$d أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return 'ختمة كل $_temp0 تقريبًا';
  }

  @override
  String get sleepANight => 'النوم كل ليلة';

  @override
  String get less => 'أقل';

  @override
  String get more => 'أكثر';

  @override
  String get backupRowSub => 'احفظ نسخة واستعدها';

  @override
  String get notifRefused => 'الإشعارات مغلقة على هذا الهاتف';

  @override
  String get notifRefusedSub => 'لن يصلك أذان ولا تذكير. اضغط للسماح بها.';

  @override
  String get privacyFull => 'سياسة الخصوصية';

  @override
  String get privacyFullSub => 'تفتح في المتصفح';

  @override
  String get linkFailed => 'تعذّر فتح الصفحة. تأكد من الإنترنت وحاول مرة أخرى.';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get privacyBody1 =>
      'صلواتك وعاداتك وجدولك محفوظة على هذا الجهاز. ويُستخدم موقعك لحساب المواقيت فقط.';

  @override
  String get privacyBody2 =>
      'إذا سجلت الدخول واستخدمت النسخ السحابي تُحفظ نسخة في حسابك لتستعيدها. ومن دون تسجيل الدخول يُستخدم الإنترنت في خمسة أمور فقط: التلاوة من موقع everyayah.com وكتب التفسير المطوّلة عند فتحها، وتقارير الأعطال بلا بيانات شخصية، والسؤال عن تحديثات الأمان العاجلة، وأخبار التطبيق التي تعطي هذا الهاتف رقمًا مجهولًا لتصله الرسائل. ويمكنك إيقاف أخبار التطبيق من الإشعارات.';

  @override
  String get resetSettings => 'إعادة ضبط الإعدادات';

  @override
  String get resetSettingsSub => 'يعود المظهر والتنبيهات والتواريخ كما كانت';

  @override
  String get resetSettingsConfirm => 'إعادة ضبط الإعدادات؟';

  @override
  String get resetSettingsDone => 'تمت إعادة ضبط الإعدادات';

  @override
  String get buttonReset => 'إعادة ضبط';

  @override
  String get resetApp => 'حذف كل شيء';

  @override
  String get resetAppSub => 'امسح كل البيانات وابدأ من جديد';

  @override
  String get resetAppConfirm => 'حذف كل شيء؟';

  @override
  String get resetAppBody =>
      'يُمسح ملفك وعاداتك وسلاسلك وجدولك من هذا الجهاز، ولا يمكن التراجع.';

  @override
  String get bkNever => 'لا توجد نسخة بعد';

  @override
  String get bkLast => 'آخر نسخة';

  @override
  String get bkRestore => 'استعادة';

  @override
  String get bkRestoreConfirm => 'استعادة هذه النسخة؟';

  @override
  String bkRestoreBody(String date) {
    return 'سيُستبدل ما على هذا الجهاز بنسخة $date.';
  }

  @override
  String get bkRestored => 'عادت بياناتك.';

  @override
  String get bkRecent => 'النسخ الأخيرة';

  @override
  String bkHabits(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n عادة',
      few: '$n عادات',
      two: 'عادتان',
      one: 'عادة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get bkGuestTitle => 'النسخ يحتاج إلى حساب';

  @override
  String get bkGuestBody =>
      'كل شيء على هذا الجهاز فقط. سجل الدخول بحساب Google لتحفظ نسخة وتستعيدها على هاتف آخر.';

  @override
  String get authIntro => 'يومك مبني حول صلواتك.';

  @override
  String get authGuestNote =>
      'كضيف تبقى بياناتك على هذا الجهاز، ويمكنك تسجيل الدخول لاحقًا.';

  @override
  String get authSigningIn => 'جارٍ تسجيل الدخول';

  @override
  String get authFailed => 'لم يتم تسجيل الدخول. حاول مجددًا أو تابع كضيف.';

  @override
  String obStep(String n, String total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get obWelcome => 'السلام عليكم';

  @override
  String get obWelcomeSub => 'أسئلة قليلة ثم يكون يومك الأول جاهزًا.';

  @override
  String get obYourName => 'ماذا نناديك؟';

  @override
  String get obNameHint => 'اسمك الأول';

  @override
  String get obIAm => 'أنا';

  @override
  String get male => 'رجل';

  @override
  String get female => 'امرأة';

  @override
  String get obCycleNote =>
      'يمكن إيقاف السلاسل مؤقتًا أيام الدورة. تختارين ذلك في النهاية.';

  @override
  String get obWorkTitle => 'بماذا تمتلئ أيامك؟';

  @override
  String get obWorkSub => 'يحدد ذلك مكان وقت التركيز.';

  @override
  String get obHoursWork => 'متى تعمل؟';

  @override
  String get obHoursStudy => 'متى تدرس؟';

  @override
  String get obHoursHome => 'متى تنشغل في المنزل؟';

  @override
  String get obHoursSub => 'الصلاة أولًا دائمًا، مع وقت للاستعداد.';

  @override
  String get obEndAfterStart => 'يجب أن تكون النهاية بعد البداية.';

  @override
  String get obMonFri => 'الاثنين–الجمعة';

  @override
  String get obSunThu => 'الأحد–الخميس';

  @override
  String get obPlaceTitle => 'أين تصلي؟';

  @override
  String get obPlaceSub => 'المواقيت تتغير حسب مكانك.';

  @override
  String get obUseLocation => 'استخدم موقعي';

  @override
  String get obLocating => 'جارٍ تحديد موقعك';

  @override
  String get obOrCity => 'أو اختر مدينة';

  @override
  String get obChooseCity => 'اختر مدينة';

  @override
  String get obChange => 'تغيير';

  @override
  String get obFitTitle => 'هل تتمرن؟';

  @override
  String get obFitSub => 'يوضع التمرين بين الصلوات. اختر ما يناسبك أو تخطَّ.';

  @override
  String get obFitLength => 'المدة';

  @override
  String get obFitWhen => 'الوقت الأنسب';

  @override
  String get obSleepTitle => 'النوم والقرآن';

  @override
  String get obSleepSub => 'الخطوة الأخيرة. يمكنك تغيير كل هذا لاحقًا.';

  @override
  String get obWake => 'الاستيقاظ';

  @override
  String get obAtFajr => 'عند الفجر';

  @override
  String obBeforeFajr(String m) {
    return 'قبل الفجر بـ$m دقيقة';
  }

  @override
  String obAfterFajr(String m) {
    return 'بعد الفجر بـ$m دقيقة';
  }

  @override
  String get obCycle => 'إيقاف السلاسل أيام الدورة';

  @override
  String get obCycleSub => 'تنتظر سلاسل الصلاة والقرآن ولا تنقطع.';

  @override
  String get obFinish => 'ابنِ يومي';

  @override
  String get obErrName => 'اكتب اسمًا من حرفين على الأقل.';

  @override
  String get obErrWork => 'اختر ما تعمل.';

  @override
  String get obErrHours => 'اختر يومًا واحدًا على الأقل ونهاية بعد البداية.';

  @override
  String get obErrPlace => 'استخدم موقعك أو اختر مدينة.';

  @override
  String get obErrLocation =>
      'تعذر تحديد موقعك. فعّل الموقع واسمح به للتطبيق، أو اختر مدينة.';

  @override
  String get ramWakeBefore => 'الاستيقاظ قبل الفجر';

  @override
  String get ramMealLength => 'وقت الأكل';

  @override
  String get ramGathering => 'إفطار مع الآخرين';

  @override
  String get ramGatheringSub => 'يترك وقتًا أطول بعد المغرب';

  @override
  String get ramPrayTarawih => 'أصلي التراويح';

  @override
  String get ramLength => 'المدة';

  @override
  String get ramWitr => 'مع الوتر';

  @override
  String get ramQadr => 'ليالٍ أطول في العشر الأواخر';

  @override
  String get ramQadrSub => 'قيام أطول في الليالي الوترية';

  @override
  String get ramShortWork => 'دوام أقصر';

  @override
  String get ramWorkEnds => 'ينتهي الدوام';

  @override
  String get ramNight => 'ليلًا';

  @override
  String get ramNap => 'القيلولة';

  @override
  String get ramSleep => 'النوم';

  @override
  String notifPrepareTitle(String prayer) {
    return 'اقترب $prayer';
  }

  @override
  String notifPrepareBody(String prayer, String minutes) {
    return '$prayer بعد $minutes. حان وقت الوضوء.';
  }

  @override
  String notifPrayTitle(String prayer) {
    return '$prayer';
  }

  @override
  String notifPrayBody(String prayer) {
    return 'حان وقت صلاة $prayer.';
  }

  @override
  String get notifQuranTitle => 'وردك من القرآن';

  @override
  String get notifQuranBody => 'بعد الفجر وقت هادئ للقراءة.';

  @override
  String get notifHabitTitle => 'عاداتك اليوم';

  @override
  String get notifHabitBody => 'سجل ما أنجزته قبل أن ينتهي اليوم.';

  @override
  String get notifChannelPrayer => 'أوقات الصلاة';

  @override
  String get notifChannelPrepare => 'الاستعداد للصلاة';

  @override
  String get notifChannelReminders => 'التذكيرات';

  @override
  String get bkFailed => 'لم ينجح ذلك. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get bkTapToRestore => 'اضغط على نسخة لاستعادتها.';

  @override
  String get buttonDismiss => 'إغلاق';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutSub => 'العودة إلى شاشة تسجيل الدخول';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountSub => 'يحذف حسابك وكل النسخ السحابية';

  @override
  String get deleteAccountBody =>
      'يُحذف حسابك وكل النسخ السحابية نهائيًا، ويبقى ما على هذا الجهاز. سيطلب Google تسجيل الدخول مرة أخرى أولًا.';

  @override
  String get deleteAccountDone => 'تم حذف حسابك.';

  @override
  String get notifUpdates => 'أخبار التطبيق';

  @override
  String get notifUpdatesSub => 'رسائل قليلة عن المميزات الجديدة';

  @override
  String get adhanVoice => 'صوت الأذان';

  @override
  String get adhanVoiceSub =>
      'يُرفع عند دخول وقت الصلاة بمستوى صوت إشعارات هاتفك، ولا يُسمع في الوضع الصامت.';

  @override
  String get adhanChoose => 'اختر الصوت';

  @override
  String get adhanKhalafOne => 'أحمد خلف';

  @override
  String get adhanKhalafTwo => 'أحمد خلف، تسجيل ثانٍ';

  @override
  String get adhanAaqib => 'عاقب عزيز';

  @override
  String get adhanAsim => 'عاصم جاويد';

  @override
  String get adhanPhone => 'نغمة إشعارات الهاتف';

  @override
  String get adhanPhoneSub => 'نغمة قصيرة بدون أذان';

  @override
  String get adhanFajr => 'الفجر';

  @override
  String get adhanFajrSub =>
      'للفجر أذانه الخاص وفيه «الصلاة خير من النوم»، مهما كان الصوت الذي اخترته أعلاه.';

  @override
  String get adhanPlay => 'استمع';

  @override
  String get adhanStop => 'أوقف';

  @override
  String get adhanPlaying => 'يُسمع الآن';

  @override
  String get adhanCredits => 'التسجيلات';

  @override
  String get adhanCreditsBody =>
      'أحمد خلف: رخصة CC BY 4.0 من github.com/nandxorandor/Athan. عاقب عزيز: رخصة CC0 من ويكيميديا كومنز. عاصم جاويد: رخصة CC0 من أرشيف الإنترنت. جرى ضبط مستوى الصوت وحذف الصمت.';

  @override
  String get notifChannelFajr => 'أذان الفجر';

  @override
  String get adhanOwn => 'ملف من هاتفك';

  @override
  String get adhanOwnSub => 'استخدم أي أذان عندك كملف صوتي';

  @override
  String get adhanOwnPick => 'اختر ملفًا';

  @override
  String get adhanOwnChange => 'اختر ملفًا آخر';

  @override
  String get adhanOwnNote =>
      'يبقى الملف على هذا الهاتف، ولا يرفعه التطبيق ولا يضيفه إلى النسخ الاحتياطي.';

  @override
  String get adhanOwnError =>
      'لا يمكن استخدام هذا الملف. اختر ملفًا صوتيًا لا يزيد على 10 دقائق.';

  @override
  String get adhanFajrBuiltIn => 'أحمد خلف، أذان الفجر';

  @override
  String get adhanFajrOwnSub => 'ينبغي أن يكون فيه «الصلاة خير من النوم»';

  @override
  String get restoreLooking => 'نبحث عن بياناتك المحفوظة…';

  @override
  String get restoreFailedTitle => 'تعذّر تحميل بياناتك المحفوظة';

  @override
  String get restoreFailedBody =>
      'تحقق من الاتصال وحاول مرة أخرى، حتى لا تعيد إدخال كل شيء.';

  @override
  String get restoreSkip => 'ابدأ الإعداد من جديد';

  @override
  String get bkChoiceTitle => 'أي بيانات تريد؟';

  @override
  String bkChoiceBody(String date) {
    return 'في حسابك بيانات محفوظة بتاريخ $date، وعلى هذا الهاتف بيانات أخرى. اختر ما تريد الاستمرار به.';
  }

  @override
  String get bkChoiceAccount => 'بيانات حسابي';

  @override
  String get bkChoicePhone => 'بيانات هذا الهاتف';

  @override
  String get bkAuto =>
      'تُحفظ بياناتك في حسابك تلقائيًا بعد كل تغيير، وتعود عند تسجيل الدخول.';

  @override
  String get signOutAll => 'تسجيل الخروج من كل الأجهزة';

  @override
  String get signOutAllSub => 'لهاتف ضاع، أو هاتف سجلت الدخول عليه وتركته';

  @override
  String get signOutAllBody =>
      'يعود كل جهاز إلى شاشة تسجيل الدخول، وهذا الجهاز منها، وتبقى بياناتك السحابية مغلقة حتى يُسجَّل الدخول من جديد.';

  @override
  String get signOutAllDone => 'تم تسجيل الخروج من كل الأجهزة.';

  @override
  String get sessionEnded =>
      'تم تسجيل خروجك من جهاز آخر. سجل الدخول لتفتح بياناتك.';

  @override
  String get lockedDataTitle => 'على هذا الهاتف بيانات حساب آخر';

  @override
  String get lockedDataBody =>
      'سجل الدخول بذلك الحساب لتفتحها. أما البدء من جديد فيحذفها من هذا الهاتف، ويبقى ما حُفظ في ذلك الحساب كما هو.';

  @override
  String get lockedDataStart => 'ابدأ من جديد';

  @override
  String get otherAccountTitle => 'لمن هذه البيانات؟';

  @override
  String get otherAccountBody =>
      'البيانات التي على هذا الهاتف كانت تُحفظ في حساب آخر. إذا حفظتها هنا ستدخل في الحساب الذي سجلت الدخول به الآن.';

  @override
  String get otherAccountSave => 'احفظها في هذا الحساب';

  @override
  String get updateTitle => 'حدّث التطبيق من فضلك';

  @override
  String get updateBody =>
      'في هذا الإصدار مشكلة أمان أصلحها الإصدار الجديد. بياناتك على هذا الهاتف باقية.';

  @override
  String get updateButton => 'نزّل التحديث';

  @override
  String get updateFailed => 'تعذر فتح الصفحة.';

  @override
  String get quranOpen => 'افتح المصحف';

  @override
  String get quranContinue => 'متابعة القراءة';

  @override
  String get quranTitle => 'القرآن الكريم';

  @override
  String quranAt(String surah, String page) {
    return '$surah، صفحة $page';
  }

  @override
  String get quranSurahs => 'السور';

  @override
  String get quranJuz => 'الأجزاء';

  @override
  String get quranBookmarks => 'العلامات';

  @override
  String quranJuzNumber(String n) {
    return 'الجزء $n';
  }

  @override
  String quranPageNumber(String n) {
    return 'صفحة $n';
  }

  @override
  String quranAyahs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n آية',
      few: '$n آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get quranMakki => 'مكية';

  @override
  String get quranMadani => 'مدنية';

  @override
  String get quranNoBookmarks =>
      'لا توجد علامات بعد. اضغط مطولًا على آية في المصحف ثم اختر علامة.';

  @override
  String get quranSearch => 'ابحث في القرآن';

  @override
  String get quranSearchHint => 'كلمات أو سورة أو 2:255 أو رقم صفحة';

  @override
  String get quranSearchNone => 'لا توجد نتائج. جرّب كلمات أقل.';

  @override
  String quranFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نتيجة',
      few: '$n نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get quranHint =>
      'اضغط مطولًا على آية لتحديدها، ثم المس آية أخرى لتحدد ما بينهما';

  @override
  String get quranCopy => 'نسخ';

  @override
  String get quranCopied => 'تم النسخ';

  @override
  String get quranTafsir => 'التفسير';

  @override
  String get quranListen => 'استماع';

  @override
  String get quranBookmark => 'علامة';

  @override
  String get quranUnbookmark => 'حذف العلامة';

  @override
  String get quranClear => 'إلغاء التحديد';

  @override
  String get quranOptions => 'خيارات المصحف';

  @override
  String get quranTajweed => 'ألوان التجويد';

  @override
  String get quranTajweedSub => 'كل لون يبيّن طريقة نطق الحرف';

  @override
  String get tajNecessary => 'مدّ لازم ٦ حركات';

  @override
  String get tajObligatory => 'مدّ واجب أو جائز ٤ أو ٥ حركات';

  @override
  String get tajPermissible => 'مدّ عارض أو لين ٢ أو ٤ أو ٦ حركات';

  @override
  String get tajNormal => 'مدّ حركتان';

  @override
  String get tajGhunnah => 'غنّة أو إخفاء، حركتان';

  @override
  String get tajHeavy => 'تفخيم';

  @override
  String get tajQalqalah => 'قلقلة';

  @override
  String get tajSilent => 'ما لا يُلفظ';

  @override
  String get quranReciter => 'القارئ';

  @override
  String get quranReciterSub => 'من موقع everyayah.com ويحتاج إلى إنترنت';

  @override
  String get quranSources =>
      'نص المصحف وخطه من مجمع الملك فهد لطباعة المصحف الشريف بالمدينة المنورة، وألوان التجويد من دار المعرفة. وهما هنا مجانًا ولا يجوز بيعهما.';

  @override
  String get quranPlayFailed =>
      'لم تعمل التلاوة. تأكد من الإنترنت وحاول مرة أخرى.';

  @override
  String get quranPause => 'إيقاف مؤقت';

  @override
  String get quranPlay => 'تشغيل';

  @override
  String get quranRepeat => 'تكرار';

  @override
  String get quranStop => 'إيقاف';

  @override
  String get quranNextAyah => 'الآية التالية';

  @override
  String get quranPreviousAyah => 'الآية السابقة';

  @override
  String get quranBook => 'التفسير أو الترجمة';

  @override
  String get quranBookOnline => 'يحتاج إلى إنترنت';

  @override
  String get quranNoTafsir =>
      'لا يوجد نص مستقل لهذه الآية في هذا الكتاب. انظر الآيات التي حولها.';

  @override
  String get quranTafsirFailed =>
      'تعذّر التحميل. تأكد من الإنترنت أو اختر التفسير الميسر فهو يعمل بدونه.';

  @override
  String get quranFailed => 'تعذّر فتح الصفحة.';

  @override
  String get navQuran => 'القرآن';

  @override
  String get blockWitr => 'الوتر';

  @override
  String get blockQiyam => 'قيام الليل';

  @override
  String get hijriAdjust => 'تعديل التاريخ الهجري';

  @override
  String hijriAdjustSub(String date) {
    return 'لو بدأ الشهر في بلدك قبل الحساب أو بعده. التاريخ الآن: $date';
  }

  @override
  String get hijriBack2 => 'قبل بيومين';

  @override
  String get hijriBack1 => 'قبل بيوم';

  @override
  String get hijriSame => 'بدون تعديل';

  @override
  String get hijriAhead1 => 'بعد بيوم';

  @override
  String get hijriAhead2 => 'بعد بيومين';

  @override
  String get qibla => 'القبلة';

  @override
  String qiblaTurnRight(String degrees) {
    return 'استدر يمينًا $degrees°';
  }

  @override
  String qiblaTurnLeft(String degrees) {
    return 'استدر يسارًا $degrees°';
  }

  @override
  String get qiblaFacing => 'أنت باتجاه القبلة';

  @override
  String qiblaFromNorth(String degrees) {
    return '$degrees° من الشمال';
  }

  @override
  String get qiblaNorth => 'ش';

  @override
  String get qiblaEast => 'ق';

  @override
  String get qiblaSouth => 'ج';

  @override
  String get qiblaWest => 'غ';

  @override
  String get qiblaDirection => 'الاتجاه';

  @override
  String qiblaDirectionValue(String degrees) {
    return '$degrees° من الشمال الحقيقي مع عقارب الساعة';
  }

  @override
  String get qiblaDistance => 'المسافة إلى الكعبة';

  @override
  String qiblaKilometres(String km) {
    return '$km كم';
  }

  @override
  String get qiblaPlace => 'محسوب من';

  @override
  String get qiblaHere => 'مكانك الآن';

  @override
  String get qiblaLocating => 'جارٍ تحديد مكانك';

  @override
  String get qiblaUseHere => 'استخدم مكاني الآن';

  @override
  String qiblaUseHereSub(String city) {
    return 'إن كنت خارج $city فالاتجاه يختلف. لا نحفظ مكانك.';
  }

  @override
  String get qiblaPlaceOff =>
      'الموقع مغلق على هذا الهاتف. افتحه ثم حاول مرة أخرى.';

  @override
  String qiblaPlaceRefused(String city) {
    return 'لم يُسمح بالموقع، لذلك الاتجاه محسوب من $city.';
  }

  @override
  String get qiblaPlaceBlocked =>
      'الموقع ممنوع لهذا التطبيق. اضغط للسماح به من إعدادات الهاتف.';

  @override
  String get qiblaPlaceNotFound =>
      'لم نستطع تحديد مكانك. حاول مرة أخرى قرب نافذة.';

  @override
  String get qiblaCalibrate => 'البوصلة تحتاج ضبطًا';

  @override
  String get qiblaCalibrateSub =>
      'حرّك الهاتف في الهواء على شكل 8 عدة مرات حتى تختفي هذه الرسالة.';

  @override
  String get qiblaMagnet => 'يوجد مغناطيس قريب';

  @override
  String get qiblaMagnetSub =>
      'ابتعد عن المعادن والسماعات والجراب المغناطيسي. الاتجاه غير دقيق حتى تختفي هذه الرسالة.';

  @override
  String get qiblaSunTitle => 'تأكد بالشمس';

  @override
  String get qiblaSunSub =>
      'الشمس على الدائرة في مكانها الحقيقي الآن. إن لم تطابق الشمس في السماء، فالبوصلة تحتاج ضبطًا.';

  @override
  String get qiblaNoCompass => 'هذا الهاتف ليس فيه بوصلة';

  @override
  String get qiblaNoCompassSun =>
      'وجّه أعلى الهاتف نحو الشمس دون أن تنظر إليها: يقع ظلك خلفك تمامًا. عندها يشير المحراب إلى القبلة.';

  @override
  String get qiblaNoCompassNorth =>
      'وجّه أعلى الهاتف إلى الشمال الحقيقي. عندها يشير المحراب إلى القبلة.';

  @override
  String get qiblaToSun => 'وجّه أعلى الهاتف للشمس';

  @override
  String get qiblaClose => 'أنت قريب من الكعبة';

  @override
  String get qiblaCloseSub =>
      'على هذا القرب اتبع اتجاه المسجد من حولك. الهاتف لا يعرف مكانك بالدقة الكافية.';

  @override
  String qiblaDial(String degrees) {
    return 'القبلة على $degrees° من الشمال';
  }
}
