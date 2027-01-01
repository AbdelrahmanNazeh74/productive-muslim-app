import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/backup_snapshot.dart';
import '../repositories/backup_repository.dart';
import '../repositories/local_data_store.dart';

// ─── PARAMS ───────────────────────────────────────────────────────────────────

class CreateBackupParams {
  final String userId;

  /// Does nothing when the last backup already holds the same data.
  final bool onlyIfChanged;
  const CreateBackupParams({required this.userId, this.onlyIfChanged = false});
}

class RestoreBackupParams {
  final String backupId;
  const RestoreBackupParams({required this.backupId});
}

class ListBackupsParams {
  final String userId;
  const ListBackupsParams({required this.userId});
}

class DeleteBackupParams {
  final String backupId;
  const DeleteBackupParams({required this.backupId});
}

// ─── USE CASES ────────────────────────────────────────────────────────────────

/// Gives true when a backup was made, false when none was needed.
class CreateBackup extends UseCase<bool, CreateBackupParams> {
  final BackupRepository _repository;
  final LocalDataStore _localData;
  final BackupLog _log;
  CreateBackup(this._repository, this._localData, this._log);

  @override
  Future<Either<Failure, bool>> call(CreateBackupParams params) async {
    final BackupSnapshot snapshot;
    try {
      snapshot = await _localData.capture(params.userId);
    } catch (e) {
      return Left(BackupFailure('Could not read local data: $e'));
    }
    if (snapshot.isEmpty) {
      return const Left(BackupFailure('There is no data to back up yet.'));
    }
    if (params.onlyIfChanged && snapshot.signature == _log.lastSignature) {
      return const Right(false);
    }
    final result = await _repository.createBackup(snapshot);
    if (result.isRight()) await _log.record(snapshot);
    return result.map((_) => true);
  }
}

class RestoreBackup extends UseCase<BackupSnapshot, RestoreBackupParams> {
  final BackupRepository _repository;
  final LocalDataStore _localData;
  final BackupLog _log;
  RestoreBackup(this._repository, this._localData, this._log);

  @override
  Future<Either<Failure, BackupSnapshot>> call(
      RestoreBackupParams params) async {
    final result = await _repository.restoreBackup(params.backupId);
    return result.fold(
      (failure) async => Left(failure),
      (snapshot) async {
        // Never replace real data with an empty backup.
        if (snapshot.isEmpty) {
          return const Left(BackupFailure('This backup has no data in it.'));
        }
        try {
          await _localData.apply(snapshot);
          await _log.link(snapshot.userId);
          return Right(snapshot);
        } catch (e) {
          return Left(BackupFailure('Could not restore this backup: $e'));
        }
      },
    );
  }
}

class ListBackups extends UseCase<List<BackupMetadata>, ListBackupsParams> {
  final BackupRepository _repository;
  ListBackups(this._repository);

  @override
  Future<Either<Failure, List<BackupMetadata>>> call(
          ListBackupsParams params) =>
      _repository.listBackups(params.userId);
}

/// What an account holds compared with this device.
class AccountCheck {
  /// This device already saves to the account.
  final bool linked;

  /// The newest backup, when [linked] is false.
  final BackupMetadata? latest;

  /// This device has been set up.
  final bool hasLocalData;

  /// This device last saved to a different account.
  final bool fromOtherAccount;

  const AccountCheck({
    required this.linked,
    this.latest,
    required this.hasLocalData,
    this.fromOtherAccount = false,
  });
}

/// Looks at an account before anything is saved to it, so that a fresh phone
/// never hides the data that is already there.
class CheckAccount extends UseCase<AccountCheck, ListBackupsParams> {
  final BackupRepository _repository;
  final LocalDataStore _localData;
  final BackupLog _log;
  CheckAccount(this._repository, this._localData, this._log);

  @override
  Future<Either<Failure, AccountCheck>> call(ListBackupsParams params) async {
    final hasData = await _localData.hasProfile;
    if (hasData && _log.isLinked(params.userId)) {
      return const Right(AccountCheck(linked: true, hasLocalData: true));
    }
    final found = await _repository.listBackups(params.userId);
    return found.map((backups) => AccountCheck(
          linked: false,
          latest: backups.isEmpty ? null : backups.first,
          hasLocalData: hasData,
          fromOtherAccount: _log.isLinkedToAnother(params.userId),
        ));
  }
}

/// From now on this device saves to the account by itself.
class LinkAccount extends UseCase<Unit, CreateBackupParams> {
  final BackupLog _log;
  LinkAccount(this._log);

  @override
  Future<Either<Failure, Unit>> call(CreateBackupParams params) async {
    await _log.link(params.userId);
    return const Right(unit);
  }
}

// ─── LOG ──────────────────────────────────────────────────────────────────────

/// Remembers what this device has saved, and to which account.
abstract class BackupLog {
  bool isLinked(String userId);

  /// The data here was last saved to a different account.
  bool isLinkedToAnother(String userId);

  /// The data here belongs to an account, signed in or not.
  bool get hasOwner;
  Future<void> link(String userId);

  /// The data here belongs to nobody's account any more.
  Future<void> unlink();

  DateTime? get lastBackupAt;

  /// The data of the last backup, see [BackupSnapshot.signature].
  String? get lastSignature;
  Future<void> record(BackupSnapshot snapshot);
}
