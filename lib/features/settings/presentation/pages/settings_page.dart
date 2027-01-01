import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../backup/presentation/bloc/backup_bloc.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../../ramadan/presentation/pages/ramadan_settings_page.dart';
import 'appearance_page.dart';
import 'data_page.dart';
import 'notifications_page.dart';
import 'prayer_debug_page.dart';
import 'prayer_settings_page.dart';
import 'profile_edit_page.dart';

/// You: who the day is built for, and how the app behaves.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final result = await AppDependencies.getUserProfile(const NoParams());
    result.fold((_) {}, (p) {
      if (mounted) setState(() => _profile = p);
    });
  }

  Future<void> _push(Widget page) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => page));
    await _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final profile = _profile;
    return TintedPage(
      tint: context.colors.soft,
      eyebrow: context.cityName(profile?.city ?? ''),
      trailing: const _SyncStatus(),
      headline: profile == null || profile.name.isEmpty
          ? l.navYou
          : profile.name,
      children: [
        LinkRow(
          title: l.profileTitle,
          note: l.setProfileSub,
          onTap: () => _push(ProfileEditPage(profile: profile)),
        ),
        LinkRow(
          title: l.setPrayerTitle,
          note: l.setPrayerSub,
          onTap: () => _push(PrayerSettingsPage(profile: profile)),
        ),
        if (profile != null)
          LinkRow(
            title: l.ramSettings,
            note: l.setRamadanSub,
            onTap: () => _push(RamadanSettingsPage(profile: profile)),
          ),
        LinkRow(
          title: l.notificationsTitle,
          note: l.setNotifSub,
          onTap: () => _push(const NotificationsPage()),
        ),
        LinkRow(
          title: l.appearanceTitle,
          note: l.setAppearanceSub,
          onTap: () => _push(const AppearancePage()),
        ),
        LinkRow(
          title: l.setDataTitle,
          note: l.setDataSub,
          onTap: () => _push(const DataPage()),
        ),
        if (kDebugMode)
          LinkRow(
            title: l.setDebug,
            onTap: () => _push(const PrayerDebugPage()),
          ),
        const SizedBox(height: 24),
        Text(context.digits(l.setVersion(AppConstants.appVersion)),
            style: context.text.labelSmall),
      ],
    );
  }
}

/// One quiet line that says where the data is.
class _SyncStatus extends StatelessWidget {
  const _SyncStatus();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget line(String text) =>
        Text(text,
            textAlign: TextAlign.end,
            style: context.text.labelSmall.copyWith(fontSize: 13));

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        if (auth is! AuthAuthenticated || auth.user.isAnonymous) {
          return line(l.syncGuest);
        }
        return BlocBuilder<BackupBloc, BackupState>(
          builder: (context, backup) => line(switch (backup) {
            BackupInProgress() => l.syncBusy,
            BackupLoaded(lastBackupAt: final at?) =>
              context.digits(l.syncDone(_ago(context, at))),
            _ => l.syncNone,
          }),
        );
      },
    );
  }

  String _ago(BuildContext context, DateTime at) {
    final l = context.l10n;
    final passed = DateTime.now().difference(at);
    if (passed.inMinutes < 1) return l.agoNow;
    if (passed.inHours < 1) return l.agoMinutes('${passed.inMinutes}');
    if (passed.inHours < 24) return l.agoHours('${passed.inHours}');
    return context.shortDate(at);
  }
}
