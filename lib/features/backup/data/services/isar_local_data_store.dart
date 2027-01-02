import 'package:async/async.dart';
import 'package:isar_community/isar.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../habits/data/models/habit_model.dart';
import '../../../onboarding/data/models/user_profile_model.dart';
import '../../../prayer/data/models/cached_prayer_day_model.dart';
import '../../../ramadan/data/models/ramadan_profile_model.dart';
import '../../../timeline/data/models/daily_timeline_model.dart';
import '../../../timeline/data/models/time_block_model.dart';
import '../../../quran/data/quran_marks_store.dart';
import '../../../quran/domain/quran_marks.dart';
import '../../../settings/data/services/settings_service.dart';
import '../../domain/entities/backup_snapshot.dart';
import '../../domain/repositories/local_data_store.dart';
import 'backup_serialiser.dart';

class IsarLocalDataStore implements LocalDataStore {
  /// A year of days keeps a backup well under the size limit.
  static const _keptDays = 366;

  final Isar _isar;
  final SettingsService _settings;
  final QuranMarksStore _quran;

  IsarLocalDataStore(
      {required Isar isar,
      required SettingsService settings,
      required QuranMarksStore quran})
      : _isar = isar,
        _settings = settings,
        _quran = quran;

  @override
  Future<bool> get hasProfile async {
    final profile = await _isar.userProfileModels.where().findFirst();
    return profile?.isOnboardingComplete ?? false;
  }

  @override
  Stream<void> get changes => StreamGroup.merge([
        _isar.userProfileModels.watchLazy(),
        _isar.habitModels.watchLazy(),
        _isar.streakRecordModels.watchLazy(),
        _isar.dailyTimelineModels.watchLazy(),
        _isar.timeBlockModels.watchLazy(),
        _isar.ramadanProfileModels.watchLazy(),
        _quran.changes,
      ]);

  @override
  Future<BackupSnapshot> capture(String userId) async {
    final profile = await _isar.userProfileModels.where().findFirst();
    // No isActive filter: archived habits and their history are kept too.
    final habits = await _isar.habitModels.where().findAll();
    final records = await _isar.streakRecordModels.where().findAll();
    final settings = await _settings.load();
    final days = await _isar.dailyTimelineModels
        .where()
        .dateGreaterThan(
            DateTime.now().subtract(const Duration(days: _keptDays)))
        .findAll();
    for (final day in days) {
      await day.blocks.load();
    }
    final ramadan = await _isar.ramadanProfileModels.where().findFirst();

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
      timelines: [
        for (final d in days) BackupSerialiser.timelineToJson(d.toEntity()),
      ],
      ramadan: ramadan == null
          ? null
          : BackupSerialiser.ramadanToJson(ramadan.toEntity()),
      quran: _quran.load().toJson(),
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
    final days = [
      for (final d in snapshot.timelines) BackupSerialiser.timelineFromJson(d),
    ];
    final ramadan = snapshot.ramadan == null
        ? null
        : RamadanProfileModel.fromEntity(
            BackupSerialiser.ramadanFromJson(snapshot.ramadan!));

    final quran = snapshot.quran;
    final marks = quran == null ? null : QuranMarks.fromJson(quran);

    await _isar.writeTxn(() async {
      await _isar.userProfileModels.clear();
      await _isar.habitModels.clear();
      await _isar.streakRecordModels.clear();
      // The restored profile may be for another city or calculation method.
      await _isar.cachedPrayerDayModels.clear();
      // Days were planned around the old profile. Missing ones are planned
      // again when they are opened.
      await _isar.dailyTimelineModels.clear();
      await _isar.timeBlockModels.clear();
      await _isar.ramadanProfileModels.clear();

      await _isar.userProfileModels.put(profile);
      await _isar.habitModels.putAll(habits);
      await _isar.streakRecordModels.putAll(records);
      if (ramadan != null) await _isar.ramadanProfileModels.put(ramadan);
      for (final day in days) {
        final model = DailyTimelineModel.fromEntity(day);
        await _isar.dailyTimelineModels.put(model);
        final blocks = day.blocks.map(TimeBlockModel.fromEntity).toList();
        await _isar.timeBlockModels.putAll(blocks);
        model.blocks.addAll(blocks);
        await model.blocks.save();
      }
    });
    await _settings.save(settings);
    if (marks != null) await _quran.save(marks);
  }
}
