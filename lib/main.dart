import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/app_dependencies.dart';
import 'core/di/environment_config.dart';
import 'l10n/app_localizations.dart';
import 'core/navigation/app_router.dart';
import 'core/services/isar_service.dart';
import 'core/services/update_gate.dart';
import 'core/usecases/usecase.dart';
import 'features/auth/domain/entities/auth_user.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/backup/presentation/bloc/backup_bloc.dart';
import 'features/habits/domain/usecases/habit_usecases.dart';
import 'features/onboarding/domain/entities/user_profile.dart';
import 'features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'features/settings/domain/entities/app_settings.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'shared/l10n/labels.dart';
import 'shared/theme/app_theme.dart';
import 'shared/widgets/update_required.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EnvironmentConfig.initializeIfAvailable();

  if (EnvironmentConfig.firebaseAvailable) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  final isar = await IsarService.instance;
  await AppDependencies.init(isar);

  // Check onboarding + seed habits
  final profileResult = await AppDependencies.getUserProfile(const NoParams());
  final existingProfile = profileResult.fold((_) => null, (p) => p);

  if (existingProfile != null && existingProfile.isOnboardingComplete) {
    await AppDependencies.seedDefaultHabits(
      SeedDefaultHabitsParams.of(existingProfile),
    );
  }

  final authResult = await AppDependencies.getCurrentAuthUser(const NoParams());
  final authUser = authResult.fold((_) => null, (u) => u);

  // Pre-load settings so the first frame uses the correct theme/locale
  // instead of the ThemeMode.system flash.
  final settingsResult = await AppDependencies.loadSettings(const NoParams());
  final initialSettings =
      settingsResult.fold((_) => AppSettings.defaults, (s) => s);

  unawaited(AppDependencies.refreshNotifications());

  runApp(ProductiveMuslimApp(
    existingProfile: existingProfile,
    authUser: authUser,
    initialSettings: initialSettings,
  ));
}

