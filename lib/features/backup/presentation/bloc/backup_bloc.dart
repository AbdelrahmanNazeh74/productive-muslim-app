import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../domain/entities/backup_snapshot.dart';
import '../../domain/usecases/backup_usecases.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────

abstract class BackupEvent extends Equatable {
  const BackupEvent();
  @override
  List<Object?> get props => [];
}

// Manual backup triggered by user.
class BackupRequested extends BackupEvent {
  const BackupRequested();
}

/// Saves what has changed, without asking. Comes after a change and when the
/// app leaves the screen. The first time for an account it looks at what is
/// saved there, and ends in [BackupChoice] when the person has to pick.
class BackupAutoRequested extends BackupEvent {
  const BackupAutoRequested();
}

/// After signing in on a phone that has not been set up.
class AccountRestoreRequested extends BackupEvent {
  const AccountRestoreRequested();
}

/// The answer to [BackupChoice]: this phone's data stays and is saved.
class BackupKeepPhoneRequested extends BackupEvent {
  const BackupKeepPhoneRequested();
}

class RestoreRequested extends BackupEvent {
  final String backupId;
  const RestoreRequested(this.backupId);
  @override
  List<Object?> get props => [backupId];
}

class BackupListRequested extends BackupEvent {
  final String userId;
  const BackupListRequested(this.userId);
  @override
  List<Object?> get props => [userId];
}

// ─── STATES ───────────────────────────────────────────────────────────────────

abstract class BackupState extends Equatable {
  const BackupState();
  @override
  List<Object?> get props => [];
}

class BackupInitial extends BackupState {
  const BackupInitial();
}

class BackupInProgress extends BackupState {
  const BackupInProgress();
}

class BackupLoaded extends BackupState {
  final List<BackupMetadata> backups;
  final DateTime? lastBackupAt;

  const BackupLoaded({required this.backups, this.lastBackupAt});

  @override
  List<Object?> get props => [backups, lastBackupAt];
}

class RestoreSuccess extends BackupState {
  final BackupSnapshot snapshot;
  const RestoreSuccess(this.snapshot);
  @override
  List<Object?> get props => [snapshot];
}

/// The account has nothing to bring back.
class AccountEmpty extends BackupState {
  const AccountEmpty();
}

/// Both the account and this phone have data.
class BackupChoice extends BackupState {
  final BackupMetadata latest;
  const BackupChoice(this.latest);
  @override
  List<Object?> get props => [latest];
}

class BackupError extends BackupState {
  final String message;
  const BackupError(this.message);
  @override
  List<Object?> get props => [message];
}

/// The cloud refuses this sign-in, most likely because it was ended from
/// another device.
class BackupRefused extends BackupError {
  const BackupRefused(super.message);
}

/// This phone holds the data of another account. It is saved to this one only
/// if the person says so.
class BackupOtherAccount extends BackupState {
  const BackupOtherAccount();
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────

class BackupBloc extends Bloc<BackupEvent, BackupState> {
  final CreateBackup _createBackup;
  final RestoreBackup _restoreBackup;
  final ListBackups _listBackups;
  final GetCurrentUser _getCurrentUser;
  final CheckAccount _checkAccount;
  final LinkAccount _linkAccount;
  final BackupLog _log;
  bool _saving = false;
  bool _saveAgain = false;

  BackupBloc({
    required CreateBackup createBackup,
    required RestoreBackup restoreBackup,
    required ListBackups listBackups,
    required GetCurrentUser getCurrentUser,
    required CheckAccount checkAccount,
    required LinkAccount linkAccount,
    required BackupLog log,
  })  : _createBackup = createBackup,
        _restoreBackup = restoreBackup,
        _listBackups = listBackups,
        _getCurrentUser = getCurrentUser,
        _checkAccount = checkAccount,
        _linkAccount = linkAccount,
        _log = log,
        super(const BackupInitial()) {
    on<BackupRequested>(_onBackupRequested);
    on<BackupAutoRequested>(_onBackupAutoRequested);
    on<AccountRestoreRequested>(_onAccountRestoreRequested);
    on<BackupKeepPhoneRequested>(_onKeepPhoneRequested);
    on<RestoreRequested>(_onRestoreRequested);
    on<BackupListRequested>(_onListRequested);
  }

  static BackupError _error(Failure f) => f is AccessRefusedFailure
      ? BackupRefused(f.message)
      : BackupError(f.message);

  /// Guests have no account to save to.
  Future<String?> _accountId() async {
    final result = await _getCurrentUser(const NoParams());
    final user = result.fold((_) => null, (u) => u);
    return user == null || user.isAnonymous ? null : user.id;
  }

