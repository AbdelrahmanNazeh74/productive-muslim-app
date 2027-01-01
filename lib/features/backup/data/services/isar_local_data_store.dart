import 'package:isar/isar.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../habits/data/models/habit_model.dart';
import '../../../onboarding/data/models/user_profile_model.dart';
import '../../../prayer/data/models/cached_prayer_day_model.dart';
import '../../../settings/data/services/settings_service.dart';
import '../../domain/entities/backup_snapshot.dart';
import '../../domain/repositories/local_data_store.dart';
import 'backup_serialiser.dart';

class IsarLocalDataStore implements LocalDataStore {
  final Isar _isar;
  final SettingsService _settings;

  IsarLocalDataStore({required Isar isar, required SettingsService settings})
      : _isar = isar,
        _settings = settings;

  @override
  Future<BackupSnapshot> capture(String userId) async {
    final profile = await _isar.userProfileModels.where().findFirst();
    // No isActive filter: archived habits and their history are kept too.
    final habits = await _isar.habitModels.where().findAll();
    final records = await _isar.streakRecordModels.where().findAll();
    final settings = await _settings.load();

    return BackupSnapshot(
      userId: userId,
      createdAt: DateTime.now(),
      appVersion: AppConstants.appVersion,
      userProfile: profile == null
          ? const {}
          : BackupSerialiser.userProfileToJson(profile.toEntity()),
      habits: [
        for (final h in habits) BackupSerialiser.habitToJson(h.toEntity()),
      ],
      streakRecords: [
        for (final r in records)
          BackupSerialiser.streakRecordToJson(r.toEntity()),
      ],
      settings: BackupSerialiser.settingsToJson(settings),
    );
  }

  @override
  Future<void> apply(BackupSnapshot snapshot) async {
    // Parse everything first, so a malformed backup throws before any local
    // data is touched.
    final profile = UserProfileModel.fromEntity(
        BackupSerialiser.userProfileFromJson(snapshot.userProfile));
    final habits = [
      for (final h in snapshot.habits)
        HabitModel.fromEntity(BackupSerialiser.habitFromJson(h)),
    ];
    final records = [
      for (final r in snapshot.streakRecords)
        StreakRecordModel.fromEntity(BackupSerialiser.streakRecordFromJson(r)),
    ];
    final settings = BackupSerialiser.settingsFromJson(snapshot.settings);

    await _isar.writeTxn(() async {
      await _isar.userProfileModels.clear();
      await _isar.habitModels.clear();
      await _isar.streakRecordModels.clear();
      // The restored profile may be for another city or calculation method.
      await _isar.cachedPrayerDayModels.clear();

      await _isar.userProfileModels.put(profile);
      await _isar.habitModels.putAll(habits);
      await _isar.streakRecordModels.putAll(records);
    });
    await _settings.save(settings);
  }
}
