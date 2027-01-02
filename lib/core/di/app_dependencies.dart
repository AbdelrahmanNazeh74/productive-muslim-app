import 'dart:developer';
import 'dart:io' show Platform;

import 'package:dartz/dartz.dart';
import 'package:isar_community/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';
import 'environment_config.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/backup/data/services/isar_local_data_store.dart';
import '../../features/backup/data/services/prefs_backup_log.dart';
import '../../features/quran/data/page_fonts.dart';
import '../../features/quran/data/quran_library.dart';
import '../../features/quran/data/quran_marks_store.dart';
import '../../features/quran/data/tafsir_source.dart';
import '../../features/backup/domain/repositories/backup_repository.dart';
import '../../features/backup/domain/usecases/backup_usecases.dart';
import '../../features/backup/presentation/bloc/backup_bloc.dart';
import '../../features/habits/data/repositories/habits_repository_impl.dart';
import '../../features/habits/domain/repositories/habits_repository.dart';
import '../../features/habits/domain/usecases/habit_usecases.dart';
import '../../features/habits/domain/usecases/streak_calculator.dart';
import '../../features/habits/presentation/bloc/habits_bloc.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/usecases/onboarding_usecases.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../features/prayer/data/repositories/prayer_cache_repository_impl.dart';
import '../../features/prayer/data/repositories/prayer_time_service.dart';
import '../../features/prayer/domain/entities/prayer_times.dart';
import '../../features/prayer/domain/usecases/prayer_link.dart';
import '../../features/prayer/domain/repositories/prayer_cache_repository.dart';
import '../../features/ramadan/data/models/ramadan_profile_model.dart';
import '../../features/ramadan/domain/entities/ramadan_entities.dart';
import '../../features/ramadan/domain/usecases/hijri_converter.dart';
import '../usecases/usecase.dart';
import '../services/adhan_choice.dart';
import '../services/adhan_voice.dart';
import '../services/own_adhan.dart';
import '../services/prayer_cache_service.dart';
import '../services/push_service.dart';
import '../services/prayer_notification_planner.dart';
import '../services/prayer_notification_service.dart';
import '../services/widget_update_service.dart';
import '../../features/ramadan/domain/usecases/ramadan_timeline_generator.dart';
import '../../features/analytics/data/repositories/analytics_repository_impl.dart';
import '../../features/analytics/domain/repositories/analytics_repository.dart';
import '../../features/analytics/domain/usecases/analytics_usecases.dart';
import '../../features/analytics/presentation/bloc/analytics_bloc.dart';
import '../../features/ramadan/presentation/bloc/ramadan_bloc.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/data/services/settings_service.dart';
import '../../features/settings/domain/entities/app_settings.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/timeline/data/repositories/timeline_repository_impl.dart';
import '../../features/timeline/domain/repositories/timeline_repository.dart';
import '../../features/timeline/domain/usecases/timeline_generator_service.dart';
import '../../features/timeline/domain/usecases/timeline_usecases.dart';
import '../../features/timeline/presentation/bloc/timeline_bloc.dart';

class AppDependencies {
  AppDependencies._();

  static late Isar _isar;

  // ── Auth ──────────────────────────────────────────────────────────────────────
  static late AuthRepository authRepository;
  static late SignInWithGoogle signInWithGoogle;
  static late SignInAsGuest signInAsGuest;
  static late SignOut signOut;
  static late SignOutEverywhere signOutEverywhere;
  static late EndClosedSession endClosedSession;
  static late DeleteAccount deleteAccount;
  static late GetCurrentUser getCurrentAuthUser;
  static late WatchAuthState watchAuthState;

  // ── Backup ────────────────────────────────────────────────────────────────────
  static late BackupRepository backupRepository;
  static late BackupLog backupLog;
  static late QuranMarksStore quranMarks;

  /// Read from the app's own files, so they work before [init] as well.
  static QuranLibrary quran = QuranLibrary();
  static PageFonts pageFonts = PageFonts();
  static TafsirSource tafsir = TafsirSource(quran);
  static late IsarLocalDataStore localData;
  static late CheckAccount checkAccount;
  static late LinkAccount linkAccount;
  static late CreateBackup createBackup;
  static late RestoreBackup restoreBackup;
  static late ListBackups listBackups;

