import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/features/backup/data/models/backup_codec.dart';
import 'package:productive_muslim/features/backup/domain/entities/backup_snapshot.dart';

BackupSnapshot _snapshot({int habits = 14, int days = 1}) => BackupSnapshot(
      userId: 'user_001',
      createdAt: DateTime(2026),
      appVersion: '1.0.0',
      userProfile: const {'name': 'عمر', 'city': 'القاهرة'},
      habits: [
        for (var h = 0; h < habits; h++) {'id': 'habit-$h', 'name': 'Habit $h'},
      ],
      streakRecords: [
        for (var h = 0; h < habits; h++)
          for (var d = 0; d < days; d++)
            {
              'id': '0f8fad5b-d9cb-469f-a165-${h * 100000 + d}',
              'habitId': 'habit-$h',
              'date': DateTime(2024, 1, 1 + d).toIso8601String(),
              'completed': true,
            },
      ],
      settings: const {'language': 'ar'},
    );

void main() {
  test('what is packed comes back the same, Arabic included', () {
    final snapshot = _snapshot(days: 3);
    final back = BackupCodec.unpack(BackupCodec.pack(snapshot));
    expect(back['userProfile'], snapshot.userProfile);
    expect(back['habits'], snapshot.habits);
    expect(back['streakRecords'], snapshot.streakRecords);
    expect(back['settings'], snapshot.settings);
  });

  test('five years of fourteen daily habits still fit one document', () {
    final bytes = BackupCodec.pack(_snapshot(days: 5 * 365));
    expect(bytes.length, lessThan(BackupCodec.maxBytes));
  });
}
