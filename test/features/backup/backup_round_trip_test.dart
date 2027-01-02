/// Backs up a real Isar database, wipes it, restores it and compares.
library;

import 'dart:ffi';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:productive_muslim/core/errors/failures.dart';
import 'package:productive_muslim/features/backup/data/services/isar_local_data_store.dart';
import 'package:productive_muslim/features/backup/data/models/backup_codec.dart';
import 'package:productive_muslim/features/backup/data/services/prefs_backup_log.dart';
import 'package:productive_muslim/features/backup/domain/entities/backup_snapshot.dart';
import 'package:productive_muslim/features/backup/domain/repositories/backup_repository.dart';
import 'package:productive_muslim/features/backup/domain/usecases/backup_usecases.dart';
import 'package:productive_muslim/features/habits/data/models/habit_model.dart';
import 'package:productive_muslim/features/habits/domain/entities/habit.dart';
import 'package:productive_muslim/features/onboarding/data/models/user_profile_model.dart';
import 'package:productive_muslim/features/onboarding/domain/entities/user_profile.dart';
import 'package:productive_muslim/features/prayer/data/models/cached_prayer_day_model.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';
import 'package:productive_muslim/features/quran/data/quran_marks_store.dart';
import 'package:productive_muslim/features/quran/domain/quran_marks.dart';
import 'package:productive_muslim/features/ramadan/data/models/ramadan_profile_model.dart';
import 'package:productive_muslim/features/ramadan/domain/entities/ramadan_entities.dart';
import 'package:productive_muslim/features/timeline/data/models/daily_timeline_model.dart';
import 'package:productive_muslim/features/timeline/data/models/time_block_model.dart';
import 'package:productive_muslim/features/timeline/data/repositories/timeline_repository_impl.dart';
import 'package:productive_muslim/features/timeline/domain/entities/time_block.dart';
import 'package:productive_muslim/features/settings/data/services/settings_service.dart';
import 'package:productive_muslim/features/settings/domain/entities/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/isar_test_library.dart';

/// Stands in for Firestore.
class _InMemoryBackups implements BackupRepository {
  @override
  Future<Either<Failure, Unit>> deleteAllBackups(String userId) async =>
      const Right(unit);

  final saved = <String, BackupSnapshot>{};