  // ── Repositories ─────────────────────────────────────────────────────────────
  static late OnboardingRepository onboardingRepository;
  static late TimelineRepository timelineRepository;
  static late HabitsRepository habitsRepository;

  // ── Prayer cache ──────────────────────────────────────────────────────────────
  static late PrayerCacheRepository prayerCacheRepository;
  static late PrayerCacheService prayerCacheService;

  // ── Services ─────────────────────────────────────────────────────────────────
  static late PrayerTimeService prayerTimeService;
  static late TimelineGeneratorService timelineGeneratorService;
  static late StreakCalculator streakCalculator;
  static late HijriConverter hijriConverter;
  static late RamadanTimelineGenerator ramadanTimelineGenerator;

  // ── Analytics ────────────────────────────────────────────────────────────────
  static late AnalyticsRepository analyticsRepository;
  static late GetAnalyticsSnapshot getAnalyticsSnapshot;
  static late GetWeeklyScoreSeries getWeeklyScoreSeries;
  static late GetMonthlyHeatmap getMonthlyHeatmap;

  // ── Use Cases — Onboarding ───────────────────────────────────────────────────
  static late SaveUserProfile saveUserProfile;
  static late GetUserProfile getUserProfile;
  static late UpdateUserProfile updateUserProfile;

  // ── Use Cases — Timeline ─────────────────────────────────────────────────────
  static late GenerateAndSaveTimeline generateAndSaveTimeline;
  static late GetTimeline getTimeline;
  static late ForgetDaysAhead forgetDaysAhead;
  static late CompleteBlock completeBlock;
  static late SkipBlock skipBlock;
  static late ReopenBlock reopenBlock;
  static late SetMorningIntention setMorningIntention;
  static late SetEveningReflection setEveningReflection;

  // ── Settings ─────────────────────────────────────────────────────────────────
  static late SettingsRepository settingsRepository;
  static late LoadSettings loadSettings;
  static late SaveSettings saveSettings;
  static late ResetSettings resetSettings;

  // ── Use Cases — Habits ───────────────────────────────────────────────────────
  static late GetAllHabits getAllHabits;
  static late SaveHabit saveHabit;
  static late DeleteHabit deleteHabit;
  static late ArchiveHabit archiveHabit;
  static late CompleteHabit completeHabit;
  static late ExcuseHabit excuseHabit;
  static late UndoHabitCompletion undoHabitCompletion;
  static late GetDailyHabitSummary getDailyHabitSummary;
  static late GetRecentDays getRecentDays;
  static late GetWeeklySpiritualScore getWeeklySpiritualScore;
  static late SeedDefaultHabits seedDefaultHabits;

