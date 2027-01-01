import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../domain/entities/backup_snapshot.dart';

/// Packs a backup into one compressed field.
///
/// A Firestore document holds 1 MiB and every element of a list in it counts
/// towards an index limit, which a year or two of daily records would reach.
/// The records repeat the same ids and keys, so they compress very well.
class BackupCodec {
  const BackupCodec._();

  /// Leaves room under Firestore's 1 MiB for the other fields.
  static const maxBytes = 1000 * 1000;

  /// Throws a [FormatException] when the backup is too large to store.
  static Uint8List pack(BackupSnapshot snapshot) {
    final json = jsonEncode({
      'userProfile': snapshot.userProfile,
      'habits': snapshot.habits,
      'streakRecords': snapshot.streakRecords,
      'settings': snapshot.settings,
    });
    final bytes = Uint8List.fromList(gzip.encode(utf8.encode(json)));
    if (bytes.length > maxBytes) {
      throw const FormatException('The backup is too large.');
    }
    return bytes;
  }

  static Map<String, dynamic> unpack(List<int> bytes) =>
      jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
}