  @override
  Future<Either<Failure, Unit>> createBackup(BackupSnapshot s) async {
    saved[s.id] = s;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, BackupSnapshot>> restoreBackup(String id) async =>
      saved.containsKey(id)
          ? Right(saved[id]!)
          : const Left(BackupFailure('Backup not found.'));

  @override
  Future<Either<Failure, List<BackupMetadata>>> listBackups(String _) async =>
      Right(saved.values.map((s) => s.metadata).toList());

  @override
  Future<Either<Failure, Unit>> deleteBackup(String id) async {
    saved.remove(id);
    return const Right(unit);
  }
}

final _created = DateTime(2026, 7, 1);

UserProfile _profile({String name = 'Aisha'}) => UserProfile(
      name: name,
      gender: 'female',
      occupationId: 'dev',
      occupationLabel: 'Developer',
      occupationType: 'remote',
      workStartHour: 9,
      workStartMinute: 30,
      workEndHour: 17,
      workEndMinute: 0,
      workDays: const [0, 1, 2, 3, 6],
      latitude: 30.0444,
      longitude: 31.2357,
      city: 'Cairo',
      timezone: 'Africa/Cairo',
      calculationMethod: 'egyptian',
      madhab: 'shafi',
      prayerBufferMinutes: 10,
      fitnessActivityIds: const ['walking'],
      gymDays: const [1, 3],
      gymDurationMinutes: 45,
      preferredGymTime: 'after_asr',
      targetSleepHours: 7,
      wakeUpOffsetFromFajrMinutes: -20,
      dailyQuranPagesGoal: 4,
      isRamadanMode: false,
      cycleAwareStreaks: true,
      createdAt: _created,
      isOnboardingComplete: true,
    );

Habit _habit(String id, {bool isActive = true}) => Habit(
      id: id,
      name: 'Habit $id',
      emoji: '📖',
      category: HabitCategory.values.first,
      targetFrequencyPerWeek: 7,
      scheduledDays: const [0, 1, 2, 3, 4, 5, 6],
      timeAnchor: 'anytime',
      currentStreak: 3,
      longestStreak: 9,
      isActive: isActive,
      streakPauseOnCycle: false,
      isSystemHabit: false,
      notificationsEnabled: true,
      createdAt: _created,
    );

void main() {
  late Directory dir;
  late Isar isar;
  late SettingsService settings;
  late QuranMarksStore quran;
  late _InMemoryBackups remote;
  late CreateBackup createBackup;
  late RestoreBackup restoreBackup;
  late CheckAccount check;
  late PrefsBackupLog log;

  setUpAll(() => Isar.initializeIsarCore(
      libraries: {Abi.current(): isarTestLibraryPath()}));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('pm_backup_test');
    isar = await Isar.open(
      [
        UserProfileModelSchema,
        HabitModelSchema,
        StreakRecordModelSchema,
        CachedPrayerDayModelSchema,
        DailyTimelineModelSchema,
        TimeBlockModelSchema,
        RamadanProfileModelSchema,
      ],
      directory: dir.path,
      name: 'backup_test',
    );
    settings = SettingsService();
    quran = QuranMarksStore(await SharedPreferences.getInstance());
    remote = _InMemoryBackups();
    log = PrefsBackupLog(await SharedPreferences.getInstance());
    final local =
        IsarLocalDataStore(isar: isar, settings: settings, quran: quran);
    createBackup = CreateBackup(remote, local, log);
    restoreBackup = RestoreBackup(remote, local, log);
    check = CheckAccount(remote, local, log);
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  Future<void> seed() async {
    await isar.writeTxn(() async {
      await isar.userProfileModels.put(UserProfileModel.fromEntity(_profile()));
      await isar.habitModels.putAll([
        HabitModel.fromEntity(_habit('quran')),
        HabitModel.fromEntity(_habit('old', isActive: false)),
      ]);
      await isar.streakRecordModels.putAll([
        for (var day = 1; day <= 3; day++)
          StreakRecordModel.fromEntity(StreakRecord(
            id: 'r$day',
            habitId: 'quran',
            date: DateTime(2026, 7, day),
            completed: true,
            excused: false,
            pauseReason: StreakPauseReason.none,
            completedAt: DateTime(2026, 7, day, 6),
          )),
      ]);
    });
    await settings.save(const AppSettings(themeMode: 'dark', language: 'ar'));
  }

  test('a backup holds the real data, archived habits included', () async {
    await seed();

    final result = await createBackup(const CreateBackupParams(userId: 'u1'));

    expect(result.isRight(), isTrue);
    final snapshot = remote.saved.values.single;
    expect(snapshot.userId, 'u1');
    expect(snapshot.userProfile['name'], 'Aisha');
    expect(snapshot.habits.map((h) => h['id']), ['quran', 'old']);
    expect(snapshot.streakRecords, hasLength(3));
  });

  test('restore brings everything back and replaces newer data', () async {
    await seed();
    await createBackup(const CreateBackupParams(userId: 'u1'));

    // A new phone: different profile, its own habit, default settings.
    await isar.writeTxn(() async {
      await isar.clear();
      await isar.userProfileModels
          .put(UserProfileModel.fromEntity(_profile(name: 'Someone else')));
      await isar.habitModels.put(HabitModel.fromEntity(_habit('new')));
    });
    await settings.reset();

    final result = await restoreBackup(
        RestoreBackupParams(backupId: remote.saved.keys.single));

    expect(result.isRight(), isTrue);
    final profiles = await isar.userProfileModels.where().findAll();
    expect(profiles.single.toEntity().name, 'Aisha');
    final habits = await isar.habitModels.where().findAll();
    expect(habits.map((h) => h.habitId), ['quran', 'old']);
    expect(habits.last.isActive, isFalse);
    expect(await isar.streakRecordModels.count(), 3);
    final restored = await settings.load();
    expect(restored.themeMode, 'dark');
    expect(restored.language, 'ar');
  });

  test('an empty backup is refused and local data is kept', () async {
    await seed();
    final empty = BackupSnapshot(
      userId: 'u1',
      createdAt: _created,
      appVersion: '1.0.0',
      userProfile: const {},
      habits: const [],
      streakRecords: const [],
      settings: const {},
    );
    await remote.createBackup(empty);

    final result = await restoreBackup(RestoreBackupParams(backupId: empty.id));

    expect(result.isLeft(), isTrue);
    expect(await isar.habitModels.count(), 2);
  });

  test('a malformed backup fails without touching local data', () async {
    await seed();
    await createBackup(const CreateBackupParams(userId: 'u1'));
    final good = remote.saved.values.single;
    final bad = BackupSnapshot(
      userId: 'u1',
      createdAt: _created,
      appVersion: '1.0.0',
      userProfile: good.userProfile,
      habits: const [
        {'id': 'broken'}
      ],
      streakRecords: const [],
      settings: const {},
    );
    await remote.createBackup(bad);

    final result = await restoreBackup(RestoreBackupParams(backupId: bad.id));

    expect(result.isLeft(), isTrue);
    expect(await isar.habitModels.count(), 2);
    expect(await isar.streakRecordModels.count(), 3);
  });

  test('nothing is uploaded before onboarding', () async {
    final result = await createBackup(const CreateBackupParams(userId: 'u1'));

    expect(result.isLeft(), isTrue);
    expect(remote.saved, isEmpty);
  });

  // ── After a reinstall ─────────────────────────────────────────────────────

  Future<void> reinstall() async {
    await isar.writeTxn(() => isar.clear());
    await (await SharedPreferences.getInstance()).clear();
  }

  test('signing in after a reinstall brings back hours, days and Ramadan',
      () async {
    await seed();
    final today = DateTime.now();
    final day = DateTime(today.year, today.month, today.day);
    final days = TimelineRepositoryImpl(isar: isar);
    await days.saveTimeline(DailyTimeline(
      date: day,
      dayType: DayType.values.first,
      generatedAt: day,
      morningIntention: 'Be patient',
      blocks: [
        TimeBlock(
          id: 'fajr',
          type: TimeBlockType.prayer,
          startTime: day.add(const Duration(hours: 5)),
          endTime: day.add(const Duration(hours: 5, minutes: 20)),
          title: 'Fajr',
          priority: BlockPriority.values.first,
          isCompleted: true,
          linkedPrayer: PrayerName.fajr,
          completedAt: day.add(const Duration(hours: 5)),
        ),
      ],
    ));
    await isar.writeTxn(() => isar.ramadanProfileModels.put(
        RamadanProfileModel.fromEntity(RamadanProfile(
            id: 0,
            ramadanQuranPagesGoal: 33,
            createdAt: day,
            updatedAt: day))));
    await quran.save(const QuranMarks(page: 293, bookmarks: [261]));
    await createBackup(const CreateBackupParams(userId: 'u1'));
    // What Firestore keeps has to hold everything too.
    final content = BackupCodec.unpack(
        BackupCodec.pack(remote.saved.values.single));
    expect((content['timelines'] as List).single['morningIntention'],
        'Be patient');

    await reinstall();
    final account = (await check(const ListBackupsParams(userId: 'u1')))
        .getOrElse(() => throw 'failed');
    expect(account.hasLocalData, isFalse);
    await restoreBackup(RestoreBackupParams(backupId: account.latest!.id));

    final profile =
        (await isar.userProfileModels.where().findFirst())!.toEntity();
    expect(profile.isOnboardingComplete, isTrue);
    expect((profile.workStartHour, profile.workStartMinute), (9, 30));
    expect(profile.workDays, const [0, 1, 2, 3, 6]);
    final back = (await days.getTimeline(day)).getOrElse(() => null)!;
    expect(back.morningIntention, 'Be patient');
    expect(back.blocks.single.isCompleted, isTrue);
    expect(back.blocks.single.linkedPrayer, PrayerName.fajr);
    expect(
        (await isar.ramadanProfileModels.where().findFirst())!
            .ramadanQuranPagesGoal,
        33);
    expect(quran.load(), const QuranMarks(page: 293, bookmarks: [261]));
    // And the phone goes on saving to this account.
    expect(log.isLinked('u1'), isTrue);
  });

  test('a phone with its own data is not linked to an account that has some',
      () async {
    await seed();
    await createBackup(const CreateBackupParams(userId: 'u1'));
    await reinstall();
    await seed();

    final account = (await check(const ListBackupsParams(userId: 'u1')))
        .getOrElse(() => throw 'failed');

    expect(account.linked, isFalse);
    expect(account.hasLocalData, isTrue);
    expect(account.latest, isNotNull);
  });

  test('only a change makes another backup', () async {
    await seed();
    const params = CreateBackupParams(userId: 'u1', onlyIfChanged: true);
    expect((await createBackup(params)).getOrElse(() => false), isTrue);
    expect((await createBackup(params)).getOrElse(() => true), isFalse);

    await settings.save(const AppSettings(themeMode: 'light'));
    expect((await createBackup(params)).getOrElse(() => false), isTrue);
  });

  test('a change to the data is noticed', () async {
    final changed =
        IsarLocalDataStore(isar: isar, settings: settings, quran: quran)
            .changes
            .first;
    await seed();
    await changed.timeout(const Duration(seconds: 5));
  });
}
