// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Between Prayers';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHabits => 'Habits';

  @override
  String get tabAnalytics => 'Analytics';

  @override
  String get tabSettings => 'Settings';

  @override
  String get tabTimeline => 'Timeline';

  @override
  String get tabRamadan => 'Ramadan';

  @override
  String get tabProfile => 'Profile';

  @override
  String get onboardingWelcomeTitle => 'Assalamu Alaikum';

  @override
  String get onboardingWelcomeSubtitle =>
      'Let\'s build your day between the prayers';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingOccupation => 'Occupation';

  @override
  String get onboardingWorkSchedule => 'Work Schedule';

  @override
  String get onboardingPrayerSettings => 'Prayer Times';

  @override
  String get onboardingFitnessGoals => 'Fitness Goals';

  @override
  String get onboardingSleepQuran => 'Sleep & Quran';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get prayerTimesTitle => 'Prayer Times';

  @override
  String get profileTitle => 'Edit Profile';

  @override
  String get buttonSave => 'Save';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String get buttonContinue => 'Continue';

  @override
  String get buttonDone => 'Done';

  @override
  String get buttonRetry => 'Retry';

  @override
  String get buttonBack => 'Back';

  @override
  String get buttonSkip => 'Skip';

  @override
  String get buttonSignOut => 'Sign Out';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get prayerNext => 'Next prayer';

  @override
  String get todaySchedule => 'Today\'s Schedule';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get markComplete => 'Mark Complete';

  @override
  String get timeRemaining => 'Time Remaining';

  @override
  String get myHabits => 'My Habits';

  @override
  String get weeklyScore => 'Weekly Score';

  @override
  String get habitCompleted => 'Done today';

  @override
  String get habitMissed => 'Missed';

  @override
  String get habitExcellent => 'Excellent';

  @override
  String habitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String get ramadanMode => 'Ramadan Mode';

  @override
  String get suhoor => 'Suhoor';

  @override
  String get iftar => 'Iftar';

  @override
  String get tarawih => 'Tarawih';

  @override
  String get timeToIftar => 'Time to Iftar';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemDefault => 'System Default';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get cloudBackup => 'Cloud Backup';

  @override
  String get backUpNow => 'Back Up Now';

  @override
  String get lastBackup => 'Last backup';

  @override
  String get analyticsOverview => 'Overview';

  @override
  String get analyticsPrayers => 'Prayers';

  @override
  String get analyticsHabits => 'Habits';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get last3Months => 'Last 3 Months';

  @override
  String get loading => 'Loading...';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get locationNotSet =>
      'Location not set — please update your location in Settings.';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get splashTagline => 'Balance. Worship. Grow.';

  @override
  String get errorLocationPermission =>
      'Location permission denied. Please enable it in Settings.';

  @override
  String get errorLocationDisabled =>
      'Location services are disabled. Please enable Location in Settings.';

  @override
  String get errorLocationTimeout =>
      'Location request timed out. Please try again.';

  @override
  String get errorCouldNotGetLocation =>
      'Could not get your location. Please try again.';

  @override
  String get onboardingNameGenderRequired =>
      'Please enter your name (at least 2 characters) and select your gender.';

  @override
  String get onboardingOccupationRequired => 'Please select your occupation.';

  @override
  String get onboardingWorkScheduleRequired =>
      'Please select at least one work day and a valid time range.';

  @override
  String get onboardingLocationRequired =>
      'Tap \'Use My Location\' to fetch your coordinates before continuing.';

  @override
  String get onboardingFieldsRequired => 'Please complete all required fields.';

  @override
  String get profileSavedSuccess => 'Profile saved successfully';

  @override
  String get backupSuccess => 'Backup complete';

  @override
  String get backupFailed => 'Backup failed. Please try again.';

  @override
  String get backupInProgress => 'Backing up…';

  @override
  String get noHabitsYet => 'No habits yet';

  @override
  String get noHabitsMessage =>
      'Tap + to add your first habit, or we\'ll seed spiritual defaults from your profile.';

  @override
  String get addHabit => 'Add Habit';

  @override
  String get editHabit => 'Edit Habit';

  @override
  String get newHabit => 'New Habit';

  @override
  String get addNewHabit => 'Add new habit';

  @override
  String get excuseToday => 'Excuse Today?';

  @override
  String get excuseTodayMessage =>
      'Your streak will be preserved but today won\'t count toward it.';

  @override
  String get allStreaks => 'All Streaks';

  @override
  String get todayHabits => 'Today\'s Habits';

  @override
  String get weeklyScoreTab => 'Weekly Score';

  @override
  String get ramadanMubarak => 'Ramadan Mubarak';

  @override
  String get enableRamadanMode => 'Enable';

  @override
  String get disableRamadanMode => 'Disable';

  @override
  String get ramadanModeDisableTitle => 'Disable Ramadan Mode?';

  @override
  String get ramadanModeDisableMessage =>
      'Your timeline will switch back to the standard daily schedule.';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage =>
      'You go back to the sign-in screen. Your data is saved to your account and opens again when you sign in.';

  @override
  String get guestModeWarning =>
      'Guest mode: all data is local-only. Sign in later to enable cloud backup.';

  @override
  String get prayerDebugTitle => 'Prayer Debug';

  @override
  String get prayerDebugRewarm => 'Rewarm 30-Day Cache';

  @override
  String get prayerDebugLocation => 'Location';

  @override
  String get prayerDebugCalculation => 'Calculation';

  @override
  String get prayerDebugTodayTimes => 'Today\'s Prayer Times';

  @override
  String get navToday => 'Today';

  @override
  String get navInsights => 'Insights';

  @override
  String get navYou => 'You';

  @override
  String prayerAt(String prayer, String time) {
    return '$prayer $time';
  }

  @override
  String inHours(int h) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hours',
      one: '1 hour',
    );
    return 'in $_temp0';
  }

  @override
  String inMinutes(int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m minutes',
      one: '1 minute',
    );
    return 'in $_temp0';
  }

  @override
  String inHoursMinutes(int h, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hours',
      one: '1 hour',
    );
    return 'in $_temp0 $m min';
  }

  @override
  String get timeNow => 'Time to pray';

  @override
  String durHours(String h) {
    return '${h}h';
  }

  @override
  String durMinutes(String m) {
    return '${m}m';
  }

  @override
  String durHoursMinutes(String h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String sleepBy(String time, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return 'Sleep by $time for $_temp0';
  }

  @override
  String minutesLeft(int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m minutes left',
      one: '1 minute left',
    );
    return '$_temp0';
  }

  @override
  String nowUntil(String time) {
    return 'Now, until $time';
  }

  @override
  String nowLeft(String left) {
    return 'Now, $left';
  }

  @override
  String didYouPray(String prayer) {
    return 'Did you pray $prayer?';
  }

  @override
  String get yesPrayed => 'Yes';

  @override
  String get upNext => 'Up next';

  @override
  String get earlierToday => 'Earlier today';

  @override
  String blocksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get todaysPrayers => 'Today\'s prayers';

  @override
  String prayersOf5(String n) {
    return '$n of 5';
  }

  @override
  String get blockSkipped => 'Skipped';

  @override
  String get markDone => 'Mark done';

  @override
  String get skipForToday => 'Skip for today';

  @override
  String get intentionQuestion => 'What is your intention today?';

  @override
  String get intentionHint => 'One line is enough';

  @override
  String get intentionTitle => 'Your intention';

  @override
  String get edit => 'Edit';

  @override
  String get reflectionQuestion => 'How did today go?';

  @override
  String get reflectionTitle => 'Your day';

  @override
  String get rebuildDay => 'Rebuild this day';

  @override
  String get rebuildConfirmTitle => 'Rebuild this day?';

  @override
  String get rebuildConfirmBody =>
      'The schedule is made again from your settings. Anything you marked done or skipped today is cleared.';

  @override
  String get rebuild => 'Rebuild';

  @override
  String get buildingDay => 'Building your day around the prayers';

  @override
  String get noDayYet => 'No schedule for this day';

  @override
  String get noDayYetBody => 'Build it from your prayer times and settings.';

  @override
  String get buildDay => 'Build this day';

  @override
  String get dayLoadError => 'This day could not be loaded';

  @override
  String get dayLoadErrorBody =>
      'Check your location in You, then Prayer Times, and try again.';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get pickDay => 'Choose a day';

  @override
  String get backToToday => 'Back to today';

  @override
  String skySemantics(String times) {
    return 'Prayer times: $times';
  }

  @override
  String get blockSleep => 'Sleep';

  @override
  String blockPrepare(String prayer) {
    return 'Get ready for $prayer';
  }

  @override
  String get blockPrepareSub => 'Wudu, and wrap up your task';

  @override
  String get blockGoldenHour => 'Golden hour';

  @override
  String get blockGoldenHourSub => 'Quiet focus until sunrise';

  @override
  String get blockWork => 'Work';

  @override
  String get blockStudy => 'Study';

  @override
  String get blockDeepWork => 'Deep work';

  @override
  String get blockDeepWorkSub => 'No interruptions';

  @override
  String get blockBreak => 'Break';

  @override
  String get blockWorkout => 'Workout';

  @override
  String get blockQaylula => 'Qaylula';

  @override
  String get blockQaylulaSub => 'A short nap before Asr';

  @override
  String get blockQuran => 'Quran';

  @override
  String get blockQuranSub => 'Your daily pages';

  @override
  String get blockDhikr => 'Dhikr';

  @override
  String blockDhikrAfter(String prayer) {
    return 'Dhikr after $prayer';
  }

  @override
  String get blockDhikrSub => 'SubhanAllah, Alhamdulillah, Allahu Akbar';

  @override
  String get blockBreakfast => 'Breakfast';

  @override
  String get blockLunch => 'Lunch';

  @override
  String get blockDinner => 'Dinner';

  @override
  String get blockSuhoor => 'Suhoor';

  @override
  String get blockIftar => 'Iftar';

  @override
  String get blockTarawih => 'Tarawih';

  @override
  String get blockMeal => 'Meal';

  @override
  String get blockFreeTime => 'Free time';

  @override
  String get blockFreeTimeSub => 'Nothing planned';

  @override
  String get blockMorning => 'Morning routine';

  @override
  String get blockEvening => 'Evening wind-down';

  @override
  String get markNotDone => 'Not done yet';

  @override
  String get splashOffline =>
      'Something did not load. You can carry on offline.';

  @override
  String get ramadanOnBody => 'Your full schedule is in the Ramadan tab.';

  @override
  String get ramadanOfferBody =>
      'Plan your day around suhoor, iftar and tarawih.';

  @override
  String get ramadanOffTitle => 'Turn off Ramadan mode?';

  @override
  String get ramadanOffBody => 'Your day goes back to the usual schedule.';

  @override
  String prayedToGo(String done, String left) {
    return '$done prayed, $left to go';
  }

  @override
  String get allPrayed => 'All five prayers done';

  @override
  String get nonePrayed => 'Five prayers today';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get habitNoStreak => 'Not started yet';

  @override
  String habitInARow(String days) {
    return '$days in a row';
  }

  @override
  String habitBest(String days) {
    return 'Best: $days';
  }

  @override
  String get habitExcusedToday => 'Excused today';

  @override
  String get habitLast14 => 'Last 14 days';

  @override
  String habitDaysDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days done',
      one: '1 day done',
      zero: 'No days done',
    );
    return '$_temp0';
  }

  @override
  String get habitRowHint => 'Opens details';

  @override
  String get habitsEmptyBody =>
      'Start with one small thing you can keep every day.';

  @override
  String get habitsLoadError => 'Your habits could not be loaded';

  @override
  String get errorTryAgainBody => 'Nothing is lost. Try again.';

  @override
  String get habitExcuse => 'Excuse today';

  @override
  String get habitExcuseBody =>
      'Your streak stays as it is. Why are you skipping today?';

  @override
  String get excuseIllness => 'Illness';

  @override
  String get excuseTravel => 'Travel';

  @override
  String get excuseCycle => 'Period';

  @override
  String get excuseRamadan => 'Ramadan';

  @override
  String get excuseOther => 'Something else';

  @override
  String get habitDelete => 'Delete habit';

  @override
  String get habitDeleteConfirm => 'Delete this habit?';

  @override
  String get habitDeleteBody =>
      'Its history and streak are deleted too. This cannot be undone.';

  @override
  String get buttonDelete => 'Delete';

  @override
  String get habitName => 'Habit name';

  @override
  String get habitNameHint => 'For example: read 10 pages';

  @override
  String get habitNameMissing => 'Give the habit a name first.';

  @override
  String get habitKind => 'Kind';

  @override
  String get habitTarget => 'How often';

  @override
  String habitTimesWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String get catSpiritual => 'Worship';

  @override
  String get catFitness => 'Fitness';

  @override
  String get catHealth => 'Health';

  @override
  String get catWork => 'Work and study';

  @override
  String get catPersonal => 'Personal';

  @override
  String habitPrayerNamed(String prayer) {
    return '$prayer prayer';
  }

  @override
  String get seedQuran => 'Quran reading';

  @override
  String get seedMorningAdhkar => 'Morning adhkar';

  @override
  String get seedEveningAdhkar => 'Evening adhkar';

  @override
  String get seedSleepEarly => 'Sleep early';

  @override
  String get seedWater => 'Drink 8 glasses of water';

  @override
  String get seedQaylula => 'Qaylula nap';

  @override
  String get seedWorkout => 'Workout';

  @override
  String get seedGratitude => 'Gratitude journal';

  @override
  String get seedRead => 'Read or learn';

  @override
  String celebrateTitle(String days) {
    return '$days in a row';
  }

  @override
  String get celebrateBest => 'A new best for you';

  @override
  String get tapToClose => 'Tap anywhere to close';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodQuarter => '3 months';

  @override
  String insightsOf(String done, String total) {
    return '$done of $total prayers';
  }

  @override
  String insightsCare(String done, String total, String prayer) {
    return '$done of $total prayers, $prayer needs care';
  }

  @override
  String insightsAll(String total) {
    return 'All $total prayers';
  }

  @override
  String get insightsNone => 'Your first prayer starts this page';

  @override
  String insightsMissedOn(String prayer, String days) {
    return '$prayer was missed on $days.';
  }

  @override
  String insightsPrayerDays(String prayer, String done, String total) {
    return '$prayer: $done of $total days';
  }

  @override
  String get insightsHabits => 'Habits';

  @override
  String get insightsNoHabits => 'Habits you keep will show here.';

  @override
  String get insightsScore => 'Week by week';

  @override
  String get insightsScoreNote =>
      'Out of 100. Half of it is prayer, then Quran, habits and workouts.';

  @override
  String get insightsCalendar => 'Calendar';

  @override
  String get insightsCalendarNote => 'The fuller the arch, the fuller the day.';

  @override
  String insightsDayLabel(String date, String percent) {
    return '$date: $percent percent';
  }

  @override
  String get insightsError => 'Insights could not be loaded';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String listAnd(String a, String b) {
    return '$a and $b';
  }

  @override
  String ramTitle(String day) {
    return 'Ramadan $day';
  }

  @override
  String get ramLastTen => 'Last ten nights';

  @override
  String get ramLastTenOdd => 'Odd night of the last ten';

  @override
  String ramIftarIn(String countdown) {
    return 'Iftar $countdown';
  }

  @override
  String ramSuhoorEnds(String countdown) {
    return 'Suhoor ends $countdown';
  }

  @override
  String get ramFastDone => 'Fast complete';

  @override
  String ramFastLength(String duration) {
    return '$duration of fasting';
  }

  @override
  String get ramSuhoorEnd => 'Suhoor ends';

  @override
  String get ramSettings => 'Ramadan settings';

  @override
  String get ramBuilding => 'Building your Ramadan day';

  @override
  String get ramEmpty => 'No Ramadan schedule yet';

  @override
  String get everyDay => 'Every day';

  @override
  String get insightsNoCalendar => 'Nothing recorded';

  @override
  String prayersOfTotal(String n, String total) {
    return '$n of $total';
  }

  @override
  String get setPersonal => 'You';

  @override
  String get setPrayer => 'Prayer';

  @override
  String get setApp => 'App';

  @override
  String get setData => 'Your data';

  @override
  String get setProfileSub => 'Name, work hours, sleep and Quran goal';

  @override
  String get setPrayerTitle => 'Prayer times';

  @override
  String get setPrayerSub => 'Calculation method, Asr and time to prepare';

  @override
  String get setRamadanSub => 'Suhoor, iftar and tarawih';

  @override
  String get setNotifSub => 'Which prayers and reminders reach you';

  @override
  String get setAppearanceSub => 'Theme, language, dates and time';

  @override
  String get setDataTitle => 'Backup and privacy';

  @override
  String get setDataSub => 'Cloud backup, privacy and reset';

  @override
  String get setDebug => 'Prayer debug';

  @override
  String get setLoadError => 'Settings could not be loaded';

  @override
  String setVersion(String v) {
    return 'Version $v';
  }

  @override
  String get syncGuest => 'On this device only';

  @override
  String get syncBusy => 'Backing up';

  @override
  String syncDone(String when) {
    return 'Backed up $when';
  }

  @override
  String get syncNone => 'Not backed up yet';

  @override
  String get agoNow => 'just now';

  @override
  String agoMinutes(String m) {
    return '$m min ago';
  }

  @override
  String agoHours(String h) {
    return '$h h ago';
  }

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Same as the phone';

  @override
  String get theme => 'Theme';

  @override
  String get dateTime => 'Dates and time';

  @override
  String get showHijri => 'Hijri date';

  @override
  String get showHijriSub => 'Next to the date on Today';

  @override
  String get use24h => '24-hour time';

  @override
  String get use24hSub => '14:30 in place of 2:30 PM';

  @override
  String get notifPrayers => 'Prayers';

  @override
  String get notifPrayersSub =>
      'One alert to get ready and one when the time comes in.';

  @override
  String get notifReminders => 'Reminders';

  @override
  String get notifHabits => 'Habits';

  @override
  String notifHabitsSub(String time) {
    return 'Every evening at $time';
  }

  @override
  String get notifQuran => 'Quran';

  @override
  String get notifQuranSub => 'Half an hour after Fajr';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietHoursSub =>
      'No alerts at all in this window, prayers included';

  @override
  String get quietFrom => 'From';

  @override
  String get quietTo => 'To';

  @override
  String get calcMethod => 'Calculation method';

  @override
  String get calcMethodSub => 'Use the one your local mosque follows.';

  @override
  String get asrTime => 'Asr time';

  @override
  String get prepareTime => 'Time to prepare';

  @override
  String get prepareTimeSub => 'Kept free before every prayer for wudu.';

  @override
  String minutesOf(int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m minutes',
      one: '1 minute',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String hoursOf(int h) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String get saveRebuilds =>
      'Saving builds today again around your changes. Prayers you marked stay marked.';

  @override
  String get saveFailed => 'Your changes could not be saved. Try again.';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldCity => 'City';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String get fieldWork => 'Work or study';

  @override
  String get fieldWorkStart => 'Starts';

  @override
  String get fieldWorkEnd => 'Ends';

  @override
  String get fieldWorkDays => 'Days';

  @override
  String get fieldGoals => 'Goals';

  @override
  String get quranADay => 'Quran a day';

  @override
  String pagesOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pages',
      one: '1 page',
      zero: 'No goal yet',
    );
    return '$_temp0';
  }

  @override
  String khatmIn(int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d days',
      one: '1 day',
    );
    return 'The whole Quran in about $_temp0';
  }

  @override
  String get sleepANight => 'Sleep a night';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get backupRowSub => 'Save a copy and bring it back';

  @override
  String get notifRefused => 'Notifications are off on this phone';

  @override
  String get notifRefusedSub =>
      'No adhan or reminder can reach you. Tap to allow them.';

  @override
  String get privacyFull => 'Privacy policy';

  @override
  String get privacyFullSub => 'Opens in the browser';

  @override
  String get linkFailed =>
      'The page could not be opened. Check the internet and try again.';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyBody1 =>
      'Your prayers, habits and schedule are kept on this device. Your location is used only to work out prayer times.';

  @override
  String get privacyBody2 =>
      'If you sign in and use cloud backup, a copy is stored in your own account so you can restore it. Without signing in, five things use the internet: recitations, which play from everyayah.com, and the longer tafsir books, both only when you open them; crash reports with no personal details, a check for urgent security updates, and App news, which gives this phone an anonymous number so messages can reach it. You can turn App news off in Notifications.';

  @override
  String get resetSettings => 'Reset settings';

  @override
  String get resetSettingsSub =>
      'Theme, alerts and dates go back to how they were';

  @override
  String get resetSettingsConfirm => 'Reset settings?';

  @override
  String get resetSettingsDone => 'Settings reset';

  @override
  String get buttonReset => 'Reset';

  @override
  String get resetApp => 'Delete everything';

  @override
  String get resetAppSub => 'Erase all data and start again';

  @override
  String get resetAppConfirm => 'Delete everything?';

  @override
  String get resetAppBody =>
      'Your profile, habits, streaks and schedule are erased from this device. This cannot be undone.';

  @override
  String get bkNever => 'No backup yet';

  @override
  String get bkLast => 'Last backup';

  @override
  String get bkRestore => 'Restore';

  @override
  String get bkRestoreConfirm => 'Restore this backup?';

  @override
  String bkRestoreBody(String date) {
    return 'What is on this device is replaced with the backup from $date.';
  }

  @override
  String get bkRestored => 'Your data is back.';

  @override
  String get bkRecent => 'Recent backups';

  @override
  String bkHabits(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n habits',
      one: '1 habit',
    );
    return '$_temp0';
  }

  @override
  String get bkGuestTitle => 'Backup needs an account';

  @override
  String get bkGuestBody =>
      'Everything is on this device only. Sign in with Google to keep a copy and restore it on another phone.';

  @override
  String get authIntro => 'Your day, built around your prayers.';

  @override
  String get authGuestNote =>
      'As a guest, your data stays on this device. You can sign in later.';

  @override
  String get authSigningIn => 'Signing in';

  @override
  String get authFailed =>
      'Sign-in did not work. Try again, or continue as a guest.';

  @override
  String obStep(String n, String total) {
    return 'Step $n of $total';
  }

  @override
  String get obWelcome => 'Assalamu alaikum';

  @override
  String get obWelcomeSub => 'A few questions, then your first day is ready.';

  @override
  String get obYourName => 'What should we call you?';

  @override
  String get obNameHint => 'Your first name';

  @override
  String get obIAm => 'I am';

  @override
  String get male => 'A man';

  @override
  String get female => 'A woman';

  @override
  String get obCycleNote =>
      'Streaks can pause during your period. You choose this at the end.';

  @override
  String get obWorkTitle => 'What fills your days?';

  @override
  String get obWorkSub => 'It decides where focus time goes.';

  @override
  String get obHoursWork => 'When do you work?';

  @override
  String get obHoursStudy => 'When do you study?';

  @override
  String get obHoursHome => 'When are you busy at home?';

  @override
  String get obHoursSub => 'Prayers always come first, with time to get ready.';

  @override
  String get obEndAfterStart => 'The end must be after the start.';

  @override
  String get obMonFri => 'Mon to Fri';

  @override
  String get obSunThu => 'Sun to Thu';

  @override
  String get obPlaceTitle => 'Where do you pray?';

  @override
  String get obPlaceSub => 'Prayer times depend on where you are.';

  @override
  String get obUseLocation => 'Use my location';

  @override
  String get obLocating => 'Finding you';

  @override
  String get obOrCity => 'Or choose a city';

  @override
  String get obChooseCity => 'Choose a city';

  @override
  String get obChange => 'Change';

  @override
  String get obFitTitle => 'Do you work out?';

  @override
  String get obFitSub =>
      'Workouts are placed between prayers. Choose any, or skip.';

  @override
  String get obFitLength => 'How long';

  @override
  String get obFitWhen => 'Best time';

  @override
  String get obSleepTitle => 'Sleep and Quran';

  @override
  String get obSleepSub => 'The last step. You can change all of this later.';

  @override
  String get obWake => 'Wake up';

  @override
  String get obAtFajr => 'At Fajr';

  @override
  String obBeforeFajr(String m) {
    return '$m min before Fajr';
  }

  @override
  String obAfterFajr(String m) {
    return '$m min after Fajr';
  }

  @override
  String get obCycle => 'Pause streaks during my period';

  @override
  String get obCycleSub => 'Prayer and Quran streaks wait and do not break.';

  @override
  String get obFinish => 'Build my day';

  @override
  String get obErrName => 'Write a name of at least two letters.';

  @override
  String get obErrWork => 'Choose what you do.';

  @override
  String get obErrHours =>
      'Choose at least one day, and an end after the start.';

  @override
  String get obErrPlace => 'Use your location or choose a city.';

  @override
  String get obErrLocation =>
      'Your location could not be found. Turn location on and allow it for this app, or choose a city.';

  @override
  String get ramWakeBefore => 'Wake before Fajr';

  @override
  String get ramMealLength => 'Time to eat';

  @override
  String get ramGathering => 'Iftar with others';

  @override
  String get ramGatheringSub => 'Keeps more time free after Maghrib';

  @override
  String get ramPrayTarawih => 'Pray tarawih';

  @override
  String get ramLength => 'Length';

  @override
  String get ramWitr => 'Include witr';

  @override
  String get ramQadr => 'Longer nights at the end';

  @override
  String get ramQadrSub => 'More night prayer on the odd nights';

  @override
  String get ramShortWork => 'Shorter work day';

  @override
  String get ramWorkEnds => 'Work ends';

  @override
  String get ramNight => 'At night';

  @override
  String get ramNap => 'Qaylula';

  @override
  String get ramSleep => 'Sleep';

  @override
  String notifPrepareTitle(String prayer) {
    return '$prayer soon';
  }

  @override
  String notifPrepareBody(String prayer, String minutes) {
    return '$prayer is in $minutes. Time for wudu.';
  }

  @override
  String notifPrayTitle(String prayer) {
    return '$prayer';
  }

  @override
  String notifPrayBody(String prayer) {
    return 'It is time to pray $prayer.';
  }

  @override
  String get notifQuranTitle => 'Your Quran pages';

  @override
  String get notifQuranBody =>
      'A quiet half hour after Fajr is a good time for it.';

  @override
  String get notifHabitTitle => 'Your habits today';

  @override
  String get notifHabitBody => 'Mark what you kept before the day ends.';

  @override
  String get notifChannelPrayer => 'Prayer times';

  @override
  String get notifChannelPrepare => 'Get ready for prayer';

  @override
  String get notifChannelReminders => 'Reminders';

  @override
  String get bkFailed =>
      'That did not work. Check your connection and try again.';

  @override
  String get bkTapToRestore => 'Tap a backup to restore it.';

  @override
  String get buttonDismiss => 'Close';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutSub => 'Back to the sign-in screen';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSub => 'Removes your account and every cloud backup';

  @override
  String get deleteAccountBody =>
      'Your account and all cloud backups are deleted for good. What is on this device stays. Google asks you to sign in once more first.';

  @override
  String get deleteAccountDone => 'Your account is deleted.';

  @override
  String get notifUpdates => 'App news';

  @override
  String get notifUpdatesSub => 'Now and then, about new features';

  @override
  String get adhanVoice => 'Adhan voice';

  @override
  String get adhanVoiceSub =>
      'Plays when a prayer comes in, at your phone\'s notification volume. Silent mode keeps it quiet.';

  @override
  String get adhanChoose => 'Choose a voice';

  @override
  String get adhanKhalafOne => 'Ahmed Khalaf';

  @override
  String get adhanKhalafTwo => 'Ahmed Khalaf, second recording';

  @override
  String get adhanAaqib => 'Aaqib Azeez';

  @override
  String get adhanAsim => 'Asim Javed';

  @override
  String get adhanPhone => 'Phone\'s notification sound';

  @override
  String get adhanPhoneSub => 'A short sound, no adhan';

  @override
  String get adhanFajr => 'Fajr';

  @override
  String get adhanFajrSub =>
      'Fajr has its own adhan, with “prayer is better than sleep”, whichever voice you choose above.';

  @override
  String get adhanPlay => 'Listen';

  @override
  String get adhanStop => 'Stop';

  @override
  String get adhanPlaying => 'Playing now';

  @override
  String get adhanCredits => 'Recordings';

  @override
  String get adhanCreditsBody =>
      'Ahmed Khalaf: CC BY 4.0, from github.com/nandxorandor/Athan. Aaqib Azeez: CC0, from Wikimedia Commons. Asim Javed: CC0, from the Internet Archive. Volume evened out and silence trimmed.';

  @override
  String get notifChannelFajr => 'Fajr adhan';

  @override
  String get adhanOwn => 'A file on your phone';

  @override
  String get adhanOwnSub => 'Use any adhan you have as an audio file';

  @override
  String get adhanOwnPick => 'Choose a file';

  @override
  String get adhanOwnChange => 'Choose another file';

  @override
  String get adhanOwnNote =>
      'Your file stays on this phone. The app doesn\'t upload it or include it in backups.';

  @override
  String get adhanOwnError =>
      'This file can\'t be used. Choose an audio file of up to 10 minutes.';

  @override
  String get adhanFajrBuiltIn => 'Ahmed Khalaf, Fajr';

  @override
  String get adhanFajrOwnSub => 'It should have “prayer is better than sleep”';

  @override
  String get restoreLooking => 'Looking for your saved data…';

  @override
  String get restoreFailedTitle => 'Your saved data could not be loaded';

  @override
  String get restoreFailedBody =>
      'Check your connection and try again, so you don\'t have to enter everything again.';

  @override
  String get restoreSkip => 'Set up from the start';

  @override
  String get bkChoiceTitle => 'Which data do you want?';

  @override
  String bkChoiceBody(String date) {
    return 'Your account has data saved on $date, and this phone has its own. Choose the one to carry on with.';
  }

  @override
  String get bkChoiceAccount => 'My account\'s data';

  @override
  String get bkChoicePhone => 'This phone\'s data';

  @override
  String get bkAuto =>
      'Your data is saved to your account by itself after every change, and comes back when you sign in.';

  @override
  String get signOutAll => 'Sign out of all devices';

  @override
  String get signOutAllSub =>
      'For a lost phone, or one you signed in on and left';

  @override
  String get signOutAllBody =>
      'Every device goes back to the sign-in screen, this one included, and your cloud data stays closed until someone signs in again.';

  @override
  String get signOutAllDone => 'All devices are signed out.';

  @override
  String get sessionEnded =>
      'You were signed out from another device. Sign in to open your data.';

  @override
  String get lockedDataTitle => 'This phone holds another account\'s data';

  @override
  String get lockedDataBody =>
      'Sign in to that account to open it. Starting fresh removes it from this phone. What was saved to that account stays there.';

  @override
  String get lockedDataStart => 'Start fresh';

  @override
  String get otherAccountTitle => 'Whose data is this?';

  @override
  String get otherAccountBody =>
      'The data on this phone was saved to a different account. Saving it here puts it in the account you have just signed in to.';

  @override
  String get otherAccountSave => 'Save to this account';

  @override
  String get updateTitle => 'Please update the app';

  @override
  String get updateBody =>
      'This version has a security problem that the new one fixes. Your data on this phone is kept.';

  @override
  String get updateButton => 'Get the update';

  @override
  String get updateFailed => 'The page could not be opened.';

  @override
  String get quranOpen => 'Open the mushaf';

  @override
  String get quranContinue => 'Continue reading';

  @override
  String get quranTitle => 'The Holy Quran';

  @override
  String quranAt(String surah, String page) {
    return '$surah, page $page';
  }

  @override
  String get quranSurahs => 'Surahs';

  @override
  String get quranJuz => 'Juz';

  @override
  String get quranBookmarks => 'Bookmarks';

  @override
  String quranJuzNumber(String n) {
    return 'Juz $n';
  }

  @override
  String quranPageNumber(String n) {
    return 'Page $n';
  }

  @override
  String quranAyahs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ayahs',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String get quranMakki => 'Meccan';

  @override
  String get quranMadani => 'Medinan';

  @override
  String get quranNoBookmarks =>
      'No bookmarks yet. Long-press an ayah in the mushaf, then choose Bookmark.';

  @override
  String get quranSearch => 'Search the Quran';

  @override
  String get quranSearchHint => 'Words, a surah, 2:255 or a page';

  @override
  String get quranSearchNone => 'Nothing found. Try fewer words.';

  @override
  String quranFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ayahs found',
      one: '1 ayah found',
    );
    return '$_temp0';
  }

  @override
  String get quranHint =>
      'Long-press an ayah to select it, then tap another to select up to it';

  @override
  String get quranCopy => 'Copy';

  @override
  String get quranCopied => 'Copied';

  @override
  String get quranTafsir => 'Tafsir';

  @override
  String get quranListen => 'Listen';

  @override
  String get quranBookmark => 'Bookmark';

  @override
  String get quranUnbookmark => 'Remove mark';

  @override
  String get quranClear => 'Clear selection';

  @override
  String get quranOptions => 'Mushaf options';

  @override
  String get quranTajweed => 'Tajweed colours';

  @override
  String get quranTajweedSub => 'Each colour shows how the letter is read';

  @override
  String get tajNecessary => 'Necessary madd, 6 counts';

  @override
  String get tajObligatory => 'Madd before a hamza, 4 or 5 counts';

  @override
  String get tajPermissible => 'Madd when stopping, 2, 4 or 6 counts';

  @override
  String get tajNormal => 'Small madd letter, 2 counts';

  @override
  String get tajGhunnah => 'Ghunnah or hidden noon, 2 counts';

  @override
  String get tajHeavy => 'Heavy letter';

  @override
  String get tajQalqalah => 'Qalqalah';

  @override
  String get tajSilent => 'Not pronounced';

  @override
  String get quranReciter => 'Reciter';

  @override
  String get quranReciterSub =>
      'Plays from everyayah.com, so it needs internet';

  @override
  String get quranSources =>
      'The text and the page writing come from the King Fahd Complex in Madinah. The tajweed colours are by Dar Al-Maarifa. Both are free here and may not be sold.';

  @override
  String get quranPlayFailed =>
      'The recitation did not play. Check your internet and try again.';

  @override
  String get quranPause => 'Pause';

  @override
  String get quranPlay => 'Play';

  @override
  String get quranRepeat => 'Repeat';

  @override
  String get quranStop => 'Stop';

  @override
  String get quranNextAyah => 'Next ayah';

  @override
  String get quranPreviousAyah => 'Previous ayah';

  @override
  String get quranBook => 'Tafsir or translation';

  @override
  String get quranBookOnline => 'Needs internet';

  @override
  String get quranNoTafsir =>
      'This book has no separate text for this ayah. See the ayahs around it.';

  @override
  String get quranTafsirFailed =>
      'It could not be loaded. Check your internet, or choose At-Tafsir Al-Muyassar, which works without it.';

  @override
  String get quranFailed => 'The page could not be opened.';

  @override
  String get navQuran => 'Quran';

  @override
  String get blockWitr => 'Witr';

  @override
  String get blockQiyam => 'Night prayer';

  @override
  String get hijriAdjust => 'Adjust the Hijri date';

  @override
  String hijriAdjustSub(String date) {
    return 'For when the month starts earlier or later where you live. Today shows as $date';
  }

  @override
  String get hijriBack2 => '2 days back';

  @override
  String get hijriBack1 => '1 day back';

  @override
  String get hijriSame => 'No change';

  @override
  String get hijriAhead1 => '1 day ahead';

  @override
  String get hijriAhead2 => '2 days ahead';

  @override
  String get qibla => 'Qibla';

  @override
  String qiblaTurnRight(String degrees) {
    return 'Turn right $degrees°';
  }

  @override
  String qiblaTurnLeft(String degrees) {
    return 'Turn left $degrees°';
  }

  @override
  String get qiblaFacing => 'You face the qibla';

  @override
  String qiblaFromNorth(String degrees) {
    return '$degrees° from north';
  }

  @override
  String get qiblaNorth => 'N';

  @override
  String get qiblaEast => 'E';

  @override
  String get qiblaSouth => 'S';

  @override
  String get qiblaWest => 'W';

  @override
  String get qiblaDirection => 'Direction';

  @override
  String qiblaDirectionValue(String degrees) {
    return '$degrees° clockwise from true north';
  }

  @override
  String get qiblaDistance => 'Distance to the Kaaba';

  @override
  String qiblaKilometres(String km) {
    return '$km km';
  }

  @override
  String get qiblaPlace => 'Worked out from';

  @override
  String get qiblaHere => 'Where you are now';

  @override
  String get qiblaLocating => 'Looking for where you are';

  @override
  String get qiblaUseHere => 'Use where I am now';

  @override
  String qiblaUseHereSub(String city) {
    return 'If you are outside $city, the direction is different. Your place is not saved.';
  }

  @override
  String get qiblaPlaceOff =>
      'Location is off on this phone. Turn it on and try again.';

  @override
  String qiblaPlaceRefused(String city) {
    return 'Location was not allowed, so the direction is for $city.';
  }

  @override
  String get qiblaPlaceBlocked =>
      'Location is blocked for this app. Tap to allow it in the phone\'s settings.';

  @override
  String get qiblaPlaceNotFound =>
      'Your place could not be found. Try again near a window.';

  @override
  String get qiblaCalibrate => 'The compass needs adjusting';

  @override
  String get qiblaCalibrateSub =>
      'Move the phone in a figure of eight a few times, until this message goes.';

  @override
  String get qiblaMagnet => 'Something magnetic is near';

  @override
  String get qiblaMagnetSub =>
      'Move away from metal, speakers or a magnetic case. The direction is not right until this message goes.';

  @override
  String get qiblaSunTitle => 'Check it against the sun';

  @override
  String get qiblaSunSub =>
      'The sun on the circle is where the real sun is now. If they don\'t match, the compass needs adjusting.';

  @override
  String get qiblaNoCompass => 'This phone has no compass';

  @override
  String get qiblaNoCompassSun =>
      'Point the top of the phone towards the sun, without looking at it: your shadow falls straight behind you. The arch then shows the qibla.';

  @override
  String get qiblaNoCompassNorth =>
      'Point the top of the phone to true north. The arch then shows the qibla.';

  @override
  String get qiblaToSun => 'Point the top at the sun';

  @override
  String get qiblaClose => 'You are near the Kaaba';

  @override
  String get qiblaCloseSub =>
      'This close, follow the direction of the mosque around you. The phone doesn\'t know your place exactly enough.';

  @override
  String qiblaDial(String degrees) {
    return 'The qibla is $degrees° from north';
  }
}
