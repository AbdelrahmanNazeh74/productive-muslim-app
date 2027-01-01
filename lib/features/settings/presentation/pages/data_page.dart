import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final body = context.text.bodyLarge.copyWith(fontSize: 15);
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
