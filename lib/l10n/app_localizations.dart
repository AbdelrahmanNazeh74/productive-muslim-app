import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// App name shown in the title bar
  ///
  /// In en, this message translates to:
  /// **'Between Prayers'**
  String get appTitle;

  /// Bottom nav: Home / Timeline tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom nav: Habits tab
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get tabHabits;

  /// Bottom nav: Analytics tab
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// Bottom nav: Settings tab
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Bottom nav label: timeline
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get tabTimeline;

  /// Bottom nav label: Ramadan tab
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get tabRamadan;

  /// Bottom nav label: profile/settings
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// First onboarding step title
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get onboardingWelcomeTitle;

  /// First onboarding step subtitle
  ///
  /// In en, this message translates to:
  /// **'Let\'s build your day between the prayers'**
  String get onboardingWelcomeSubtitle;

  /// Onboarding CTA button
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// Onboarding step 2 title
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get onboardingOccupation;

  /// Onboarding step 3 label
  ///
  /// In en, this message translates to:
  /// **'Work Schedule'**
  String get onboardingWorkSchedule;

  /// Onboarding step 4 title
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get onboardingPrayerSettings;

  /// Onboarding step 5 title
  ///
  /// In en, this message translates to:
  /// **'Fitness Goals'**
  String get onboardingFitnessGoals;

  /// Onboarding step 6 title
  ///
  /// In en, this message translates to:
  /// **'Sleep & Quran'**
  String get onboardingSleepQuran;

  /// Settings page title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Appearance sub-page title
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Notifications sub-page title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Prayer times sub-page title
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimesTitle;

  /// Profile edit page title
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileTitle;

  /// Generic save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get buttonSave;

  /// Generic cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get buttonCancel;

  /// Generic continue / next button
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get buttonContinue;

  /// Generic done / finish button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get buttonDone;

  /// Retry after an error
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get buttonRetry;

  /// Back navigation button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get buttonBack;

  /// Skip optional step
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get buttonSkip;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get buttonSignOut;

  /// Fajr prayer name
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// Dhuhr prayer name
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// Asr prayer name
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// Maghrib prayer name
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// Isha prayer name
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// Label above the next prayer countdown
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get prayerNext;

  /// Timeline page header
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todaySchedule;

  /// Morning greeting
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// Evening greeting
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// Button to mark a block as complete
  ///
  /// In en, this message translates to:
  /// **'Mark Complete'**
  String get markComplete;

  /// Countdown label
  ///
  /// In en, this message translates to:
  /// **'Time Remaining'**
  String get timeRemaining;

  /// Habits page title
  ///
  /// In en, this message translates to:
  /// **'My Habits'**
  String get myHabits;

  /// Habits score tab label
  ///
  /// In en, this message translates to:
  /// **'Weekly Score'**
  String get weeklyScore;

  /// Habit completion status label
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get habitCompleted;

  /// Habit missed status label
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get habitMissed;

  /// Habit excellent rating label
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get habitExcellent;

  /// Streak count label on habit cards
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak} =1{1 day streak} other{{count} day streak}}'**
  String habitStreak(int count);

  /// Ramadan mode toggle label
  ///
  /// In en, this message translates to:
  /// **'Ramadan Mode'**
  String get ramadanMode;

  /// Suhoor meal label
  ///
  /// In en, this message translates to:
  /// **'Suhoor'**
  String get suhoor;

  /// Iftar meal label
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get iftar;

  /// Tarawih prayer label
  ///
  /// In en, this message translates to:
  /// **'Tarawih'**
  String get tarawih;

  /// Countdown to iftar label
  ///
  /// In en, this message translates to:
  /// **'Time to Iftar'**
  String get timeToIftar;

  /// Language setting label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Dark mode theme option label
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// Light mode theme option label
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// Follow system theme label
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// Google sign-in button label
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// Guest sign-in button label
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// Cloud backup section title
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get cloudBackup;

  /// Trigger backup button
  ///
  /// In en, this message translates to:
  /// **'Back Up Now'**
  String get backUpNow;

  /// Last backup timestamp label
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get lastBackup;

  /// Analytics tab: overview
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get analyticsOverview;

  /// Analytics tab: prayers
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get analyticsPrayers;

  /// Analytics tab: habits
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get analyticsHabits;

  /// Period selector: this week
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// Period selector: this month
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// Period selector: last 3 months
  ///
  /// In en, this message translates to:
  /// **'Last 3 Months'**
  String get last3Months;

  /// Generic loading label
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// Error shown when prayer times cannot be calculated
  ///
  /// In en, this message translates to:
  /// **'Location not set — please update your location in Settings.'**
  String get locationNotSet;

  /// Minutes abbreviation
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// Hours abbreviation
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hours;

  /// Tagline shown on the splash screen
  ///
  /// In en, this message translates to:
  /// **'Balance. Worship. Grow.'**
  String get splashTagline;

  /// Error when location permission is denied
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Please enable it in Settings.'**
  String get errorLocationPermission;

  /// Error when device location services are off
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. Please enable Location in Settings.'**
  String get errorLocationDisabled;

  /// Error when location lookup times out
  ///
  /// In en, this message translates to:
  /// **'Location request timed out. Please try again.'**
  String get errorLocationTimeout;

  /// Generic location fetch failure
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Please try again.'**
  String get errorCouldNotGetLocation;

  /// Onboarding step 1 validation
  ///
  /// In en, this message translates to:
  /// **'Please enter your name (at least 2 characters) and select your gender.'**
  String get onboardingNameGenderRequired;

  /// Onboarding step 2 validation
  ///
  /// In en, this message translates to:
  /// **'Please select your occupation.'**
  String get onboardingOccupationRequired;

  /// Onboarding step 3 validation
  ///
  /// In en, this message translates to:
  /// **'Please select at least one work day and a valid time range.'**
  String get onboardingWorkScheduleRequired;

  /// Onboarding step 4 validation: location not yet fetched
  ///
  /// In en, this message translates to:
  /// **'Tap \'Use My Location\' to fetch your coordinates before continuing.'**
  String get onboardingLocationRequired;

  /// Generic onboarding validation fallback
  ///
  /// In en, this message translates to:
  /// **'Please complete all required fields.'**
  String get onboardingFieldsRequired;

  /// Snackbar shown after profile is saved
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully'**
  String get profileSavedSuccess;

  /// Snackbar shown after successful backup
  ///
  /// In en, this message translates to:
  /// **'Backup complete'**
  String get backupSuccess;

  /// Snackbar shown when backup fails
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Please try again.'**
  String get backupFailed;

  /// Status label while backup is in progress
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backupInProgress;

  /// Empty state title on habits page
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get noHabitsYet;

  /// Empty state body on habits page
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first habit, or we\'ll seed spiritual defaults from your profile.'**
  String get noHabitsMessage;

  /// Button label for creating a new habit
  ///
  /// In en, this message translates to:
  /// **'Add Habit'**
  String get addHabit;

  /// Button label for editing an existing habit
  ///
  /// In en, this message translates to:
  /// **'Edit Habit'**
  String get editHabit;

  /// Sheet title for new habit form
  ///
  /// In en, this message translates to:
  /// **'New Habit'**
  String get newHabit;

  /// FAB tooltip on habits page
  ///
  /// In en, this message translates to:
  /// **'Add new habit'**
  String get addNewHabit;

  /// Dialog title for excusing today's habit
  ///
  /// In en, this message translates to:
  /// **'Excuse Today?'**
  String get excuseToday;

  /// Dialog body for excuse-today confirmation
  ///
  /// In en, this message translates to:
  /// **'Your streak will be preserved but today won\'t count toward it.'**
  String get excuseTodayMessage;

  /// Label for the all-streaks section on habits page
  ///
  /// In en, this message translates to:
  /// **'All Streaks'**
  String get allStreaks;

  /// Tab label for today's habits
  ///
  /// In en, this message translates to:
  /// **'Today\'s Habits'**
  String get todayHabits;

  /// Tab label for weekly score view
  ///
  /// In en, this message translates to:
  /// **'Weekly Score'**
  String get weeklyScoreTab;

  /// Ramadan greeting shown on dashboard
  ///
  /// In en, this message translates to:
  /// **'Ramadan Mubarak'**
  String get ramadanMubarak;

  /// Button to enable Ramadan mode
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enableRamadanMode;

  /// Button to disable Ramadan mode
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disableRamadanMode;

  /// Confirmation dialog title for disabling Ramadan mode
  ///
  /// In en, this message translates to:
  /// **'Disable Ramadan Mode?'**
  String get ramadanModeDisableTitle;

  /// Confirmation dialog body for disabling Ramadan mode
  ///
  /// In en, this message translates to:
  /// **'Your timeline will switch back to the standard daily schedule.'**
  String get ramadanModeDisableMessage;

  /// Sign-out confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// Sign-out confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'You go back to the sign-in screen. Your data is saved to your account and opens again when you sign in.'**
  String get signOutConfirmMessage;

  /// Warning shown to users continuing as guest
  ///
  /// In en, this message translates to:
  /// **'Guest mode: all data is local-only. Sign in later to enable cloud backup.'**
  String get guestModeWarning;

  /// Title of the prayer debug page
  ///
  /// In en, this message translates to:
  /// **'Prayer Debug'**
  String get prayerDebugTitle;

  /// Button to rewarm the prayer cache
  ///
  /// In en, this message translates to:
  /// **'Rewarm 30-Day Cache'**
  String get prayerDebugRewarm;

  /// Section header for location info on prayer debug page
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get prayerDebugLocation;

  /// Section header for calculation settings on prayer debug page
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get prayerDebugCalculation;

  /// Section header for today's times on prayer debug page
  ///
  /// In en, this message translates to:
  /// **'Today\'s Prayer Times'**
  String get prayerDebugTodayTimes;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get navYou;

  /// No description provided for @prayerAt.
  ///
  /// In en, this message translates to:
  /// **'{prayer} {time}'**
  String prayerAt(String prayer, String time);

  /// No description provided for @inHours.
  ///
  /// In en, this message translates to:
  /// **'in {h, plural, =1{1 hour} other{{h} hours}}'**
  String inHours(int h);

  /// No description provided for @inMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {m, plural, =1{1 minute} other{{m} minutes}}'**
  String inMinutes(int m);

  /// No description provided for @inHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {h, plural, =1{1 hour} other{{h} hours}} {m} min'**
  String inHoursMinutes(int h, int m);

  /// No description provided for @timeNow.
  ///
  /// In en, this message translates to:
  /// **'Time to pray'**
  String get timeNow;

  /// No description provided for @durHours.
  ///
  /// In en, this message translates to:
  /// **'{h}h'**
  String durHours(String h);

  /// No description provided for @durMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m}m'**
  String durMinutes(String m);

  /// No description provided for @durHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String durHoursMinutes(String h, String m);

  /// No description provided for @sleepBy.
  ///
  /// In en, this message translates to:
  /// **'Sleep by {time} for {hours, plural, =1{1 hour} other{{hours} hours}}'**
  String sleepBy(String time, int hours);

  /// No description provided for @minutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{m, plural, =1{1 minute left} other{{m} minutes left}}'**
  String minutesLeft(int m);

  /// No description provided for @nowUntil.
  ///
  /// In en, this message translates to:
  /// **'Now, until {time}'**
  String nowUntil(String time);

  /// No description provided for @nowLeft.
  ///
  /// In en, this message translates to:
  /// **'Now, {left}'**
  String nowLeft(String left);

  /// No description provided for @didYouPray.
  ///
  /// In en, this message translates to:
  /// **'Did you pray {prayer}?'**
  String didYouPray(String prayer);

  /// No description provided for @yesPrayed.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesPrayed;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @earlierToday.
  ///
  /// In en, this message translates to:
  /// **'Earlier today'**
  String get earlierToday;

  /// No description provided for @blocksCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}}'**
  String blocksCount(int n);

  /// No description provided for @todaysPrayers.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prayers'**
  String get todaysPrayers;

  /// No description provided for @prayersOf5.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5'**
  String prayersOf5(String n);

  /// No description provided for @blockSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get blockSkipped;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @skipForToday.
  ///
  /// In en, this message translates to:
  /// **'Skip for today'**
  String get skipForToday;

  /// No description provided for @intentionQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is your intention today?'**
  String get intentionQuestion;

  /// No description provided for @intentionHint.
  ///
  /// In en, this message translates to:
  /// **'One line is enough'**
  String get intentionHint;

  /// No description provided for @intentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your intention'**
  String get intentionTitle;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @reflectionQuestion.
  ///
  /// In en, this message translates to:
  /// **'How did today go?'**
  String get reflectionQuestion;

  /// No description provided for @reflectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get reflectionTitle;

  /// No description provided for @rebuildDay.
  ///
  /// In en, this message translates to:
  /// **'Rebuild this day'**
  String get rebuildDay;

  /// No description provided for @rebuildConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Rebuild this day?'**
  String get rebuildConfirmTitle;

  /// No description provided for @rebuildConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The schedule is made again from your settings. Anything you marked done or skipped today is cleared.'**
  String get rebuildConfirmBody;

  /// No description provided for @rebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild'**
  String get rebuild;

  /// No description provided for @buildingDay.
  ///
  /// In en, this message translates to:
  /// **'Building your day around the prayers'**
  String get buildingDay;

  /// No description provided for @noDayYet.
  ///
  /// In en, this message translates to:
  /// **'No schedule for this day'**
  String get noDayYet;

  /// No description provided for @noDayYetBody.
  ///
  /// In en, this message translates to:
  /// **'Build it from your prayer times and settings.'**
  String get noDayYetBody;

  /// No description provided for @buildDay.
  ///
  /// In en, this message translates to:
  /// **'Build this day'**
  String get buildDay;

  /// No description provided for @dayLoadError.
  ///
  /// In en, this message translates to:
  /// **'This day could not be loaded'**
  String get dayLoadError;

  /// No description provided for @dayLoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your location in You, then Prayer Times, and try again.'**
  String get dayLoadErrorBody;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get pickDay;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @skySemantics.
  ///
  /// In en, this message translates to:
  /// **'Prayer times: {times}'**
  String skySemantics(String times);

  /// No description provided for @blockSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get blockSleep;

  /// No description provided for @blockPrepare.
  ///
  /// In en, this message translates to:
  /// **'Get ready for {prayer}'**
  String blockPrepare(String prayer);

  /// No description provided for @blockPrepareSub.
  ///
  /// In en, this message translates to:
  /// **'Wudu, and wrap up your task'**
  String get blockPrepareSub;

  /// No description provided for @blockGoldenHour.
  ///
  /// In en, this message translates to:
  /// **'Golden hour'**
  String get blockGoldenHour;

  /// No description provided for @blockGoldenHourSub.
  ///
  /// In en, this message translates to:
  /// **'Quiet focus until sunrise'**
  String get blockGoldenHourSub;

  /// No description provided for @blockWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get blockWork;

  /// No description provided for @blockStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get blockStudy;

  /// No description provided for @blockDeepWork.
  ///
  /// In en, this message translates to:
  /// **'Deep work'**
  String get blockDeepWork;

  /// No description provided for @blockDeepWorkSub.
  ///
  /// In en, this message translates to:
  /// **'No interruptions'**
  String get blockDeepWorkSub;

  /// No description provided for @blockBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get blockBreak;

  /// No description provided for @blockWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get blockWorkout;

  /// No description provided for @blockQaylula.
  ///
  /// In en, this message translates to:
  /// **'Qaylula'**
  String get blockQaylula;

  /// No description provided for @blockQaylulaSub.
  ///
  /// In en, this message translates to:
  /// **'A short nap before Asr'**
  String get blockQaylulaSub;

  /// No description provided for @blockQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get blockQuran;

  /// No description provided for @blockQuranSub.
  ///
  /// In en, this message translates to:
  /// **'Your daily pages'**
  String get blockQuranSub;

  /// No description provided for @blockDhikr.
  ///
  /// In en, this message translates to:
  /// **'Dhikr'**
  String get blockDhikr;

  /// No description provided for @blockDhikrAfter.
  ///
  /// In en, this message translates to:
  /// **'Dhikr after {prayer}'**
  String blockDhikrAfter(String prayer);

  /// No description provided for @blockDhikrSub.
  ///
  /// In en, this message translates to:
  /// **'SubhanAllah, Alhamdulillah, Allahu Akbar'**
  String get blockDhikrSub;

  /// No description provided for @blockBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get blockBreakfast;

  /// No description provided for @blockLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get blockLunch;

  /// No description provided for @blockDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get blockDinner;

  /// No description provided for @blockSuhoor.
  ///
  /// In en, this message translates to:
  /// **'Suhoor'**
  String get blockSuhoor;

  /// No description provided for @blockIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get blockIftar;

  /// No description provided for @blockTarawih.
  ///
  /// In en, this message translates to:
  /// **'Tarawih'**
  String get blockTarawih;

  /// No description provided for @blockMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get blockMeal;

  /// No description provided for @blockFreeTime.
  ///
  /// In en, this message translates to:
  /// **'Free time'**
  String get blockFreeTime;

  /// No description provided for @blockFreeTimeSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get blockFreeTimeSub;

  /// No description provided for @blockMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning routine'**
  String get blockMorning;

  /// No description provided for @blockEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening wind-down'**
  String get blockEvening;

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get markNotDone;

  /// No description provided for @splashOffline.
  ///
  /// In en, this message translates to:
  /// **'Something did not load. You can carry on offline.'**
  String get splashOffline;

  /// No description provided for @ramadanOnBody.
  ///
  /// In en, this message translates to:
  /// **'Your full schedule is in the Ramadan tab.'**
  String get ramadanOnBody;

  /// No description provided for @ramadanOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your day around suhoor, iftar and tarawih.'**
  String get ramadanOfferBody;

  /// No description provided for @ramadanOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off Ramadan mode?'**
  String get ramadanOffTitle;

  /// No description provided for @ramadanOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your day goes back to the usual schedule.'**
  String get ramadanOffBody;

  /// No description provided for @prayedToGo.
  ///
  /// In en, this message translates to:
  /// **'{done} prayed, {left} to go'**
  String prayedToGo(String done, String left);

  /// No description provided for @allPrayed.
  ///
  /// In en, this message translates to:
  /// **'All five prayers done'**
  String get allPrayed;

  /// No description provided for @nonePrayed.
  ///
  /// In en, this message translates to:
  /// **'Five prayers today'**
  String get nonePrayed;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String streakDays(int n);

  /// No description provided for @habitNoStreak.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get habitNoStreak;

  /// No description provided for @habitInARow.
  ///
  /// In en, this message translates to:
  /// **'{days} in a row'**
  String habitInARow(String days);

  /// No description provided for @habitBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {days}'**
  String habitBest(String days);

  /// No description provided for @habitExcusedToday.
  ///
  /// In en, this message translates to:
  /// **'Excused today'**
  String get habitExcusedToday;

  /// No description provided for @habitLast14.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get habitLast14;

  /// No description provided for @habitDaysDone.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No days done} =1{1 day done} other{{n} days done}}'**
  String habitDaysDone(int n);

  /// No description provided for @habitRowHint.
  ///
  /// In en, this message translates to:
  /// **'Opens details'**
  String get habitRowHint;

  /// No description provided for @habitsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start with one small thing you can keep every day.'**
  String get habitsEmptyBody;

  /// No description provided for @habitsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your habits could not be loaded'**
  String get habitsLoadError;

  /// No description provided for @errorTryAgainBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is lost. Try again.'**
  String get errorTryAgainBody;

  /// No description provided for @habitExcuse.
  ///
  /// In en, this message translates to:
  /// **'Excuse today'**
  String get habitExcuse;

  /// No description provided for @habitExcuseBody.
  ///
  /// In en, this message translates to:
  /// **'Your streak stays as it is. Why are you skipping today?'**
  String get habitExcuseBody;

  /// No description provided for @excuseIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get excuseIllness;

  /// No description provided for @excuseTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get excuseTravel;

  /// No description provided for @excuseCycle.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get excuseCycle;

  /// No description provided for @excuseRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get excuseRamadan;

  /// No description provided for @excuseOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get excuseOther;

  /// No description provided for @habitDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get habitDelete;

  /// No description provided for @habitDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit?'**
  String get habitDeleteConfirm;

  /// No description provided for @habitDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its history and streak are deleted too. This cannot be undone.'**
  String get habitDeleteBody;

  /// No description provided for @buttonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get buttonDelete;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitName;

  /// No description provided for @habitNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: read 10 pages'**
  String get habitNameHint;

  /// No description provided for @habitNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Give the habit a name first.'**
  String get habitNameMissing;

  /// No description provided for @habitKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get habitKind;

  /// No description provided for @habitTarget.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get habitTarget;

  /// No description provided for @habitTimesWeek.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Once a week} other{{n} days a week}}'**
  String habitTimesWeek(int n);

  /// No description provided for @catSpiritual.
  ///
  /// In en, this message translates to:
  /// **'Worship'**
  String get catSpiritual;

  /// No description provided for @catFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get catFitness;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catWork.
  ///
  /// In en, this message translates to:
  /// **'Work and study'**
  String get catWork;

  /// No description provided for @catPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get catPersonal;

  /// No description provided for @habitPrayerNamed.
  ///
  /// In en, this message translates to:
  /// **'{prayer} prayer'**
  String habitPrayerNamed(String prayer);

  /// No description provided for @seedQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get seedQuran;

  /// No description provided for @seedMorningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get seedMorningAdhkar;

  /// No description provided for @seedEveningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Evening adhkar'**
  String get seedEveningAdhkar;

  /// No description provided for @seedSleepEarly.
  ///
  /// In en, this message translates to:
  /// **'Sleep early'**
  String get seedSleepEarly;

  /// No description provided for @seedWater.
  ///
  /// In en, this message translates to:
  /// **'Drink 8 glasses of water'**
  String get seedWater;

  /// No description provided for @seedQaylula.
  ///
  /// In en, this message translates to:
  /// **'Qaylula nap'**
  String get seedQaylula;

  /// No description provided for @seedWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get seedWorkout;

  /// No description provided for @seedGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude journal'**
  String get seedGratitude;

  /// No description provided for @seedRead.
  ///
  /// In en, this message translates to:
  /// **'Read or learn'**
  String get seedRead;

  /// No description provided for @celebrateTitle.
  ///
  /// In en, this message translates to:
  /// **'{days} in a row'**
  String celebrateTitle(String days);

  /// No description provided for @celebrateBest.
  ///
  /// In en, this message translates to:
  /// **'A new best for you'**
  String get celebrateBest;

  /// No description provided for @tapToClose.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to close'**
  String get tapToClose;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodQuarter.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get periodQuarter;

  /// No description provided for @insightsOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} prayers'**
  String insightsOf(String done, String total);

  /// No description provided for @insightsCare.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} prayers, {prayer} needs care'**
  String insightsCare(String done, String total, String prayer);

  /// No description provided for @insightsAll.
  ///
  /// In en, this message translates to:
  /// **'All {total} prayers'**
  String insightsAll(String total);

  /// No description provided for @insightsNone.
  ///
  /// In en, this message translates to:
  /// **'Your first prayer starts this page'**
  String get insightsNone;

  /// No description provided for @insightsMissedOn.
  ///
  /// In en, this message translates to:
  /// **'{prayer} was missed on {days}.'**
  String insightsMissedOn(String prayer, String days);

  /// No description provided for @insightsPrayerDays.
  ///
  /// In en, this message translates to:
  /// **'{prayer}: {done} of {total} days'**
  String insightsPrayerDays(String prayer, String done, String total);

  /// No description provided for @insightsHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get insightsHabits;

  /// No description provided for @insightsNoHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits you keep will show here.'**
  String get insightsNoHabits;

  /// No description provided for @insightsScore.
  ///
  /// In en, this message translates to:
  /// **'Week by week'**
  String get insightsScore;

  /// No description provided for @insightsScoreNote.
  ///
  /// In en, this message translates to:
  /// **'Out of 100. Half of it is prayer, then Quran, habits and workouts.'**
  String get insightsScoreNote;

  /// No description provided for @insightsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get insightsCalendar;

  /// No description provided for @insightsCalendarNote.
  ///
  /// In en, this message translates to:
  /// **'The fuller the arch, the fuller the day.'**
  String get insightsCalendarNote;

  /// No description provided for @insightsDayLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}: {percent} percent'**
  String insightsDayLabel(String date, String percent);

  /// No description provided for @insightsError.
  ///
  /// In en, this message translates to:
  /// **'Insights could not be loaded'**
  String get insightsError;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'{a} and {b}'**
  String listAnd(String a, String b);

  /// No description provided for @ramTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {day}'**
  String ramTitle(String day);

  /// No description provided for @ramLastTen.
  ///
  /// In en, this message translates to:
  /// **'Last ten nights'**
  String get ramLastTen;

  /// No description provided for @ramLastTenOdd.
  ///
  /// In en, this message translates to:
  /// **'Odd night of the last ten'**
  String get ramLastTenOdd;

  /// No description provided for @ramIftarIn.
  ///
  /// In en, this message translates to:
  /// **'Iftar {countdown}'**
  String ramIftarIn(String countdown);

  /// No description provided for @ramSuhoorEnds.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends {countdown}'**
  String ramSuhoorEnds(String countdown);

  /// No description provided for @ramFastDone.
  ///
  /// In en, this message translates to:
  /// **'Fast complete'**
  String get ramFastDone;

  /// No description provided for @ramFastLength.
  ///
  /// In en, this message translates to:
  /// **'{duration} of fasting'**
  String ramFastLength(String duration);

  /// No description provided for @ramSuhoorEnd.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends'**
  String get ramSuhoorEnd;

  /// No description provided for @ramSettings.
  ///
  /// In en, this message translates to:
  /// **'Ramadan settings'**
  String get ramSettings;

  /// No description provided for @ramBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building your Ramadan day'**
  String get ramBuilding;

  /// No description provided for @ramEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Ramadan schedule yet'**
  String get ramEmpty;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @insightsNoCalendar.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded'**
  String get insightsNoCalendar;

  /// No description provided for @prayersOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String prayersOfTotal(String n, String total);

  /// No description provided for @setPersonal.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get setPersonal;

  /// No description provided for @setPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get setPrayer;

  /// No description provided for @setApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get setApp;

  /// No description provided for @setData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get setData;

  /// No description provided for @setProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Name, work hours, sleep and Quran goal'**
  String get setProfileSub;

  /// No description provided for @setPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get setPrayerTitle;

  /// No description provided for @setPrayerSub.
  ///
  /// In en, this message translates to:
  /// **'Calculation method, Asr and time to prepare'**
  String get setPrayerSub;

  /// No description provided for @setRamadanSub.
  ///
  /// In en, this message translates to:
  /// **'Suhoor, iftar and tarawih'**
  String get setRamadanSub;

  /// No description provided for @setNotifSub.
  ///
  /// In en, this message translates to:
  /// **'Which prayers and reminders reach you'**
  String get setNotifSub;

  /// No description provided for @setAppearanceSub.
  ///
  /// In en, this message translates to:
  /// **'Theme, language, dates and time'**
  String get setAppearanceSub;

  /// No description provided for @setDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and privacy'**
  String get setDataTitle;

  /// No description provided for @setDataSub.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup, privacy and reset'**
  String get setDataSub;

  /// No description provided for @setDebug.
  ///
  /// In en, this message translates to:
  /// **'Prayer debug'**
  String get setDebug;

  /// No description provided for @setLoadError.
  ///
  /// In en, this message translates to:
  /// **'Settings could not be loaded'**
  String get setLoadError;

  /// No description provided for @setVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String setVersion(String v);

  /// No description provided for @syncGuest.
  ///
  /// In en, this message translates to:
  /// **'On this device only'**
  String get syncGuest;

  /// No description provided for @syncBusy.
  ///
  /// In en, this message translates to:
  /// **'Backing up'**
  String get syncBusy;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Backed up {when}'**
  String syncDone(String when);

  /// No description provided for @syncNone.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get syncNone;

  /// No description provided for @agoNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m} min ago'**
  String agoMinutes(String m);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{h} h ago'**
  String agoHours(String h);

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get themeSystem;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @dateTime.
  ///
  /// In en, this message translates to:
  /// **'Dates and time'**
  String get dateTime;

  /// No description provided for @showHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri date'**
  String get showHijri;

  /// No description provided for @showHijriSub.
  ///
  /// In en, this message translates to:
  /// **'Next to the date on Today'**
  String get showHijriSub;

  /// No description provided for @use24h.
  ///
  /// In en, this message translates to:
  /// **'24-hour time'**
  String get use24h;

  /// No description provided for @use24hSub.
  ///
  /// In en, this message translates to:
  /// **'14:30 in place of 2:30 PM'**
  String get use24hSub;

  /// No description provided for @notifPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get notifPrayers;

  /// No description provided for @notifPrayersSub.
  ///
  /// In en, this message translates to:
  /// **'One alert to get ready and one when the time comes in.'**
  String get notifPrayersSub;

  /// No description provided for @notifReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifReminders;

  /// No description provided for @notifHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get notifHabits;

  /// No description provided for @notifHabitsSub.
  ///
  /// In en, this message translates to:
  /// **'Every evening at {time}'**
  String notifHabitsSub(String time);

  /// No description provided for @notifQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get notifQuran;

  /// No description provided for @notifQuranSub.
  ///
  /// In en, this message translates to:
  /// **'Half an hour after Fajr'**
  String get notifQuranSub;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietHoursSub.
  ///
  /// In en, this message translates to:
  /// **'No alerts at all in this window, prayers included'**
  String get quietHoursSub;

  /// No description provided for @quietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get quietFrom;

  /// No description provided for @quietTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get quietTo;

  /// No description provided for @calcMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calcMethod;

  /// No description provided for @calcMethodSub.
  ///
  /// In en, this message translates to:
  /// **'Use the one your local mosque follows.'**
  String get calcMethodSub;

  /// No description provided for @asrTime.
  ///
  /// In en, this message translates to:
  /// **'Asr time'**
  String get asrTime;

  /// No description provided for @prepareTime.
  ///
  /// In en, this message translates to:
  /// **'Time to prepare'**
  String get prepareTime;

  /// No description provided for @prepareTimeSub.
  ///
  /// In en, this message translates to:
  /// **'Kept free before every prayer for wudu.'**
  String get prepareTimeSub;

  /// No description provided for @minutesOf.
  ///
  /// In en, this message translates to:
  /// **'{m, plural, =0{None} =1{1 minute} other{{m} minutes}}'**
  String minutesOf(int m);

  /// No description provided for @hoursOf.
  ///
  /// In en, this message translates to:
  /// **'{h, plural, =1{1 hour} other{{h} hours}}'**
  String hoursOf(int h);

  /// No description provided for @saveRebuilds.
  ///
  /// In en, this message translates to:
  /// **'Saving builds today again around your changes. Prayers you marked stay marked.'**
  String get saveRebuilds;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Your changes could not be saved. Try again.'**
  String get saveFailed;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get fieldCity;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get nameRequired;

  /// No description provided for @fieldWork.
  ///
  /// In en, this message translates to:
  /// **'Work or study'**
  String get fieldWork;

  /// No description provided for @fieldWorkStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get fieldWorkStart;

  /// No description provided for @fieldWorkEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get fieldWorkEnd;

  /// No description provided for @fieldWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get fieldWorkDays;

  /// No description provided for @fieldGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get fieldGoals;

  /// No description provided for @quranADay.
  ///
  /// In en, this message translates to:
  /// **'Quran a day'**
  String get quranADay;

  /// No description provided for @pagesOf.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No goal yet} =1{1 page} other{{n} pages}}'**
  String pagesOf(int n);

  /// No description provided for @khatmIn.
  ///
  /// In en, this message translates to:
  /// **'The whole Quran in about {d, plural, =1{1 day} other{{d} days}}'**
  String khatmIn(int d);

  /// No description provided for @sleepANight.
  ///
  /// In en, this message translates to:
  /// **'Sleep a night'**
  String get sleepANight;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @backupRowSub.
  ///
  /// In en, this message translates to:
  /// **'Save a copy and bring it back'**
  String get backupRowSub;

  /// No description provided for @notifRefused.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off on this phone'**
  String get notifRefused;

  /// No description provided for @notifRefusedSub.
  ///
  /// In en, this message translates to:
  /// **'No adhan or reminder can reach you. Tap to allow them.'**
  String get notifRefusedSub;

  /// No description provided for @privacyFull.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyFull;

  /// No description provided for @privacyFullSub.
  ///
  /// In en, this message translates to:
  /// **'Opens in the browser'**
  String get privacyFullSub;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened. Check the internet and try again.'**
  String get linkFailed;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyBody1.
  ///
  /// In en, this message translates to:
  /// **'Your prayers, habits and schedule are kept on this device. Your location is used only to work out prayer times.'**
  String get privacyBody1;

  /// No description provided for @privacyBody2.
  ///
  /// In en, this message translates to:
  /// **'If you sign in and use cloud backup, a copy is stored in your own account so you can restore it. Without signing in, five things use the internet: recitations, which play from everyayah.com, and the longer tafsir books, both only when you open them; crash reports with no personal details, a check for urgent security updates, and App news, which gives this phone an anonymous number so messages can reach it. You can turn App news off in Notifications.'**
  String get privacyBody2;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Theme, alerts and dates go back to how they were'**
  String get resetSettingsSub;

  /// No description provided for @resetSettingsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset settings?'**
  String get resetSettingsConfirm;

  /// No description provided for @resetSettingsDone.
  ///
  /// In en, this message translates to:
  /// **'Settings reset'**
  String get resetSettingsDone;

  /// No description provided for @buttonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get buttonReset;

  /// No description provided for @resetApp.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get resetApp;

  /// No description provided for @resetAppSub.
  ///
  /// In en, this message translates to:
  /// **'Erase all data and start again'**
  String get resetAppSub;

  /// No description provided for @resetAppConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get resetAppConfirm;

  /// No description provided for @resetAppBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, habits, streaks and schedule are erased from this device. This cannot be undone.'**
  String get resetAppBody;

  /// No description provided for @bkNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get bkNever;

  /// No description provided for @bkLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get bkLast;

  /// No description provided for @bkRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get bkRestore;

  /// No description provided for @bkRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get bkRestoreConfirm;

  /// No description provided for @bkRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'What is on this device is replaced with the backup from {date}.'**
  String bkRestoreBody(String date);

  /// No description provided for @bkRestored.
  ///
  /// In en, this message translates to:
  /// **'Your data is back.'**
  String get bkRestored;

  /// No description provided for @bkRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent backups'**
  String get bkRecent;

  /// No description provided for @bkHabits.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 habit} other{{n} habits}}'**
  String bkHabits(int n);

  /// No description provided for @bkGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup needs an account'**
  String get bkGuestTitle;

  /// No description provided for @bkGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Everything is on this device only. Sign in with Google to keep a copy and restore it on another phone.'**
  String get bkGuestBody;

  /// No description provided for @authIntro.
  ///
  /// In en, this message translates to:
  /// **'Your day, built around your prayers.'**
  String get authIntro;

  /// No description provided for @authGuestNote.
  ///
  /// In en, this message translates to:
  /// **'As a guest, your data stays on this device. You can sign in later.'**
  String get authGuestNote;

  /// No description provided for @authSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get authSigningIn;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in did not work. Try again, or continue as a guest.'**
  String get authFailed;

  /// No description provided for @obStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String obStep(String n, String total);

  /// No description provided for @obWelcome.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum'**
  String get obWelcome;

  /// No description provided for @obWelcomeSub.
  ///
  /// In en, this message translates to:
  /// **'A few questions, then your first day is ready.'**
  String get obWelcomeSub;

  /// No description provided for @obYourName.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get obYourName;

  /// No description provided for @obNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your first name'**
  String get obNameHint;

  /// No description provided for @obIAm.
  ///
  /// In en, this message translates to:
  /// **'I am'**
  String get obIAm;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'A man'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'A woman'**
  String get female;

  /// No description provided for @obCycleNote.
  ///
  /// In en, this message translates to:
  /// **'Streaks can pause during your period. You choose this at the end.'**
  String get obCycleNote;

  /// No description provided for @obWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'What fills your days?'**
  String get obWorkTitle;

  /// No description provided for @obWorkSub.
  ///
  /// In en, this message translates to:
  /// **'It decides where focus time goes.'**
  String get obWorkSub;

  /// No description provided for @obHoursWork.
  ///
  /// In en, this message translates to:
  /// **'When do you work?'**
  String get obHoursWork;

  /// No description provided for @obHoursStudy.
  ///
  /// In en, this message translates to:
  /// **'When do you study?'**
  String get obHoursStudy;

  /// No description provided for @obHoursHome.
  ///
  /// In en, this message translates to:
  /// **'When are you busy at home?'**
  String get obHoursHome;

  /// No description provided for @obHoursSub.
  ///
  /// In en, this message translates to:
  /// **'Prayers always come first, with time to get ready.'**
  String get obHoursSub;

  /// No description provided for @obEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get obEndAfterStart;

  /// No description provided for @obMonFri.
  ///
  /// In en, this message translates to:
  /// **'Mon to Fri'**
  String get obMonFri;

  /// No description provided for @obSunThu.
  ///
  /// In en, this message translates to:
  /// **'Sun to Thu'**
  String get obSunThu;

  /// No description provided for @obPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you pray?'**
  String get obPlaceTitle;

  /// No description provided for @obPlaceSub.
  ///
  /// In en, this message translates to:
  /// **'Prayer times depend on where you are.'**
  String get obPlaceSub;

  /// No description provided for @obUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get obUseLocation;

  /// No description provided for @obLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding you'**
  String get obLocating;

  /// No description provided for @obOrCity.
  ///
  /// In en, this message translates to:
  /// **'Or choose a city'**
  String get obOrCity;

  /// No description provided for @obChooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get obChooseCity;

  /// No description provided for @obChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get obChange;

  /// No description provided for @obFitTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you work out?'**
  String get obFitTitle;

  /// No description provided for @obFitSub.
  ///
  /// In en, this message translates to:
  /// **'Workouts are placed between prayers. Choose any, or skip.'**
  String get obFitSub;

  /// No description provided for @obFitLength.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get obFitLength;

  /// No description provided for @obFitWhen.
  ///
  /// In en, this message translates to:
  /// **'Best time'**
  String get obFitWhen;

  /// No description provided for @obSleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep and Quran'**
  String get obSleepTitle;

  /// No description provided for @obSleepSub.
  ///
  /// In en, this message translates to:
  /// **'The last step. You can change all of this later.'**
  String get obSleepSub;

  /// No description provided for @obWake.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get obWake;

  /// No description provided for @obAtFajr.
  ///
  /// In en, this message translates to:
  /// **'At Fajr'**
  String get obAtFajr;

  /// No description provided for @obBeforeFajr.
  ///
  /// In en, this message translates to:
  /// **'{m} min before Fajr'**
  String obBeforeFajr(String m);

  /// No description provided for @obAfterFajr.
  ///
  /// In en, this message translates to:
  /// **'{m} min after Fajr'**
  String obAfterFajr(String m);

  /// No description provided for @obCycle.
  ///
  /// In en, this message translates to:
  /// **'Pause streaks during my period'**
  String get obCycle;

  /// No description provided for @obCycleSub.
  ///
  /// In en, this message translates to:
  /// **'Prayer and Quran streaks wait and do not break.'**
  String get obCycleSub;

  /// No description provided for @obFinish.
  ///
  /// In en, this message translates to:
  /// **'Build my day'**
  String get obFinish;

  /// No description provided for @obErrName.
  ///
  /// In en, this message translates to:
  /// **'Write a name of at least two letters.'**
  String get obErrName;

  /// No description provided for @obErrWork.
  ///
  /// In en, this message translates to:
  /// **'Choose what you do.'**
  String get obErrWork;

  /// No description provided for @obErrHours.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day, and an end after the start.'**
  String get obErrHours;

  /// No description provided for @obErrPlace.
  ///
  /// In en, this message translates to:
  /// **'Use your location or choose a city.'**
  String get obErrPlace;

  /// No description provided for @obErrLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be found. Turn location on and allow it for this app, or choose a city.'**
  String get obErrLocation;

  /// No description provided for @ramWakeBefore.
  ///
  /// In en, this message translates to:
  /// **'Wake before Fajr'**
  String get ramWakeBefore;

  /// No description provided for @ramMealLength.
  ///
  /// In en, this message translates to:
  /// **'Time to eat'**
  String get ramMealLength;

  /// No description provided for @ramGathering.
  ///
  /// In en, this message translates to:
  /// **'Iftar with others'**
  String get ramGathering;

  /// No description provided for @ramGatheringSub.
  ///
  /// In en, this message translates to:
  /// **'Keeps more time free after Maghrib'**
  String get ramGatheringSub;

  /// No description provided for @ramPrayTarawih.
  ///
  /// In en, this message translates to:
  /// **'Pray tarawih'**
  String get ramPrayTarawih;

  /// No description provided for @ramLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get ramLength;

  /// No description provided for @ramWitr.
  ///
  /// In en, this message translates to:
  /// **'Include witr'**
  String get ramWitr;

  /// No description provided for @ramQadr.
  ///
  /// In en, this message translates to:
  /// **'Longer nights at the end'**
  String get ramQadr;

  /// No description provided for @ramQadrSub.
  ///
  /// In en, this message translates to:
  /// **'More night prayer on the odd nights'**
  String get ramQadrSub;

  /// No description provided for @ramShortWork.
  ///
  /// In en, this message translates to:
  /// **'Shorter work day'**
  String get ramShortWork;

  /// No description provided for @ramWorkEnds.
  ///
  /// In en, this message translates to:
  /// **'Work ends'**
  String get ramWorkEnds;

  /// No description provided for @ramNight.
  ///
  /// In en, this message translates to:
  /// **'At night'**
  String get ramNight;

  /// No description provided for @ramNap.
  ///
  /// In en, this message translates to:
  /// **'Qaylula'**
  String get ramNap;

  /// No description provided for @ramSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get ramSleep;

  /// No description provided for @notifPrepareTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} soon'**
  String notifPrepareTitle(String prayer);

  /// No description provided for @notifPrepareBody.
  ///
  /// In en, this message translates to:
  /// **'{prayer} is in {minutes}. Time for wudu.'**
  String notifPrepareBody(String prayer, String minutes);

  /// No description provided for @notifPrayTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer}'**
  String notifPrayTitle(String prayer);

  /// No description provided for @notifPrayBody.
  ///
  /// In en, this message translates to:
  /// **'It is time to pray {prayer}.'**
  String notifPrayBody(String prayer);

  /// No description provided for @notifQuranTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Quran pages'**
  String get notifQuranTitle;

  /// No description provided for @notifQuranBody.
  ///
  /// In en, this message translates to:
  /// **'A quiet half hour after Fajr is a good time for it.'**
  String get notifQuranBody;

  /// No description provided for @notifHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Your habits today'**
  String get notifHabitTitle;

  /// No description provided for @notifHabitBody.
  ///
  /// In en, this message translates to:
  /// **'Mark what you kept before the day ends.'**
  String get notifHabitBody;

  /// No description provided for @notifChannelPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get notifChannelPrayer;

  /// No description provided for @notifChannelPrepare.
  ///
  /// In en, this message translates to:
  /// **'Get ready for prayer'**
  String get notifChannelPrepare;

  /// No description provided for @notifChannelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelReminders;

  /// No description provided for @bkFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and try again.'**
  String get bkFailed;

  /// No description provided for @bkTapToRestore.
  ///
  /// In en, this message translates to:
  /// **'Tap a backup to restore it.'**
  String get bkTapToRestore;

  /// No description provided for @buttonDismiss.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get buttonDismiss;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutSub.
  ///
  /// In en, this message translates to:
  /// **'Back to the sign-in screen'**
  String get signOutSub;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Removes your account and every cloud backup'**
  String get deleteAccountSub;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your account and all cloud backups are deleted for good. What is on this device stays. Google asks you to sign in once more first.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted.'**
  String get deleteAccountDone;

  /// No description provided for @notifUpdates.
  ///
  /// In en, this message translates to:
  /// **'App news'**
  String get notifUpdates;

  /// No description provided for @notifUpdatesSub.
  ///
  /// In en, this message translates to:
  /// **'Now and then, about new features'**
  String get notifUpdatesSub;

  /// No description provided for @adhanVoice.
  ///
  /// In en, this message translates to:
  /// **'Adhan voice'**
  String get adhanVoice;

  /// No description provided for @adhanVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'Plays when a prayer comes in, at your phone\'s notification volume. Silent mode keeps it quiet.'**
  String get adhanVoiceSub;

  /// No description provided for @adhanChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a voice'**
  String get adhanChoose;

  /// No description provided for @adhanKhalafOne.
  ///
  /// In en, this message translates to:
  /// **'Ahmed Khalaf'**
  String get adhanKhalafOne;

  /// No description provided for @adhanKhalafTwo.
  ///
  /// In en, this message translates to:
  /// **'Ahmed Khalaf, second recording'**
  String get adhanKhalafTwo;

  /// No description provided for @adhanAaqib.
  ///
  /// In en, this message translates to:
  /// **'Aaqib Azeez'**
  String get adhanAaqib;

  /// No description provided for @adhanAsim.
  ///
  /// In en, this message translates to:
  /// **'Asim Javed'**
  String get adhanAsim;

  /// No description provided for @adhanPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s notification sound'**
  String get adhanPhone;

  /// No description provided for @adhanPhoneSub.
  ///
  /// In en, this message translates to:
  /// **'A short sound, no adhan'**
  String get adhanPhoneSub;

  /// No description provided for @adhanFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get adhanFajr;

  /// No description provided for @adhanFajrSub.
  ///
  /// In en, this message translates to:
  /// **'Fajr has its own adhan, with “prayer is better than sleep”, whichever voice you choose above.'**
  String get adhanFajrSub;

  /// No description provided for @adhanPlay.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get adhanPlay;

  /// No description provided for @adhanStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get adhanStop;

  /// No description provided for @adhanPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing now'**
  String get adhanPlaying;

  /// No description provided for @adhanCredits.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get adhanCredits;

  /// No description provided for @adhanCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Ahmed Khalaf: CC BY 4.0, from github.com/nandxorandor/Athan. Aaqib Azeez: CC0, from Wikimedia Commons. Asim Javed: CC0, from the Internet Archive. Volume evened out and silence trimmed.'**
  String get adhanCreditsBody;

  /// No description provided for @notifChannelFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr adhan'**
  String get notifChannelFajr;

  /// No description provided for @adhanOwn.
  ///
  /// In en, this message translates to:
  /// **'A file on your phone'**
  String get adhanOwn;

  /// No description provided for @adhanOwnSub.
  ///
  /// In en, this message translates to:
  /// **'Use any adhan you have as an audio file'**
  String get adhanOwnSub;

  /// No description provided for @adhanOwnPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get adhanOwnPick;

  /// No description provided for @adhanOwnChange.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get adhanOwnChange;

  /// No description provided for @adhanOwnNote.
  ///
  /// In en, this message translates to:
  /// **'Your file stays on this phone. The app doesn\'t upload it or include it in backups.'**
  String get adhanOwnNote;

  /// No description provided for @adhanOwnError.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be used. Choose an audio file of up to 10 minutes.'**
  String get adhanOwnError;

  /// No description provided for @adhanFajrBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Ahmed Khalaf, Fajr'**
  String get adhanFajrBuiltIn;

  /// No description provided for @adhanFajrOwnSub.
  ///
  /// In en, this message translates to:
  /// **'It should have “prayer is better than sleep”'**
  String get adhanFajrOwnSub;

  /// No description provided for @restoreLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for your saved data…'**
  String get restoreLooking;

  /// No description provided for @restoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your saved data could not be loaded'**
  String get restoreFailedTitle;

  /// No description provided for @restoreFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again, so you don\'t have to enter everything again.'**
  String get restoreFailedBody;

  /// No description provided for @restoreSkip.
  ///
  /// In en, this message translates to:
  /// **'Set up from the start'**
  String get restoreSkip;

  /// No description provided for @bkChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Which data do you want?'**
  String get bkChoiceTitle;

  /// No description provided for @bkChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Your account has data saved on {date}, and this phone has its own. Choose the one to carry on with.'**
  String bkChoiceBody(String date);

  /// No description provided for @bkChoiceAccount.
  ///
  /// In en, this message translates to:
  /// **'My account\'s data'**
  String get bkChoiceAccount;

  /// No description provided for @bkChoicePhone.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s data'**
  String get bkChoicePhone;

  /// No description provided for @bkAuto.
  ///
  /// In en, this message translates to:
  /// **'Your data is saved to your account by itself after every change, and comes back when you sign in.'**
  String get bkAuto;

  /// No description provided for @signOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get signOutAll;

  /// No description provided for @signOutAllSub.
  ///
  /// In en, this message translates to:
  /// **'For a lost phone, or one you signed in on and left'**
  String get signOutAllSub;

  /// No description provided for @signOutAllBody.
  ///
  /// In en, this message translates to:
  /// **'Every device goes back to the sign-in screen, this one included, and your cloud data stays closed until someone signs in again.'**
  String get signOutAllBody;

  /// No description provided for @signOutAllDone.
  ///
  /// In en, this message translates to:
  /// **'All devices are signed out.'**
  String get signOutAllDone;

  /// No description provided for @sessionEnded.
  ///
  /// In en, this message translates to:
  /// **'You were signed out from another device. Sign in to open your data.'**
  String get sessionEnded;

  /// No description provided for @lockedDataTitle.
  ///
  /// In en, this message translates to:
  /// **'This phone holds another account\'s data'**
  String get lockedDataTitle;

  /// No description provided for @lockedDataBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to that account to open it. Starting fresh removes it from this phone. What was saved to that account stays there.'**
  String get lockedDataBody;

  /// No description provided for @lockedDataStart.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get lockedDataStart;

  /// No description provided for @otherAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Whose data is this?'**
  String get otherAccountTitle;

  /// No description provided for @otherAccountBody.
  ///
  /// In en, this message translates to:
  /// **'The data on this phone was saved to a different account. Saving it here puts it in the account you have just signed in to.'**
  String get otherAccountBody;

  /// No description provided for @otherAccountSave.
  ///
  /// In en, this message translates to:
  /// **'Save to this account'**
  String get otherAccountSave;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Please update the app'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'This version has a security problem that the new one fixes. Your data on this phone is kept.'**
  String get updateBody;

  /// No description provided for @updateButton.
  ///
  /// In en, this message translates to:
  /// **'Get the update'**
  String get updateButton;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened.'**
  String get updateFailed;

  /// No description provided for @quranOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the mushaf'**
  String get quranOpen;

  /// No description provided for @quranContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get quranContinue;

  /// No description provided for @quranTitle.
  ///
  /// In en, this message translates to:
  /// **'The Holy Quran'**
  String get quranTitle;

  /// No description provided for @quranAt.
  ///
  /// In en, this message translates to:
  /// **'{surah}, page {page}'**
  String quranAt(String surah, String page);

  /// No description provided for @quranSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get quranSurahs;

  /// No description provided for @quranJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get quranJuz;

  /// No description provided for @quranBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get quranBookmarks;

  /// No description provided for @quranJuzNumber.
  ///
  /// In en, this message translates to:
  /// **'Juz {n}'**
  String quranJuzNumber(String n);

  /// No description provided for @quranPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String quranPageNumber(String n);

  /// No description provided for @quranAyahs.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 ayah} other{{n} ayahs}}'**
  String quranAyahs(int n);

  /// No description provided for @quranMakki.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get quranMakki;

  /// No description provided for @quranMadani.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get quranMadani;

  /// No description provided for @quranNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet. Long-press an ayah in the mushaf, then choose Bookmark.'**
  String get quranNoBookmarks;

  /// No description provided for @quranSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the Quran'**
  String get quranSearch;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Words, a surah, 2:255 or a page'**
  String get quranSearchHint;

  /// No description provided for @quranSearchNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try fewer words.'**
  String get quranSearchNone;

  /// No description provided for @quranFound.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 ayah found} other{{n} ayahs found}}'**
  String quranFound(int n);

  /// No description provided for @quranHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press an ayah to select it, then tap another to select up to it'**
  String get quranHint;

  /// No description provided for @quranCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get quranCopy;

  /// No description provided for @quranCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get quranCopied;

  /// No description provided for @quranTafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get quranTafsir;

  /// No description provided for @quranListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get quranListen;

  /// No description provided for @quranBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get quranBookmark;

  /// No description provided for @quranUnbookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove mark'**
  String get quranUnbookmark;

  /// No description provided for @quranClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get quranClear;

  /// No description provided for @quranOptions.
  ///
  /// In en, this message translates to:
  /// **'Mushaf options'**
  String get quranOptions;

  /// No description provided for @quranTajweed.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get quranTajweed;

  /// No description provided for @quranTajweedSub.
  ///
  /// In en, this message translates to:
  /// **'Each colour shows how the letter is read'**
  String get quranTajweedSub;

  /// No description provided for @tajNecessary.
  ///
  /// In en, this message translates to:
  /// **'Necessary madd, 6 counts'**
  String get tajNecessary;

  /// No description provided for @tajObligatory.
  ///
  /// In en, this message translates to:
  /// **'Madd before a hamza, 4 or 5 counts'**
  String get tajObligatory;

  /// No description provided for @tajPermissible.
  ///
  /// In en, this message translates to:
  /// **'Madd when stopping, 2, 4 or 6 counts'**
  String get tajPermissible;

  /// No description provided for @tajNormal.
  ///
  /// In en, this message translates to:
  /// **'Small madd letter, 2 counts'**
  String get tajNormal;

  /// No description provided for @tajGhunnah.
  ///
  /// In en, this message translates to:
  /// **'Ghunnah or hidden noon, 2 counts'**
  String get tajGhunnah;

  /// No description provided for @tajHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy letter'**
  String get tajHeavy;

  /// No description provided for @tajQalqalah.
  ///
  /// In en, this message translates to:
  /// **'Qalqalah'**
  String get tajQalqalah;

  /// No description provided for @tajSilent.
  ///
  /// In en, this message translates to:
  /// **'Not pronounced'**
  String get tajSilent;

  /// No description provided for @quranReciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get quranReciter;

  /// No description provided for @quranReciterSub.
  ///
  /// In en, this message translates to:
  /// **'Plays from everyayah.com, so it needs internet'**
  String get quranReciterSub;

  /// No description provided for @quranSources.
  ///
  /// In en, this message translates to:
  /// **'The text and the page writing come from the King Fahd Complex in Madinah. The tajweed colours are by Dar Al-Maarifa. Both are free here and may not be sold.'**
  String get quranSources;

  /// No description provided for @quranPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'The recitation did not play. Check your internet and try again.'**
  String get quranPlayFailed;

  /// No description provided for @quranPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get quranPause;

  /// No description provided for @quranPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get quranPlay;

  /// No description provided for @quranRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get quranRepeat;

  /// No description provided for @quranStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get quranStop;

  /// No description provided for @quranNextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next ayah'**
  String get quranNextAyah;

  /// No description provided for @quranPreviousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous ayah'**
  String get quranPreviousAyah;

  /// No description provided for @quranBook.
  ///
  /// In en, this message translates to:
  /// **'Tafsir or translation'**
  String get quranBook;

  /// No description provided for @quranBookOnline.
  ///
  /// In en, this message translates to:
  /// **'Needs internet'**
  String get quranBookOnline;

  /// No description provided for @quranNoTafsir.
  ///
  /// In en, this message translates to:
  /// **'This book has no separate text for this ayah. See the ayahs around it.'**
  String get quranNoTafsir;

  /// No description provided for @quranTafsirFailed.
  ///
  /// In en, this message translates to:
  /// **'It could not be loaded. Check your internet, or choose At-Tafsir Al-Muyassar, which works without it.'**
  String get quranTafsirFailed;

  /// No description provided for @quranFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened.'**
  String get quranFailed;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @blockWitr.
  ///
  /// In en, this message translates to:
  /// **'Witr'**
  String get blockWitr;

  /// No description provided for @blockQiyam.
  ///
  /// In en, this message translates to:
  /// **'Night prayer'**
  String get blockQiyam;

  /// No description provided for @hijriAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust the Hijri date'**
  String get hijriAdjust;

  /// No description provided for @hijriAdjustSub.
  ///
  /// In en, this message translates to:
  /// **'For when the month starts earlier or later where you live. Today shows as {date}'**
  String hijriAdjustSub(String date);

  /// No description provided for @hijriBack2.
  ///
  /// In en, this message translates to:
  /// **'2 days back'**
  String get hijriBack2;

  /// No description provided for @hijriBack1.
  ///
  /// In en, this message translates to:
  /// **'1 day back'**
  String get hijriBack1;

  /// No description provided for @hijriSame.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get hijriSame;

  /// No description provided for @hijriAhead1.
  ///
  /// In en, this message translates to:
  /// **'1 day ahead'**
  String get hijriAhead1;

  /// No description provided for @hijriAhead2.
  ///
  /// In en, this message translates to:
  /// **'2 days ahead'**
  String get hijriAhead2;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right {degrees}°'**
  String qiblaTurnRight(String degrees);

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left {degrees}°'**
  String qiblaTurnLeft(String degrees);

  /// No description provided for @qiblaFacing.
  ///
  /// In en, this message translates to:
  /// **'You face the qibla'**
  String get qiblaFacing;

  /// No description provided for @qiblaFromNorth.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° from north'**
  String qiblaFromNorth(String degrees);

  /// No description provided for @qiblaNorth.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get qiblaNorth;

  /// No description provided for @qiblaEast.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get qiblaEast;

  /// No description provided for @qiblaSouth.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get qiblaSouth;

  /// No description provided for @qiblaWest.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get qiblaWest;

  /// No description provided for @qiblaDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get qiblaDirection;

  /// No description provided for @qiblaDirectionValue.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° clockwise from true north'**
  String qiblaDirectionValue(String degrees);

  /// No description provided for @qiblaDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance to the Kaaba'**
  String get qiblaDistance;

  /// No description provided for @qiblaKilometres.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String qiblaKilometres(String km);

  /// No description provided for @qiblaPlace.
  ///
  /// In en, this message translates to:
  /// **'Worked out from'**
  String get qiblaPlace;

  /// No description provided for @qiblaHere.
  ///
  /// In en, this message translates to:
  /// **'Where you are now'**
  String get qiblaHere;

  /// No description provided for @qiblaLocating.
  ///
  /// In en, this message translates to:
  /// **'Looking for where you are'**
  String get qiblaLocating;

  /// No description provided for @qiblaUseHere.
  ///
  /// In en, this message translates to:
  /// **'Use where I am now'**
  String get qiblaUseHere;

  /// No description provided for @qiblaUseHereSub.
  ///
  /// In en, this message translates to:
  /// **'If you are outside {city}, the direction is different. Your place is not saved.'**
  String qiblaUseHereSub(String city);

  /// No description provided for @qiblaPlaceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off on this phone. Turn it on and try again.'**
  String get qiblaPlaceOff;

  /// No description provided for @qiblaPlaceRefused.
  ///
  /// In en, this message translates to:
  /// **'Location was not allowed, so the direction is for {city}.'**
  String qiblaPlaceRefused(String city);

  /// No description provided for @qiblaPlaceBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for this app. Tap to allow it in the phone\'s settings.'**
  String get qiblaPlaceBlocked;

  /// No description provided for @qiblaPlaceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Your place could not be found. Try again near a window.'**
  String get qiblaPlaceNotFound;

  /// No description provided for @qiblaCalibrate.
  ///
  /// In en, this message translates to:
  /// **'The compass needs adjusting'**
  String get qiblaCalibrate;

  /// No description provided for @qiblaCalibrateSub.
  ///
  /// In en, this message translates to:
  /// **'Move the phone in a figure of eight a few times, until this message goes.'**
  String get qiblaCalibrateSub;

  /// No description provided for @qiblaMagnet.
  ///
  /// In en, this message translates to:
  /// **'Something magnetic is near'**
  String get qiblaMagnet;

  /// No description provided for @qiblaMagnetSub.
  ///
  /// In en, this message translates to:
  /// **'Move away from metal, speakers or a magnetic case. The direction is not right until this message goes.'**
  String get qiblaMagnetSub;

  /// No description provided for @qiblaSunTitle.
  ///
  /// In en, this message translates to:
  /// **'Check it against the sun'**
  String get qiblaSunTitle;

  /// No description provided for @qiblaSunSub.
  ///
  /// In en, this message translates to:
  /// **'The sun on the circle is where the real sun is now. If they don\'t match, the compass needs adjusting.'**
  String get qiblaSunSub;

  /// No description provided for @qiblaNoCompass.
  ///
  /// In en, this message translates to:
  /// **'This phone has no compass'**
  String get qiblaNoCompass;

  /// No description provided for @qiblaNoCompassSun.
  ///
  /// In en, this message translates to:
  /// **'Point the top of the phone towards the sun, without looking at it: your shadow falls straight behind you. The arch then shows the qibla.'**
  String get qiblaNoCompassSun;

  /// No description provided for @qiblaNoCompassNorth.
  ///
  /// In en, this message translates to:
  /// **'Point the top of the phone to true north. The arch then shows the qibla.'**
  String get qiblaNoCompassNorth;

  /// No description provided for @qiblaToSun.
  ///
  /// In en, this message translates to:
  /// **'Point the top at the sun'**
  String get qiblaToSun;

  /// No description provided for @qiblaClose.
  ///
  /// In en, this message translates to:
  /// **'You are near the Kaaba'**
  String get qiblaClose;

  /// No description provided for @qiblaCloseSub.
  ///
  /// In en, this message translates to:
  /// **'This close, follow the direction of the mosque around you. The phone doesn\'t know your place exactly enough.'**
  String get qiblaCloseSub;

  /// No description provided for @qiblaDial.
  ///
  /// In en, this message translates to:
  /// **'The qibla is {degrees}° from north'**
  String qiblaDial(String degrees);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
