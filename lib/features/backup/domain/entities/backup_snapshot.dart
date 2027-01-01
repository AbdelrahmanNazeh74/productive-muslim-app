import 'dart:convert';

import 'package:equatable/equatable.dart';

// Lightweight record used for listing available backups.
class BackupMetadata extends Equatable {
  final String id;
  final DateTime createdAt;
  final String appVersion;
  final int habitCount;
  final String userId;

  const BackupMetadata({
    required this.id,
    required this.createdAt,
    required this.appVersion,
    required this.habitCount,
    required this.userId,
  });

  @override
  List<Object?> get props => [id, createdAt, appVersion, habitCount, userId];
}

// Full snapshot of all user data, used for backup and restore.
class BackupSnapshot extends Equatable {
  final String userId;
  final DateTime createdAt;
  final String appVersion;
  final Map<String, dynamic> userProfile;
  final List<Map<String, dynamic>> habits;
  final List<Map<String, dynamic>> streakRecords;
  final Map<String, dynamic> settings;

  /// The days that were planned, with what was marked done and the notes.
  /// Empty in backups made before these were kept.
  final List<Map<String, dynamic>> timelines;
  final Map<String, dynamic>? ramadan;

  /// The page, bookmarks and choices of the mushaf. Null in older backups.
  final Map<String, dynamic>? quran;

  const BackupSnapshot({
    required this.userId,
    required this.createdAt,
    required this.appVersion,
    required this.userProfile,
    required this.habits,
    required this.streakRecords,
    required this.settings,
    this.timelines = const [],
    this.ramadan,
    this.quran,
  });

  /// True when there is no profile, which every set-up device has.
  bool get isEmpty => userProfile.isEmpty;

  /// The person's data, without who and when.
  Map<String, dynamic> get content => {
        'userProfile': userProfile,
        'habits': habits,
        'streakRecords': streakRecords,
        'settings': settings,
        'timelines': timelines,
        'ramadan': ramadan,
        'quran': quran,
      };

  /// Two snapshots with the same data have the same signature.
  String get signature {
    // FNV-1a: String.hashCode may differ from one run to the next.
    var hash = 0x811c9dc5;
    final text = jsonEncode(content);
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return '${text.length}-${hash.toRadixString(16)}';
  }

  String get id => '${userId}_${createdAt.millisecondsSinceEpoch}';

  BackupMetadata get metadata => BackupMetadata(
        id: id,
        createdAt: createdAt,
        appVersion: appVersion,
        habitCount: habits.length,
        userId: userId,
      );

  @override
  List<Object?> get props =>
      [userId, createdAt, appVersion, habits.length, streakRecords.length];
}