  Future<void> _onBackupRequested(
    BackupRequested event,
    Emitter<BackupState> emit,
  ) async {
    final userId = await _accountId();
    if (userId == null) {
      emit(const BackupError('Sign in to enable cloud backup'));
      return;
    }
    emit(const BackupInProgress());
    // Asking for it is also the answer to which data to keep.
    await _linkAccount(CreateBackupParams(userId: userId));
    final result = await _createBackup(CreateBackupParams(userId: userId));
    await result.fold(
      (f) async => emit(_error(f)),
      (_) => _showList(userId, emit),
    );
  }

  Future<void> _onKeepPhoneRequested(
    BackupKeepPhoneRequested event,
    Emitter<BackupState> emit,
  ) =>
      _onBackupRequested(const BackupRequested(), emit);

  Future<void> _showList(String userId, Emitter<BackupState> emit) async {
    final list = await _listBackups(ListBackupsParams(userId: userId));
    emit(BackupLoaded(
      backups: list.getOrElse(() => const []),
      lastBackupAt: _log.lastBackupAt,
    ));
  }

  Future<void> _onBackupAutoRequested(
    BackupAutoRequested event,
    Emitter<BackupState> emit,
  ) async {
    // One at a time. What changes meanwhile is saved right after.
    if (_saving) {
      _saveAgain = true;
      return;
    }
    _saving = true;
    try {
      do {
        _saveAgain = false;
        await _save(emit);
      } while (_saveAgain);
    } finally {
      _saving = false;
    }
  }

  Future<void> _save(Emitter<BackupState> emit) async {
    final userId = await _accountId();
    if (userId == null) return;
    final check = (await _checkAccount(ListBackupsParams(userId: userId)))
        .fold((f) {
      log('Could not look at the account: ${f.message}', name: 'BackupBloc');
      if (f is AccessRefusedFailure) emit(BackupRefused(f.message));
      return null;
    }, (c) => c);
    if (check == null || !check.hasLocalData) return;
    if (!check.linked) {
      if (check.latest != null) {
        emit(BackupChoice(check.latest!));
        return;
      }
      if (check.fromOtherAccount) {
        emit(const BackupOtherAccount());
        return;
      }
      await _linkAccount(CreateBackupParams(userId: userId));
    }
    final result = await _createBackup(
        CreateBackupParams(userId: userId, onlyIfChanged: true));
    await result.fold(
      // The next change or the next start tries again.
      (f) async {
        log('Auto-backup failed: ${f.message}', name: 'BackupBloc');
        if (f is AccessRefusedFailure) emit(BackupRefused(f.message));
      },
      (saved) async {
        if (saved) await _showList(userId, emit);
      },
    );
  }

  Future<void> _onAccountRestoreRequested(
    AccountRestoreRequested event,
    Emitter<BackupState> emit,
  ) async {
    emit(const BackupInProgress());
    final userId = await _accountId();
    if (userId == null) {
      emit(const AccountEmpty());
      return;
    }
    final check = await _checkAccount(ListBackupsParams(userId: userId));
    await check.fold(
      (f) async => emit(_error(f)),
      (c) async {
        final latest = c.latest;
        if (latest == null) {
          emit(const AccountEmpty());
          return;
        }
        final result =
            await _restoreBackup(RestoreBackupParams(backupId: latest.id));
        result.fold(
          (f) => emit(_error(f)),
          (snapshot) => emit(RestoreSuccess(snapshot)),
        );
      },
    );
  }

  Future<void> _onRestoreRequested(
    RestoreRequested event,
    Emitter<BackupState> emit,
  ) async {
    // Check auth.
    final authResult = await _getCurrentUser(const NoParams());
    final user = authResult.fold((_) => null, (u) => u);
    if (user == null || user.isAnonymous) {
      emit(const BackupError('Sign in to restore backups'));
      return;
    }

    emit(const BackupInProgress());
    final result = await _restoreBackup(
        RestoreBackupParams(backupId: event.backupId));
    result.fold(
      (f) => emit(_error(f)),
      (snapshot) => emit(RestoreSuccess(snapshot)),
    );
  }

  Future<void> _onListRequested(
    BackupListRequested event,
    Emitter<BackupState> emit,
  ) async {
    emit(const BackupInProgress());
    final result = await _listBackups(ListBackupsParams(userId: event.userId));
    result.fold(
      (f) => emit(_error(f)),
      (backups) => emit(BackupLoaded(
          backups: backups, lastBackupAt: _log.lastBackupAt)),
    );
  }
}
