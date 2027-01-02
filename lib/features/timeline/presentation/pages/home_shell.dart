import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../analytics/presentation/bloc/analytics_bloc.dart';
import '../../../analytics/presentation/pages/analytics_dashboard_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../backup/presentation/bloc/backup_bloc.dart';
import '../../../habits/presentation/bloc/habits_bloc.dart';
import '../../../habits/presentation/pages/habits_page.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../../quran/presentation/pages/quran_page.dart';
import '../../../ramadan/presentation/bloc/ramadan_bloc.dart';
import '../../../ramadan/presentation/pages/ramadan_dashboard_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../bloc/timeline_bloc.dart';
import 'timeline_dashboard_page.dart';

enum _Tab { today, quran, habits, insights, ramadan, you }

class HomeShell extends StatefulWidget {
  final UserProfile? profile;
  const HomeShell({super.key, this.profile});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  _Tab _current = _Tab.today;
  late UserProfile? _profile = widget.profile;

  @override
  void initState() {
    super.initState();
    final profile = _profile;
    if (profile != null && profile.isRamadanMode) {
      context.read<RamadanBloc>().add(RamadanInitialised(profile));
    }
  }

  @override
  void didUpdateWidget(HomeShell old) {
    super.didUpdateWidget(old);
    if (old.profile != widget.profile) _profile = widget.profile;
  }

  /// Ramadan mode is part of the profile, so it is still on after a restart.
  Future<void> _saveRamadanMode(
      BuildContext context, RamadanState state) async {
    final profile = _profile;
    if (profile == null || profile.isRamadanMode == state.isRamadanMode) {
      return;
    }
    final changed = profile.copyWith(isRamadanMode: state.isRamadanMode);
    setState(() => _profile = changed);
    final timeline = context.read<TimelineBloc>();
    await AppDependencies.updateUserProfile(changed);
    await _rebuildDays(timeline, changed);
  }

  /// Suhoor and iftar take the place of the usual meals, or give it back.
  Future<void> _rebuildDays(TimelineBloc timeline, UserProfile profile) async {
    await AppDependencies.forgetDaysAhead();
    timeline.add(
        TimelineGenerateRequested(profile: profile, date: DateTime.now()));
  }

  /// Work hours, city or sleep may have been edited in You.
  Future<void> _reloadProfile() async {
    final saved = (await AppDependencies.getUserProfile(const NoParams()))
        .fold((_) => null, (p) => p);
    if (mounted && saved != null) setState(() => _profile = saved);
  }

  /// Counts restores. Each one builds the tabs again from the new data.
  int _restores = 0;
  bool _asking = false;