  static Future<void> init(Isar isar) async {
    _isar = isar;

    final prefs = await SharedPreferences.getInstance();

    // Auth — EnvironmentConfig.authRepository() returns MockAuthRepositoryImpl
    // by default; returns FirebaseAuthRepositoryImpl when useFirebase = true.
    authRepository = EnvironmentConfig.authRepository(prefs);
    signInWithGoogle = SignInWithGoogle(authRepository);
    signInAsGuest = SignInAsGuest(authRepository);
    signOut = SignOut(authRepository);
    signOutEverywhere = SignOutEverywhere(authRepository);
    endClosedSession = EndClosedSession(authRepository);
    getCurrentAuthUser = GetCurrentUser(authRepository);
    watchAuthState = WatchAuthState(authRepository);

    // Backup — EnvironmentConfig.backupRepository() returns MockBackupRepositoryImpl
    // by default; returns FirebaseBackupRepositoryImpl when useFirebase = true.
    backupLog = PrefsBackupLog(prefs);
    backupRepository = EnvironmentConfig.backupRepository(prefs);
    final settingsService = SettingsService();
    quranMarks = QuranMarksStore(prefs);
    localData =
        IsarLocalDataStore(
            isar: _isar, settings: settingsService, quran: quranMarks);
    createBackup = CreateBackup(backupRepository, localData, backupLog);
    restoreBackup = RestoreBackup(backupRepository, localData, backupLog);
    listBackups = ListBackups(backupRepository);
    checkAccount = CheckAccount(backupRepository, localData, backupLog);
    linkAccount = LinkAccount(backupLog);
    deleteAccount = DeleteAccount(authRepository, backupRepository);

    // Prayer cache — must be created before PrayerTimeService so the service
    // can receive the cache reference for getPrayerTimesAsync.
    prayerCacheRepository = PrayerCacheRepositoryImpl(isar: _isar);
    prayerTimeService = PrayerTimeService(cache: prayerCacheRepository);
    prayerCacheService = PrayerCacheService(
      repository: prayerCacheRepository,
      prayerTimeService: prayerTimeService,
    );

    timelineGeneratorService = TimelineGeneratorService();
    streakCalculator = const StreakCalculator();
    hijriConverter = const HijriConverter();
    ramadanTimelineGenerator =
        RamadanTimelineGenerator(hijri: hijriConverter);

    // Repositories
    onboardingRepository = OnboardingRepositoryImpl(isar: _isar);
    timelineRepository = TimelineRepositoryImpl(isar: _isar);
    habitsRepository = HabitsRepositoryImpl(
      isar: _isar,
      streakCalculator: streakCalculator,
    );

    // Analytics repository
    analyticsRepository = AnalyticsRepositoryImpl(
      isar: _isar,
      streakCalculator: streakCalculator,
    );
    getAnalyticsSnapshot = GetAnalyticsSnapshot(analyticsRepository);
    getWeeklyScoreSeries = GetWeeklyScoreSeries(analyticsRepository);
    getMonthlyHeatmap = GetMonthlyHeatmap(analyticsRepository);

    // Onboarding use cases
    saveUserProfile = SaveUserProfile(onboardingRepository);
    getUserProfile = GetUserProfile(onboardingRepository);
    updateUserProfile = UpdateUserProfile(onboardingRepository);

    // Timeline use cases
    generateAndSaveTimeline = GenerateAndSaveTimeline(
      repository: timelineRepository,
      prayerTimeService: prayerTimeService,
      generatorService: timelineGeneratorService,
      ramadanGenerator: ramadanTimelineGenerator,
      ramadanProfile: () async {
        final saved = await _isar.ramadanProfileModels.where().findFirst();
        final now = DateTime.now();
        return saved?.toEntity() ??
            RamadanProfile(id: 0, createdAt: now, updatedAt: now);
      },
    );
    forgetDaysAhead = ForgetDaysAhead(timelineRepository);
    getTimeline = GetTimeline(timelineRepository);
    final prayerLink =
        PrayerLink(habits: habitsRepository, timeline: timelineRepository);
    completeBlock = CompleteBlock(timelineRepository, prayerLink: prayerLink);
    skipBlock = SkipBlock(timelineRepository);
    reopenBlock = ReopenBlock(timelineRepository, prayerLink: prayerLink);
    setMorningIntention = SetMorningIntention(timelineRepository);
    setEveningReflection = SetEveningReflection(timelineRepository);

    // Settings
    settingsRepository = SettingsRepositoryImpl(settingsService);
    loadSettings = LoadSettings(settingsRepository);
    saveSettings = SaveSettings(settingsRepository);
    resetSettings = ResetSettings(settingsRepository);

    // Warm the prayer cache in the background — does not block app startup.
    // If no profile exists yet (fresh install) this is a no-op; warmCache will
    // be called again after onboarding completes via invalidateAndRewarm().
    getUserProfile(const NoParams()).then((result) {
      result.fold(
        (_) => null,
        (profile) {
          if (profile != null) prayerCacheService.warmCache(profile).ignore();
        },
      );
    });

    // Habits use cases
    getAllHabits = GetAllHabits(habitsRepository);
    saveHabit = SaveHabit(habitsRepository);
    deleteHabit = DeleteHabit(habitsRepository);
    archiveHabit = ArchiveHabit(habitsRepository);
    completeHabit = CompleteHabit(habitsRepository, prayerLink: prayerLink);
    excuseHabit = ExcuseHabit(habitsRepository);
    undoHabitCompletion =
        UndoHabitCompletion(habitsRepository, prayerLink: prayerLink);
    getDailyHabitSummary = GetDailyHabitSummary(habitsRepository);
    getRecentDays = GetRecentDays(habitsRepository, streakCalculator);
    getWeeklySpiritualScore = GetWeeklySpiritualScore(habitsRepository);
    seedDefaultHabits = SeedDefaultHabits(habitsRepository);
  }

