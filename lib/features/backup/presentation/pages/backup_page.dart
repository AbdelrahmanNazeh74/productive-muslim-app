import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/backup_snapshot.dart';
import '../bloc/backup_bloc.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  // Kept so a failed or running backup doesn't empty the list on screen.
  BackupLoaded? _loaded;

  @override
  void initState() {
    super.initState();
    _loadList();
  }

  void _loadList() {
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && !auth.user.isAnonymous) {
      context.read<BackupBloc>().add(BackupListRequested(auth.user.id));
    }
  }

  Future<void> _restore(BackupMetadata backup) async {
    final l = context.l10n;
    final bloc = context.read<BackupBloc>();
    final confirmed = await confirmAction(
      context,
      title: l.bkRestoreConfirm,
      body: l.bkRestoreBody(context.dateAndTime(backup.createdAt)),
      action: l.bkRestore,
    );
    if (confirmed) bloc.add(RestoreRequested(backup.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated || auth.user.isAnonymous) {
      return BlocListener<AuthBloc, AuthState>(
        // Signing in from here goes straight on to the backups.
        listener: (_, state) {
          if (state is AuthAuthenticated) _loadList();
          if (state is AuthError) showNote(context, l.bkFailed);
        },
        child: RowsPage(
            title: l.cloudBackup, children: const [_GuestMessage()]),
      );
    }
    return BlocConsumer<BackupBloc, BackupState>(
      listener: (context, state) {
        if (state is RestoreSuccess) {
          showNote(context, l.bkRestored);
          _loadList();
        }
        // The bloc's message is for logs; people get words they can act on.
        if (state is BackupError) showNote(context, l.bkFailed);
      },
      builder: (context, state) {
        if (state is BackupLoaded) _loaded = state;
        final busy = state is BackupInProgress;
        final backups = _loaded?.backups ?? const <BackupMetadata>[];
        final last = _loaded?.lastBackupAt;
        return RowsPage(
          title: l.cloudBackup,
          footer: BusyButton(
            label: l.backUpNow,
            busy: busy,
            onPressed: () =>
                context.read<BackupBloc>().add(const BackupRequested()),
          ),
          children: [
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                busy ? l.syncBusy : (last == null ? l.bkNever : l.bkLast),
                style: context.text.bodyLarge,
              ),
            ),
            if (!busy && last != null)
              Text(context.dateAndTime(last),
                  style: context.text.headlineMedium),
            const SizedBox(height: 16),
            Text(l.bkAuto, style: context.text.bodyMedium),
            if (backups.isNotEmpty)
              RowGroup(
                title: l.bkRecent,
                note: l.bkTapToRestore,
                children: [
                  for (final b in backups)
                    LinkRow(
                      title: context.dateAndTime(b.createdAt),
                      note: context.digits(l.bkHabits(b.habitCount)),
                      onTap: () => busy ? null : _restore(b),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _GuestMessage extends StatelessWidget {
  const _GuestMessage();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.bkGuestTitle, style: context.text.headlineMedium),
          const SizedBox(height: 8),
          Text(l.bkGuestBody, style: context.text.bodyLarge),
          const SizedBox(height: 24),
          BusyButton(
            label: l.signInWithGoogle,
            busy: context.watch<AuthBloc>().state is AuthLoading,
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthSignInRequested()),
          ),
        ],
      ),
    );
  }
}
