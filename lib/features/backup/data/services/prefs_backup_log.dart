import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/backup_snapshot.dart';
import '../../domain/usecases/backup_usecases.dart';

class PrefsBackupLog implements BackupLog {
  static const _at = 'last_backup_at';
  static const _signature = 'last_backup_signature';
  static const _account = 'backup_account';
  static const _device = 'backup_device';

  final SharedPreferences _prefs;
  PrefsBackupLog(this._prefs);

  @override
  bool isLinked(String userId) => _prefs.getString(_account) == userId;

  @override
  bool isLinkedToAnother(String userId) {
    final account = _prefs.getString(_account);
    return account != null && account != userId;
  }

  @override
  bool get hasOwner => _prefs.getString(_account) != null;

  @override
  Future<void> unlink() async {
    for (final key in [_account, _signature, _at, _device]) {
      await _prefs.remove(key);
    }
  }

  @override
  Future<void> link(String userId) async {
    if (isLinked(userId)) return;
    await _prefs.setString(_account, userId);
    await _prefs.remove(_signature);
    // A new name, so the backups that were there before are not written over.
    await _prefs.setString(_device, const Uuid().v4());
  }

  @override
  DateTime? get lastBackupAt {
    final ms = _prefs.getInt(_at);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  String? get lastSignature => _prefs.getString(_signature);

  @override
  Future<void> record(BackupSnapshot snapshot) async {
    await _prefs.setInt(_at, snapshot.createdAt.millisecondsSinceEpoch);
    await _prefs.setString(_signature, snapshot.signature);
  }

  /// Names this device's backup of one day.
  static String nameOf(SharedPreferences prefs, DateTime day) {
    final device = prefs.getString(_device) ?? 'unlinked';
    return '${day.toIso8601String().substring(0, 10)}_$device';
  }
}
