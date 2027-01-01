import '../entities/backup_snapshot.dart';

/// Reads and writes the user data that lives on this device.
///
/// Abstract so the backup use cases stay free of Isar and can be tested with
/// a fake.
abstract class LocalDataStore {
  /// Collects the profile, habits, streak records and settings into one
  /// snapshot owned by [userId].
  Future<BackupSnapshot> capture(String userId);

  /// Whether this device has been set up.
  Future<bool> get hasProfile;

  /// Fires after the person's data changes. Settings are not included.
  Stream<void> get changes;

  /// Replaces the local data with [snapshot]. Either everything in the
  /// database is replaced or nothing is.
  Future<void> apply(BackupSnapshot snapshot);
}