  // ── Prayer notifications ─────────────────────────────────────────────────────

  /// Re-plans the next few days of prayer notifications from the saved profile
  /// and settings. Call it on launch, on resume and after either one changes.
  static Future<void> refreshPrayerNotifications() async {
    try {
      final profile = (await getUserProfile(const NoParams()))
          .fold((_) => null, (p) => p);
      if (profile == null || !profile.isOnboardingComplete) return;
      final settings = (await loadSettings(const NoParams()))
          .fold((_) => AppSettings.defaults, (s) => s);
      final now = DateTime.now();
      final days = prayerTimeService
          .getPrayerTimesRange(
            profile: profile,
            startDate: now,
            days: Platform.isAndroid
                ? PrayerNotificationPlanner.daysOnAndroid
                : PrayerNotificationPlanner.daysOnApple,
          )
          .fold((_) => const <DailyPrayerTimes>[], (d) => d);

      await WidgetUpdateService.saveUpcoming(
        days,
        language: settings.language,
        use24Hour: settings.show24HourTime,
      );
      await PrayerNotificationService.schedule(
        PrayerNotificationPlanner.plan(
          days: days,
          profile: profile,
          settings: settings,
          now: now,
        ),
        reminders: PrayerNotificationPlanner.planReminders(
          days: days,
          profile: profile,
          settings: settings,
          now: now,
        ),
        bufferMinutes: profile.prayerBufferMinutes,
        language: settings.language,
        adhan: await adhanChoice(settings),
      );
    } catch (e, stack) {
      // Scheduling must never stop the app, e.g. on a desktop platform that
      // has no scheduled notifications.
      log('Could not schedule prayer notifications',
          name: 'AppDependencies', error: e, stackTrace: stack);
    }
  }

  static Future<OwnAdhanStore> ownAdhanStore() async =>
      OwnAdhanStore(await SharedPreferences.getInstance());

  /// The saved voice and the files that are still on the phone.
  static Future<AdhanChoice> adhanChoice(AppSettings settings) async {
    final own = await ownAdhanStore();
    return AdhanChoice(
      AdhanVoice.byId(settings.adhanVoice),
      ownDaily: await own.playable(OwnAdhanSlot.daily),
      ownFajr: await own.playable(OwnAdhanSlot.fajr),
    );
  }

  static PushService? _push;

  /// Turns messages from Firebase on or off, as the settings say.
  static Future<void> refreshPush() async {
    if (!EnvironmentConfig.firebaseAvailable) return;
    final profile =
        (await getUserProfile(const NoParams())).fold((_) => null, (p) => p);
    if (profile == null || !profile.isOnboardingComplete) return;
    final settings = (await loadSettings(const NoParams()))
        .fold((_) => AppSettings.defaults, (s) => s);
    _push ??= PushService(await SharedPreferences.getInstance());
    await _push!
        .apply(enabled: settings.appUpdates, language: settings.language);
  }

  /// Prayer alerts first: both may ask for permission, and Android refuses
  /// two requests at once.
  static Future<void> refreshNotifications() async {
    await refreshPrayerNotifications();
    await refreshPush();
  }

  // ── BLoC Factories ───────────────────────────────────────────────────────────
  static AuthBloc createAuthBloc() => AuthBloc(
        signInWithGoogle: signInWithGoogle,
        signInAsGuest: signInAsGuest,
        signOut: signOut,
        endClosedSession: endClosedSession,
        getCurrentUser: getCurrentAuthUser,
        watchAuthState: watchAuthState,
      );

  static BackupBloc createBackupBloc() => BackupBloc(
        createBackup: createBackup,
        restoreBackup: restoreBackup,
        listBackups: listBackups,
        getCurrentUser: getCurrentAuthUser,
        checkAccount: checkAccount,
        linkAccount: linkAccount,
        log: backupLog,
      );