ThemeMode _parseThemeMode(String mode) {
  switch (mode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

class ProductiveMuslimApp extends StatefulWidget {
  final UserProfile? existingProfile;
  final AuthUser? authUser;
  final AppSettings initialSettings;

  const ProductiveMuslimApp({
    super.key,
    this.existingProfile,
    this.authUser,
    this.initialSettings = AppSettings.defaults,
  });

  @override
  State<ProductiveMuslimApp> createState() => _ProductiveMuslimAppState();
}

class _ProductiveMuslimAppState extends State<ProductiveMuslimApp>
    with WidgetsBindingObserver {
  late final AuthBloc _authBloc;
  late final BackupBloc _backupBloc;
  /// For a note that has to outlive the splash screen.
  final _notes = GlobalKey<ScaffoldMessengerState>();
  Timer? _notificationTimer;
  Timer? _backupTimer;
  late final StreamSubscription<void> _dataChanges;
  final _updates =
      EnvironmentConfig.firebaseAvailable ? UpdateGate() : null;
  late final _router = AppRouter.buildRouter(
    existingProfile: widget.existingProfile,
    authUser: widget.authUser,
    isSignedOut: () => _authBloc.state is AuthUnauthenticated,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authBloc = AppDependencies.createAuthBloc()
      ..add(const AuthCheckRequested());
    unawaited(_updates?.check());
    _backupBloc = AppDependencies.createBackupBloc();
    _dataChanges =
        AppDependencies.localData.changes.listen((_) => _backUpSoon());
  }

  void _toLogin() {
    final at = _router.routerDelegate.currentConfiguration.uri.path;
    // The splash finds its own way there.
    if (at != AppRouter.splash) _router.go(AppRouter.auth);
  }

  void _tellSessionEnded() {
    final notes = _notes.currentState;
    if (notes == null) return;
    notes.showSnackBar(SnackBar(
      content: Text(notes.context.l10n.sessionEnded),
      duration: const Duration(seconds: 10),
    ));
  }

  /// Waits for a burst of changes to settle. Guests are skipped later on.
  void _backUpSoon() {
    _backupTimer?.cancel();
    _backupTimer = Timer(const Duration(seconds: 5),
        () => _backupBloc.add(const BackupAutoRequested()));
  }

  /// Waits for a burst of changes to settle, and for the settings to be saved.
  void _refreshNotificationsSoon() {
    _notificationTimer?.cancel();
    _notificationTimer = Timer(const Duration(seconds: 1), () {
      unawaited(AppDependencies.refreshNotifications());
    });
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    _backupTimer?.cancel();
    _dataChanges.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _authBloc.close();
    _backupBloc.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Keeps the rolling window full for people who open the app daily.
      unawaited(AppDependencies.refreshNotifications());
      unawaited(_updates?.check());
    }
    if (state == AppLifecycleState.paused) {
      // Android may close the app before the timer does this.
      _backupTimer?.cancel();
      _backupBloc.add(const BackupAutoRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final closed = _updates?.closed;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _backupBloc),
        BlocProvider(create: (_) => AppDependencies.createOnboardingBloc()),
        BlocProvider(create: (_) => AppDependencies.createTimelineBloc()),
        BlocProvider(create: (_) => AppDependencies.createHabitsBloc()),
        BlocProvider(create: (_) => AppDependencies.createRamadanBloc()),
        BlocProvider(create: (_) => AppDependencies.createAnalyticsBloc()),
        BlocProvider(
          create: (_) => AppDependencies.createSettingsBloc()
            ..add(const SettingsLoadRequested()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SettingsBloc, SettingsState>(
            listenWhen: (prev, curr) =>
                prev is SettingsLoaded &&
                curr is SettingsLoaded &&
                prev.settings != curr.settings,
            listener: (_, __) {
              _refreshNotificationsSoon();
              _backUpSoon();
            },
          ),
          // At the start, and after signing in from inside the app with the
          // phone already set up.
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (_, curr) =>
                curr is AuthAuthenticated && !curr.user.isAnonymous,
            listener: (_, __) {
              _authBloc.add(const AuthSessionCheckRequested());
              _backUpSoon();
            },
          ),
          // However it came about: the button, all devices, a deleted account.
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (_, curr) => curr is AuthUnauthenticated,
            listener: (_, __) => _toLogin(),
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (_, curr) => curr is AuthSessionEnded,
            listener: (_, __) => _tellSessionEnded(),
          ),
          BlocListener<BackupBloc, BackupState>(
            listenWhen: (_, curr) => curr is BackupRefused,
            listener: (_, __) =>
                _authBloc.add(const AuthSessionCheckRequested()),
          ),
          BlocListener<BackupBloc, BackupState>(
            listenWhen: (_, curr) => curr is RestoreSuccess,
            listener: (context, _) {
              context.read<SettingsBloc>().add(const SettingsLoadRequested());
              _refreshNotificationsSoon();
            },
          ),
          BlocListener<OnboardingBloc, OnboardingState>(
            listenWhen: (prev, curr) =>
                prev.status != curr.status &&
                curr.status == OnboardingStatus.success,
            listener: (_, __) => _refreshNotificationsSoon(),
          ),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (prev, curr) {
            if (prev is SettingsLoaded && curr is SettingsLoaded) {
              return prev.settings.themeMode != curr.settings.themeMode ||
                  prev.settings.language != curr.settings.language ||
                  prev.settings.show24HourTime !=
                      curr.settings.show24HourTime ||
                  prev.settings.showHijriDate != curr.settings.showHijriDate ||
                  prev.settings.hijriAdjustment !=
                      curr.settings.hijriAdjustment;
            }
            return curr is SettingsLoaded;
          },
          builder: (context, settingsState) {
            final shown = settingsState is SettingsLoaded
                ? settingsState.settings
                : widget.initialSettings;
            return MaterialApp.router(
              scaffoldMessengerKey: _notes,
              builder: (context, child) => DisplayPrefs(
                use24Hour: shown.show24HourTime,
                showHijri: shown.showHijriDate,
                hijriAdjustment: shown.hijriAdjustment,
                // The system pickers follow the same choice.
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      alwaysUse24HourFormat: shown.show24HourTime),
                  child: closed == null
                      ? child!
                      : UpdateRequired(closed: closed, child: child!),
                ),
              ),
              title: 'Between Prayers',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _parseThemeMode(shown.themeMode),
              locale: Locale(shown.language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: const [
                Locale('en'),
                Locale('ar'),
              ],
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
