/// The app moved from `isar` 3.1.0 to `isar_community`, because the Play Store
/// wants native code built for 16 KB memory pages. The fixture is a database
/// written by the old package, holding invented data.
library;

import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:productive_muslim/features/habits/data/models/habit_model.dart';
import 'package:productive_muslim/features/onboarding/data/models/user_profile_model.dart';
import 'package:productive_muslim/features/prayer/data/models/cached_prayer_day_model.dart';
import 'package:productive_muslim/features/ramadan/data/models/ramadan_profile_model.dart';
import 'package:productive_muslim/features/timeline/data/models/daily_timeline_model.dart';
import 'package:productive_muslim/features/timeline/data/models/time_block_model.dart';
import 'package:productive_muslim/features/timeline/data/repositories/timeline_repository_impl.dart';

import '../helpers/isar_test_library.dart';

void main() {
  setUpAll(() => Isar.initializeIsarCore(
      libraries: {Abi.current(): isarTestLibraryPath()}));

  test('data saved by the earlier version is still there', () async {
    final dir = await Directory.systemTemp.createTemp('pm_upgrade_test');
    await File('${dir.path}/upgrade.isar').writeAsBytes(gzip.decode(
        await File('test/fixtures/isar_3_1_0.isar.gz').readAsBytes()));
    final isar = await Isar.open(
      [
        UserProfileModelSchema,
        CachedPrayerDayModelSchema,
        TimeBlockModelSchema,
        DailyTimelineModelSchema,
        HabitModelSchema,
        StreakRecordModelSchema,
        RamadanProfileModelSchema,
      ],
      directory: dir.path,
      name: 'upgrade',
    );
    addTearDown(() async {
      await isar.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    });

    final profile =
        (await isar.userProfileModels.where().findFirst())!.toEntity();
    expect(profile.name, 'Aisha');
    expect(profile.latitude, 30.0444);
    expect(profile.workDays, [0, 1, 2, 3, 6]);

    expect(await isar.habitModels.count(), 2);
    expect(
        await isar.streakRecordModels.filter().completedEqualTo(true).count(),
        3);

    final day = (await TimelineRepositoryImpl(isar: isar)
            .getTimeline(DateTime(2026, 7, 3)))
        .getOrElse(() => null)!;
    expect(day.morningIntention, 'صلاة الفجر في المسجد');
    expect(day.blocks.single.isCompleted, isTrue);

    // And it can still be written to.
    await isar.writeTxn(() => isar.userProfileModels
        .put(UserProfileModel.fromEntity(profile.copyWith(name: 'Aisha H'))));
    expect((await isar.userProfileModels.where().findFirst())!.name, 'Aisha H');
  });
}