  Future<void> _onBackup(BuildContext context, BackupState state) async {
    if (state is RestoreSuccess) {
      await _reloadProfile();
      if (!context.mounted) return;
      final profile = _profile;
      if (profile != null) {
        context.read<RamadanBloc>().add(RamadanInitialised(profile));
      }
      setState(() {
        _restores++;
        _visited.removeWhere((tab) => tab != _Tab.you);
        _visited.add(_current);
      });
    }
    if (state is BackupChoice && !_asking) {
      _asking = true;
      final bloc = context.read<BackupBloc>();
      final l = context.l10n;
      final useAccount = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialog) => AlertDialog(
          title: Text(l.bkChoiceTitle),
          content: Text(
              l.bkChoiceBody(dialog.dateAndTime(state.latest.createdAt))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(l.bkChoicePhone),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(l.bkChoiceAccount),
            ),
          ],
        ),
      );
      _asking = false;
      // Going back without an answer asks again next time.
      if (useAccount == null) return;
      bloc.add(useAccount
          ? RestoreRequested(state.latest.id)
          : const BackupKeepPhoneRequested());
    }
    if (state is BackupOtherAccount && !_asking && context.mounted) {
      _asking = true;
      final backup = context.read<BackupBloc>();
      final auth = context.read<AuthBloc>();
      final l = context.l10n;
      final save = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialog) => AlertDialog(
          title: Text(l.otherAccountTitle),
          content: Text(l.otherAccountBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(l.signOut),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(l.otherAccountSave),
            ),
          ],
        ),
      );
      _asking = false;
      if (save == null) return;
      if (save) {
        backup.add(const BackupKeepPhoneRequested());
      } else {
        auth.add(const AuthSignOutRequested());
      }
    }
  }

  /// Tabs are built on their first visit and then kept.
  final _visited = {_Tab.today};

  void _select(_Tab tab) {
    if (_current == _Tab.you && tab != _Tab.you) _reloadProfile();
    // A prayer or habit marked on one tab shows on the others.
    if (tab != _current && _visited.contains(tab)) {
      switch (tab) {
        case _Tab.today:
          context.read<TimelineBloc>().add(const TimelineRefreshRequested());
        case _Tab.habits:
          context
              .read<HabitsBloc>()
              .add(HabitsLoadRequested(date: DateTime.now()));
        case _Tab.insights:
          context
              .read<AnalyticsBloc>()
              .add(const AnalyticsRefreshRequested());
        case _Tab.quran || _Tab.ramadan || _Tab.you:
          break;
      }
    }
    setState(() {
      _current = tab;
      _visited.add(tab);
    });
  }

  Widget _page(_Tab tab) => switch (tab) {
        _Tab.today => TimelineDashboardPage(profile: _profile),
        _Tab.quran => const QuranPage(),
        _Tab.habits => const HabitsPage(),
        _Tab.insights => const AnalyticsDashboardPage(),
        _Tab.ramadan => RamadanDashboardPage(profile: _profile!),
        _Tab.you => const SettingsPage(),
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final isRamadan = _profile?.isRamadanMode ?? false;
    final tabs = [
      for (final tab in _Tab.values)
        if (tab != _Tab.ramadan || isRamadan) tab,
    ];
    String label(_Tab tab) => switch (tab) {
          _Tab.today => l.navToday,
          _Tab.quran => l.navQuran,
          _Tab.habits => l.tabHabits,
          _Tab.insights => l.navInsights,
          _Tab.ramadan => l.tabRamadan,
          _Tab.you => l.navYou,
        };

    final pages = IndexedStack(
      index: tabs.indexOf(_current),
      children: [
        for (final tab in tabs)
          // Animations in hidden tabs stop.
          TickerMode(
            enabled: tab == _current,
            // You keeps its place: restoring starts from a page inside it.
            child: KeyedSubtree(
              key: ValueKey((tab, tab == _Tab.you ? 0 : _restores)),
              child: _visited.contains(tab) ? _page(tab) : const SizedBox(),
            ),
          ),
      ],
    );

    final body = MultiBlocListener(
      listeners: [
        BlocListener<RamadanBloc, RamadanState>(
          listenWhen: (before, after) =>
              before.isRamadanMode != after.isRamadanMode,
          listener: _saveRamadanMode,
        ),
        // New Ramadan settings: other hours for suhoor, work or tarawih.
        BlocListener<RamadanBloc, RamadanState>(
          listenWhen: (before, after) =>
              after.isRamadanMode &&
              before.ramadanProfile != null &&
              before.ramadanProfile != after.ramadanProfile,
          listener: (context, _) =>
              _rebuildDays(context.read<TimelineBloc>(), _profile!),
        ),
        BlocListener<BackupBloc, BackupState>(listener: _onBackup),
      ],
      child: pages,
    );

    if (context.isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: tabs.indexOf(_current),
              onDestinationSelected: (i) => _select(tabs[i]),
              labelType: NavigationRailLabelType.all,
              backgroundColor: c.ground,
              indicatorColor: c.soft,
              selectedLabelTextStyle: context.text.labelSmall
                  .weight(FontWeight.w600)
                  .copyWith(color: c.ink),
              unselectedLabelTextStyle: context.text.labelSmall,
              destinations: [
                for (final tab in tabs)
                  NavigationRailDestination(
                    icon: _TabIcon(tab: tab, color: c.muted),
                    selectedIcon: _TabIcon(tab: tab, color: c.ink, bold: true),
                    label: Text(label(tab)),
                  ),
              ],
            ),
            const VerticalDivider(),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: c.ground,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              children: [
                for (final tab in tabs)
                  Expanded(
                    child: Semantics(
                      selected: tab == _current,
                      button: true,
                      label: label(tab),
                      excludeSemantics: true,
                      onTap: () => _select(tab),
                      child: InkResponse(
                        onTap: () => _select(tab),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _TabIcon(
                                tab: tab,
                                color: tab == _current ? c.ink : c.muted,
                                bold: tab == _current,
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label(tab),
                                  maxLines: 1,
                                  style: context.text.labelSmall
                                      .weight(tab == _current
                                          ? FontWeight.w600
                                          : FontWeight.w400)
                                      .copyWith(
                                        color: tab == _current
                                            ? c.ink
                                            : c.muted,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's own tab icons: a rising sun, an open book, a prayer arch, bars, a crescent and
/// a person.
class _TabIcon extends StatelessWidget {
  final _Tab tab;
  final Color color;
  final bool bold;
  const _TabIcon({required this.tab, required this.color, this.bold = false});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size.square(24),
        painter: _TabIconPainter(tab, color, bold ? 2.1 : 1.6),
      );
}

class _TabIconPainter extends CustomPainter {
  final _Tab tab;
  final Color color;
  final double stroke;
  const _TabIconPainter(this.tab, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double a, double b, double c, double d) =>
        canvas.drawLine(Offset(a, b), Offset(c, d), paint);

    switch (tab) {
      case _Tab.today:
        line(3, 18, 21, 18);
        canvas.drawArc(Rect.fromCircle(center: const Offset(12, 18), radius: 6),
            3.14159, 3.14159, false, paint);
        line(12, 5, 12, 8);
        line(4.5, 9.5, 6.5, 11.1);
        line(19.5, 9.5, 17.5, 11.1);
      case _Tab.quran:
        canvas.drawPath(
          Path()
            ..moveTo(12, 7)
            ..cubicTo(9.5, 5, 6, 4.6, 3, 5)
            ..lineTo(3, 18)
            ..cubicTo(6, 17.6, 9.5, 18, 12, 20)
            ..cubicTo(14.5, 18, 18, 17.6, 21, 18)
            ..lineTo(21, 5)
            ..cubicTo(18, 4.6, 14.5, 5, 12, 7)
            ..lineTo(12, 20),
          paint,
        );
      case _Tab.habits:
        canvas.drawPath(
          Path()
            ..moveTo(5, 21)
            ..lineTo(5, 11)
            ..cubicTo(5, 6.5, 9, 6, 12, 2.5)
            ..cubicTo(15, 6, 19, 6.5, 19, 11)
            ..lineTo(19, 21)
            ..close()
            ..moveTo(9, 14.5)
            ..lineTo(11.2, 16.7)
            ..lineTo(15, 12.2),
          paint,
        );
      case _Tab.insights:
        line(5, 20, 5, 14);
        line(12, 20, 12, 5);
        line(19, 20, 19, 11);
      case _Tab.ramadan:
        canvas.drawPath(
          Path()
            ..moveTo(19.5, 14.5)
            ..arcToPoint(const Offset(9.5, 4.5),
                radius: const Radius.circular(8), largeArc: true)
            ..arcToPoint(const Offset(19.5, 14.5),
                radius: const Radius.circular(8), clockwise: false)
            ..close(),
          paint,
        );
      case _Tab.you:
        canvas.drawCircle(const Offset(12, 8), 3.6, paint);
        canvas.drawPath(
          Path()
            ..moveTo(5, 20)
            ..cubicTo(5.6, 16, 8.4, 14, 12, 14)
            ..cubicTo(15.6, 14, 18.4, 16, 19, 20),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_TabIconPainter old) =>
      old.tab != tab || old.color != color || old.stroke != stroke;
}
