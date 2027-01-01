import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/backup_snapshot.dart';
import '../../domain/repositories/backup_repository.dart';
import '../models/backup_codec.dart';

/// Firestore implementation of [BackupRepository].
///
/// Collection structure: users/{userId}/backups/{backupId}
class FirebaseBackupRepositoryImpl implements BackupRepository {
  /// How many backups an account keeps.
  static const keep = 5;

  final FirebaseFirestore _db;

  FirebaseBackupRepositoryImpl({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance {
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
  }

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _db.collection('users').doc(userId).collection('backups');

  @override
  Future<Either<Failure, Unit>> createBackup(BackupSnapshot snapshot) async {
    try {
      final backups = _col(snapshot.userId);
      await backups.add({
        'userId': snapshot.userId,
        'createdAt': snapshot.createdAt.toIso8601String(),
        'appVersion': snapshot.appVersion,
        'habitCount': snapshot.habits.length,
        'data': Blob(BackupCodec.pack(snapshot)),
      });
      await _dropOld(backups);
      return const Right(unit);
    } on FormatException catch (e) {
      return Left(BackupFailure(e.message));
    } on FirebaseException catch (e) {
      return Left(BackupFailure('Firestore write failed: ${e.message}'));
    }
  }

  @override
  Future<Either<Failure, BackupSnapshot>> restoreBackup(
      String backupId) async {
    try {
      final parts = backupId.split(':');
      if (parts.length != 2) {
        return Left(BackupFailure('Invalid backupId format: $backupId'));
      }
      final doc = await _col(parts[0]).doc(parts[1]).get();
      if (!doc.exists) return const Left(BackupFailure('Backup not found.'));
      final d = doc.data()!;
      // Backups made before the packed format keep their parts as fields.
      final packed = d['data'];
      final content = packed is Blob ? BackupCodec.unpack(packed.bytes) : d;
      return Right(BackupSnapshot(
        userId: d['userId'] as String,
        createdAt: DateTime.parse(d['createdAt'] as String),
        appVersion: d['appVersion'] as String,
        userProfile: Map<String, dynamic>.from(content['userProfile'] as Map),
        habits: List<Map<String, dynamic>>.from(content['habits'] as List),
        streakRecords:
            List<Map<String, dynamic>>.from(content['streakRecords'] as List),
        settings: Map<String, dynamic>.from(content['settings'] as Map),
      ));
    } on FirebaseException catch (e) {
      return Left(BackupFailure('Firestore read failed: ${e.message}'));
    }
  }

  @override
  Future<Either<Failure, List<BackupMetadata>>> listBackups(
      String userId) async {
    try {
      final query = await _col(userId)
          .orderBy('createdAt', descending: true)
          .limit(keep)
          .get();
      final metas = query.docs.map((doc) {
        final d = doc.data();
        return BackupMetadata(
          id: '$userId:${doc.id}',
          createdAt: DateTime.parse(d['createdAt'] as String),
          appVersion: d['appVersion'] as String,
          habitCount: (d['habitCount'] as num).toInt(),
          userId: userId,
        );
      }).toList();
      return Right(metas);
    } on FirebaseException catch (e) {
      return Left(BackupFailure('Firestore list failed: ${e.message}'));
    }
  }

  /// A failure here only leaves an extra old backup, so it is not reported.
  Future<void> _dropOld(
      CollectionReference<Map<String, dynamic>> backups) async {
    try {
      final all = await backups.orderBy('createdAt', descending: true).get();
      for (final old in all.docs.skip(keep)) {
        await old.reference.delete();
      }
    } on FirebaseException {
      return;
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAllBackups(String userId) async {
    try {
      final all =
          await _col(userId).get(const GetOptions(source: Source.server));
      for (final doc in all.docs) {
        await doc.reference.delete();
      }
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(BackupFailure('Firestore delete failed: ${e.message}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteBackup(String backupId) async {
    try {
      final parts = backupId.split(':');
      if (parts.length != 2) {
        return Left(BackupFailure('Invalid backupId format: $backupId'));
      }
      await _col(parts[0]).doc(parts[1]).delete();
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(BackupFailure('Firestore delete failed: ${e.message}'));
    }
  }
}
