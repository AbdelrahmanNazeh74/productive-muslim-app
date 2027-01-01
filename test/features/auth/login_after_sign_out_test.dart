import 'package:dartz/dartz.dart' show Right;
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/core/di/app_dependencies.dart';
import 'package:productive_muslim/core/navigation/app_router.dart';
import 'package:productive_muslim/core/usecases/usecase.dart';
import 'package:productive_muslim/features/auth/domain/entities/auth_user.dart';
import 'package:productive_muslim/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:productive_muslim/features/auth/presentation/pages/auth_page.dart';
import 'package:productive_muslim/features/backup/data/services/prefs_backup_log.dart';
import 'package:productive_muslim/features/onboarding/domain/entities/user_profile.dart';
import 'package:productive_muslim/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:productive_muslim/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_app.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Settings extends MockBloc<SettingsEvent, SettingsState>
    implements SettingsBloc {}

class _Profile extends Mock implements GetUserProfile {}

class _DoneProfile extends Fake implements UserProfile {
  @override
  bool get isOnboardingComplete => true;
}

AuthUser _user(String id, {bool guest = false}) => AuthUser(
    id: id, email: guest ? '' : '$id@example.com', isAnonymous: guest);

void main() {
  setUpAll(() => registerFallbackValue(const NoParams()));

  late _Auth auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final log = PrefsBackupLog(await SharedPreferences.getInstance());
    await log.link('amal');
    AppDependencies.backupLog = log;
    final profile = _Profile();
    when(() => profile(any())).thenAnswer((_) async => Right(_DoneProfile()));
    AppDependencies.getUserProfile = profile;
  });

  /// The login screen of a phone that [user] enters, with amal's data on it.
  Future<String> enter(WidgetTester tester, AuthUser user) async {
    auth = _Auth();
    whenListen(auth, Stream.value(AuthAuthenticated(user)),
        initialState: const AuthUnauthenticated());
    final settings = _Settings();
    whenListen(settings, const Stream<SettingsState>.empty(),
        initialState: const SettingsInitial());
    final router = GoRouter(initialLocation: AppRouter.auth, routes: [
      GoRoute(path: AppRouter.auth, builder: (_, __) => const AuthPage()),
      for (final path in [
        AppRouter.home,
        AppRouter.restore,
        AppRouter.onboarding
      ])
        GoRoute(path: path, builder: (_, __) => const SizedBox()),
    ]);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<SettingsBloc>.value(value: settings),
      ],
      child: localizedRouterApp(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    return router.routerDelegate.currentConfiguration.uri.path;
  }

  testWidgets('the same account goes straight back to its data',
      (tester) async {
    expect(await enter(tester, _user('amal')), AppRouter.home);
  });

  for (final (who, user) in [
    ('a guest', _user('guest', guest: true)),
    ('another account', _user('omar')),
  ]) {
    testWidgets('$who does not see it, and can go back', (tester) async {
      expect(await enter(tester, user), AppRouter.auth);
      expect(find.text("This phone holds another account's data"),
          findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verify(() => auth.add(const AuthSignOutRequested())).called(1);
    });
  }

  testWidgets('the splash leads to the login screen of a signed-out phone',
      (tester) async {
    auth = _Auth();
    whenListen(auth, const Stream<AuthState>.empty(),
        initialState: const AuthUnauthenticated());
    final router = AppRouter.buildRouter(
      existingProfile: _DoneProfile(),
      // It was still signed in when the app started.
      authUser: _user('amal'),
      isSignedOut: () => auth.state is AuthUnauthenticated,
    );
    await tester.pumpWidget(BlocProvider<AuthBloc>.value(
        value: auth, child: localizedRouterApp(routerConfig: router)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.byType(AuthPage), findsOneWidget);
  });
}
