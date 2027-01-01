import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../backup/presentation/pages/backup_page.dart';
import '../bloc/settings_bloc.dart';

class DataPage extends StatelessWidget {
  const DataPage({super.key});

  Future<void> _resetSettings(BuildContext context) async {
    final l = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l.resetSettingsConfirm,
      body: l.resetSettingsSub,
      action: l.buttonReset,
    );
    if (!confirmed || !context.mounted) return;
    context.read<SettingsBloc>().add(const SettingsResetRequested());
    showNote(context, l.resetSettingsDone);
  }

  Future<void> _resetApp(BuildContext context) async {
    final l = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l.resetAppConfirm,
      body: l.resetAppBody,
      action: l.resetApp,
      destructive: true,
    );
    if (!confirmed) return;
    await AppDependencies.resetAllData();
    if (context.mounted) context.go(AppRouter.onboarding);
  }

  void _signOut(BuildContext context) {
    // Carries on as a guest: the data stays, only the account goes.
    context.read<AuthBloc>()
      ..add(const AuthSignOutRequested())
      ..add(const AuthGuestRequested());
    showNote(context, context.l10n.signOutDone);
  }

  Future<void> _signOutEverywhere(BuildContext context) async {
    final l = context.l10n;
    final bloc = context.read<AuthBloc>();
    final confirmed = await confirmAction(
      context,
      title: l.signOutAll,
      body: l.signOutAllBody,
      action: l.signOutAll,
    );
    if (!confirmed) return;
    final done =
        (await AppDependencies.signOutEverywhere(const NoParams())).isRight();
    // It also fails when another device has already ended this session.
    bloc.add(done
        ? const AuthGuestRequested()
        : const AuthSessionCheckRequested());
    if (context.mounted) showNote(context, done ? l.signOutAllDone : l.bkFailed);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l = context.l10n;
    final bloc = context.read<AuthBloc>();
    final confirmed = await confirmAction(
      context,
      title: l.deleteAccount,
      body: l.deleteAccountBody,
      action: l.deleteAccount,
      destructive: true,
    );
    if (!confirmed) return;
    final result = await AppDependencies.deleteAccount(const NoParams());
    if (result.isRight()) bloc.add(const AuthGuestRequested());
    if (context.mounted) {
      showNote(context, result.isRight() ? l.deleteAccountDone : l.bkFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final body = context.text.bodyLarge.copyWith(fontSize: 15);
    final auth = context.watch<AuthBloc>().state;
    final signedIn = auth is AuthAuthenticated && !auth.user.isAnonymous;
    return RowsPage(
      title: l.setDataTitle,
      children: [
        LinkRow(
          title: l.cloudBackup,
          note: l.backupRowSub,
          onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const BackupPage())),
        ),
        RowGroup(
          title: l.privacy,
          children: [
            Text(l.privacyBody1, style: body),
            const SizedBox(height: 12),
            Text(l.privacyBody2, style: body),
          ],
        ),
        const SizedBox(height: 24),
        if (signedIn) ...[
          LinkRow(
            title: l.signOut,
            note: l.signOutSub,
            onTap: () => _signOut(context),
          ),
          LinkRow(
            title: l.signOutAll,
            note: l.signOutAllSub,
            onTap: () => _signOutEverywhere(context),
          ),
          LinkRow(
            title: l.deleteAccount,
            note: l.deleteAccountSub,
            destructive: true,
            onTap: () => _deleteAccount(context),
          ),
        ],
        LinkRow(
          title: l.resetSettings,
          note: l.resetSettingsSub,
          onTap: () => _resetSettings(context),
        ),
        LinkRow(
          title: l.resetApp,
          note: l.resetAppSub,
          destructive: true,
          onTap: () => _resetApp(context),
        ),
      ],
    );
  }
}
