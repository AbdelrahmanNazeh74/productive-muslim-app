/// Integration test: HomeShell navigation — Timeline tab → Habits tab.
///
/// Pumps HomeShell directly (no router/splash) with all required mock BLoCs.
/// Uses 390×844 phone surface to stay under the 768px tablet breakpoint and
/// keep BottomNavigationBar visible (instead of NavigationRail).
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:productive_muslim/core/di/app_dependencies.dart';
import 'package:productive_muslim/core/usecases/usecase.dart';
import 'package:productive_muslim/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:productive_muslim/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:productive_muslim/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:productive_muslim/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:productive_muslim/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:productive_muslim/features/ramadan/presentation/bloc/ramadan_bloc.dart';
import 'package:productive_muslim/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:productive_muslim/features/timeline/presentation/bloc/timeline_bloc.dart';
import 'package:productive_muslim/features/analytics/presentation/pages/analytics_dashboard_page.dart';
import 'package:productive_muslim/features/habits/presentation/pages/habits_page.dart';
import 'package:productive_muslim/features/settings/presentation/pages/settings_page.dart';
import 'package:productive_muslim/features/timeline/presentation/pages/home_shell.dart';
import 'package:productive_muslim/features/timeline/presentation/pages/timeline_dashboard_page.dart';

import '../helpers/localized_app.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}
class MockTimelineBloc extends MockBloc<TimelineEvent, TimelineState> implements TimelineBloc {}
class MockHabitsBloc extends MockBloc<HabitsEvent, HabitsState> implements HabitsBloc {}
class MockAnalyticsBloc extends MockBloc<AnalyticsEvent, AnalyticsState> implements AnalyticsBloc {}
class MockRamadanBloc extends MockBloc<RamadanEvent, RamadanState> implements RamadanBloc {}
class MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}
class MockBackupBloc extends MockBloc<BackupEvent, BackupState> implements BackupBloc {}
class MockGetUserProfile extends Mock implements GetUserProfile {}

final _today = DateTime(2026, 1, 1);
const _settle = Duration(milliseconds: 50);

void main() {
  late MockAuthBloc authBloc;
  late MockTimelineBloc timelineBloc;
  late MockHabitsBloc habitsBloc;
  late MockAnalyticsBloc analyticsBloc;
  late MockRamadanBloc ramadanBloc;
  late MockSettingsBloc settingsBloc;
  late MockBackupBloc backupBloc;

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    final mockGetProfile = MockGetUserProfile();
    when(() => mockGetProfile(any())).thenAnswer((_) async => const Right(null));
    AppDependencies.getUserProfile = mockGetProfile;

    authBloc = MockAuthBloc();
    when(() => authBloc.state).thenReturn(const AuthInitial());
    whenListen(authBloc, Stream<AuthState>.fromIterable([const AuthInitial()]),
        initialState: const AuthInitial());

    timelineBloc = MockTimelineBloc();
    final timelineState = TimelineState(selectedDate: _today);
    when(() => timelineBloc.state).thenReturn(timelineState);
    whenListen(timelineBloc, Stream<TimelineState>.fromIterable([timelineState]),
        initialState: timelineState);

    habitsBloc = MockHabitsBloc();
    final habitsState = HabitsState(selectedDate: _today);
    when(() => habitsBloc.state).thenReturn(habitsState);
    whenListen(habitsBloc, Stream<HabitsState>.fromIterable([habitsState]),
        initialState: habitsState);

    analyticsBloc = MockAnalyticsBloc();
    final analyticsState = AnalyticsState();
    when(() => analyticsBloc.state).thenReturn(analyticsState);
    whenListen(analyticsBloc, Stream<AnalyticsState>.fromIterable([analyticsState]),
        initialState: analyticsState);

    ramadanBloc = MockRamadanBloc();
    final ramadanState = RamadanState(selectedDate: _today);
    when(() => ramadanBloc.state).thenReturn(ramadanState);
    whenListen(ramadanBloc, Stream<RamadanState>.fromIterable([ramadanState]),
        initialState: ramadanState);

    settingsBloc = MockSettingsBloc();
    when(() => settingsBloc.state).thenReturn(const SettingsInitial());
    whenListen(settingsBloc, Stream<SettingsState>.fromIterable([const SettingsInitial()]),
        initialState: const SettingsInitial());

    backupBloc = MockBackupBloc();
    when(() => backupBloc.state).thenReturn(const BackupInitial());
    whenListen(backupBloc, Stream<BackupState>.fromIterable([const BackupInitial()]),
        initialState: const BackupInitial());
  });

  /// Wraps the app in a MediaQuery that fixes the logical width to 390px so
  /// Responsive.isTablet always returns false, regardless of the test surface.
  Widget shellWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<TimelineBloc>.value(value: timelineBloc),
        BlocProvider<HabitsBloc>.value(value: habitsBloc),
        BlocProvider<AnalyticsBloc>.value(value: analyticsBloc),
        BlocProvider<RamadanBloc>.value(value: ramadanBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
        BlocProvider<BackupBloc>.value(value: backupBloc),
      ],
      child: localizedApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(size: const Size(390, 844)),
          child: child!,
        ),
        home: const HomeShell(),
      ),
    );
  }

  Future<void> buildShell(WidgetTester tester) async {
    await tester.pumpWidget(shellWidget());
  }

  const tabs = ['Today', 'Habits', 'Insights', 'You'];

  // The labels sit in the navigation bar, after the page in the tree, so .last
  // is the tab even when a page uses the same word.
  Future<void> open(WidgetTester tester, String tab) async {
    await tester.tap(find.text(tab).last);
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// The label of the tab in bold, which marks where you are.
  String selected(WidgetTester tester) => tabs.singleWhere((tab) =>
      tester.widget<Text>(find.text(tab).last).style?.fontWeight ==
      FontWeight.w600);

  group('HomeShell', () {
    testWidgets('has the four tabs and opens on Today', (tester) async {
      await buildShell(tester);
      await tester.pump(_settle);
      for (final tab in tabs) {
        expect(find.text(tab), findsAtLeastNWidgets(1));
      }
      expect(find.text('Ramadan'), findsNothing);
      expect(find.byType(TimelineDashboardPage), findsOneWidget);
      expect(selected(tester), 'Today');
    });

    testWidgets('builds a tab on its first visit only', (tester) async {
      await buildShell(tester);
      await tester.pump(_settle);
      expect(find.byType(HabitsPage, skipOffstage: false), findsNothing);
      await open(tester, 'Habits');
      expect(find.byType(HabitsPage), findsOneWidget);
      expect(selected(tester), 'Habits');
    });

    testWidgets('going back to Today reloads it quietly', (tester) async {
      await buildShell(tester);
      await tester.pump(_settle);
      await open(tester, 'Habits');
      await open(tester, 'Today');
      expect(find.byType(TimelineDashboardPage), findsOneWidget);
      verify(() => timelineBloc.add(const TimelineRefreshRequested()))
          .called(1);
    });

    testWidgets('Insights and You open their pages', (tester) async {
      await buildShell(tester);
      await tester.pump(_settle);
      await open(tester, 'Insights');
      expect(find.byType(AnalyticsDashboardPage), findsOneWidget);
      await open(tester, 'You');
      expect(find.byType(SettingsPage), findsOneWidget);
    });
  });
}
