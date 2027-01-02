import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/app_dependencies.dart';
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
    if (!context.mounted) return;
    final bloc = context.read<AuthBloc>();
    await AppDependencies.resetAllData();
    bloc.add(const AuthSignOutRequested());
  }

  /// The app opens the login screen by itself once someone is signed out, see
  /// main.dart.
  Future<void> _signOut(BuildContext context) async {
    final l = context.l10n;
    final bloc = context.read<AuthBloc>();
    final confirmed = await confirmAction(
      context,
      title: l.signOutConfirmTitle,
      body: l.signOutConfirmMessage,
      action: l.signOut,
    );
    if (!confirmed || !context.mounted) return;
    unawaited(showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ));
    try {
      await AppDependencies.saveBeforeSignOut();
    } finally {
      bloc.add(const AuthSignOutRequested());
    }
  }

  Future<void> _signOutEverywhere(BuildContext context) async {
    final l = context.l10n;
    final bloc = context.read<AuthBloc>();
    final notes = ScaffoldMessenger.of(context);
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
        ? const AuthSignOutRequested()
        : const AuthSessionCheckRequested());
    _tell(notes, done ? l.signOutAllDone : l.bkFailed);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l = context.l10n;
    final bloc = context.read<AuthBloc>();
    final notes = ScaffoldMessenger.of(context);
    final confirmed = await confirmAction(
      context,
      title: l.deleteAccount,
      body: l.deleteAccountBody,
      action: l.deleteAccount,
      destructive: true,
    );
    if (!confirmed) return;
    final result = await AppDependencies.deleteAccount(const NoParams());
    if (result.isRight()) {
      // What is on the phone belongs to nobody's account now.
      await AppDependencies.backupLog.unlink();
      bloc.add(const AuthSignOutRequested());
    }
    _tell(notes, result.isRight() ? l.deleteAccountDone : l.bkFailed);
  }

  Future<void> _openPolicy(BuildContext context) async {
    final notes = ScaffoldMessenger.of(context);
    final failed = context.l10n.linkFailed;
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(AppConstants.privacyPage),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      // Said below.
    }
    if (!opened) _tell(notes, failed);
  }

  /// This page may be gone by the time there is something to say.
  void _tell(ScaffoldMessengerState notes, String text) => notes
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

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
        LinkRow(
          title: l.privacyFull,
          note: l.privacyFullSub,
          onTap: () => _openPolicy(context),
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
