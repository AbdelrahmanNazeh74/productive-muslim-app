import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/backup_snapshot.dart';
import '../repositories/backup_repository.dart';
import '../repositories/local_data_store.dart';

// ─── PARAMS ───────────────────────────────────────────────────────────────────

class CreateBackupParams {
  final String userId;
  const CreateBackupParams({required this.userId});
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

class CreateBackup extends UseCase<Unit, CreateBackupParams> {
  final BackupRepository _repository;
  final LocalDataStore _localData;
  CreateBackup(this._repository, this._localData);

  @override
  Future<Either<Failure, Unit>> call(CreateBackupParams params) async {
    final BackupSnapshot snapshot;
    try {
      snapshot = await _localData.capture(params.userId);
    } catch (e) {
      return Left(BackupFailure('Could not read local data: $e'));
    }
    if (snapshot.isEmpty) {
      return const Left(BackupFailure('There is no data to back up yet.'));
    }
    return _repository.createBackup(snapshot);
  }
}

class RestoreBackup extends UseCase<BackupSnapshot, RestoreBackupParams> {
  final BackupRepository _repository;
  final LocalDataStore _localData;
  RestoreBackup(this._repository, this._localData);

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

// ─── THROTTLE ─────────────────────────────────────────────────────────────────
// Abstract so it can be mocked in tests. Impl lives in data layer.

abstract class BackupThrottle {
  bool get shouldBackup;
  Future<void> recordBackup();
  DateTime? get lastBackupAt;
}