  static OnboardingBloc createOnboardingBloc() => OnboardingBloc(
        saveUserProfile: saveUserProfile,
        getUserProfile: getUserProfile,
      );

  static TimelineBloc createTimelineBloc() => TimelineBloc(
        generateAndSaveTimeline: generateAndSaveTimeline,
        getTimeline: getTimeline,
        completeBlock: completeBlock,
        skipBlock: skipBlock,
        reopenBlock: reopenBlock,
        setMorningIntention: setMorningIntention,
        setEveningReflection: setEveningReflection,
        prayerTimeService: prayerTimeService,
      );

  static HabitsBloc createHabitsBloc() => HabitsBloc(
        getAllHabits: getAllHabits,
        saveHabit: saveHabit,
        deleteHabit: deleteHabit,
        archiveHabit: archiveHabit,
        completeHabit: completeHabit,
        excuseHabit: excuseHabit,
        undoHabitCompletion: undoHabitCompletion,
        getDailyHabitSummary: getDailyHabitSummary,
        getRecentDays: getRecentDays,
        getWeeklySpiritualScore: getWeeklySpiritualScore,
        seedDefaultHabits: seedDefaultHabits,
      );

  static RamadanBloc createRamadanBloc() => RamadanBloc(
        isar: _isar,
        prayerTimeService: prayerTimeService,
        generator: ramadanTimelineGenerator,
        hijriConverter: hijriConverter,
      );

  static AnalyticsBloc createAnalyticsBloc() => AnalyticsBloc(
        getSnapshot: getAnalyticsSnapshot,
        getWeeklyScoreSeries: getWeeklyScoreSeries,
        getMonthlyHeatmap: getMonthlyHeatmap,
      );

  static SettingsBloc createSettingsBloc() => SettingsBloc(
        loadSettings: loadSettings,
        saveSettings: saveSettings,
        resetSettings: resetSettings,
      );

  /// A last save while the account can still be reached. Without an answer the
  /// changes wait on this phone for the same account.
  static Future<void> saveBeforeSignOut() async {
    final user = (await getCurrentAuthUser(const NoParams()))
        .fold((_) => null, (u) => u);
    if (user == null || user.isAnonymous || !backupLog.isLinked(user.id)) {
      return;
    }
    await createBackup(CreateBackupParams(userId: user.id, onlyIfChanged: true))
        .timeout(const Duration(seconds: 6),
            onTimeout: () => const Right(false));
  }

  /// Removes the previous person's data, for a new one on the same phone. The
  /// language and the look stay.
  static Future<void> startFresh() async {
    final old = (await loadSettings(const NoParams()))
        .fold((_) => AppSettings.defaults, (s) => s);
    await _isar.writeTxn(() => _isar.clear());
    await backupLog.unlink();
    await quranMarks.clear();
    await _forgetOwnAdhan(await SharedPreferences.getInstance());
    await saveSettings(SaveSettingsParams(AppSettings.defaults
        .copyWith(language: old.language, themeMode: old.themeMode)));
    await _cancelPrayerNotifications();
  }

  static Future<void> _forgetOwnAdhan(SharedPreferences prefs) async {
    final own = OwnAdhanStore(prefs);
    for (final slot in OwnAdhanSlot.values) {
      final file = own.saved(slot);
      if (file != null) await OwnAdhanStore.forget(file);
    }
  }

  static Future<void> _cancelPrayerNotifications() async {
    try {
      await PrayerNotificationService.initialize();
      await PrayerNotificationService.cancelAllPrayerNotifications();
    } catch (_) {
      // No notifications on this platform, so nothing is left to cancel.
    }
  }

  // Clears Isar + SharedPreferences — used by DataPage full reset
  static Future<void> resetAllData() async {
    await _isar.writeTxn(() => _isar.clear());
    // The phone should not stay reachable after everything is erased.
    await _push
        ?.apply(enabled: false, language: AppSettings.defaults.language)
        .timeout(const Duration(seconds: 5), onTimeout: () {});
    final prefs = await SharedPreferences.getInstance();
    await _forgetOwnAdhan(prefs);
    await prefs.clear();
    await _cancelPrayerNotifications();
  }
}

