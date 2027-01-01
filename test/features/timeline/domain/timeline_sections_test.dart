import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/features/onboarding/domain/entities/user_profile.dart';
import 'package:productive_muslim/features/prayer/data/repositories/prayer_time_service.dart';
import 'package:productive_muslim/features/prayer/domain/entities/prayer_times.dart';
import 'package:productive_muslim/features/timeline/domain/usecases/timeline_generator_service.dart';
import 'package:productive_muslim/features/timeline/domain/usecases/timeline_sections.dart';

final _profile = UserProfile(
  name: 'Omar',
  gender: 'male',
  occupationId: 'software_engineer',
  occupationLabel: 'Software Engineer',
  occupationType: 'office',
  workStartHour: 9,
  workStartMinute: 0,
  workEndHour: 17,
  workEndMinute: 0,
  workDays: const [6, 0, 1, 2, 3],
  latitude: 30.0444,
  longitude: 31.2357,
  city: 'Cairo',
  timezone: 'Africa/Cairo',
  calculationMethod: 'Egyptian',
  madhab: 'shafi',
  prayerBufferMinutes: 10,
  fitnessActivityIds: const ['gym'],
  gymDays: const [0, 2, 4],
  gymDurationMinutes: 60,
  preferredGymTime: 'evening',
  targetSleepHours: 7,
  wakeUpOffsetFromFajrMinutes: -20,
  dailyQuranPagesGoal: 4,
  isRamadanMode: false,
  cycleAwareStreaks: false,
  createdAt: DateTime(2026),
  isOnboardingComplete: true,
);

void main() {
  for (final (name, date) in [
    ('a day off', DateTime(2027, 1, 1)),
    ('a workday', DateTime(2027, 1, 4)),
  ]) {
    test('every block appears once and in time order on $name', () {
      final prayers = PrayerTimeService()
          .getPrayerTimes(profile: _profile, date: date)
          .getOrElse(() => fail('no prayer times'));
      final blocks = TimelineGeneratorService()
          .generate(date: date, profile: _profile, prayerTimes: prayers)
          .blocks;

      final sections = splitIntoSections(blocks);

      expect(sections.map((s) => s.prayer), [null, ...PrayerName.values]);
      final shown = [for (final s in sections) ...s.blocks];
      expect(shown.map((b) => b.id).toSet(), hasLength(shown.length));
      expect(shown, hasLength(blocks.length));
      for (var i = 1; i < shown.length; i++) {
        expect(shown[i].startTime.isBefore(shown[i - 1].startTime), isFalse);
      }
    });
  }

  test('an empty day has no sections', () {
    expect(splitIntoSections(const []), isEmpty);
  });
}
