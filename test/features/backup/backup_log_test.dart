import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:productive_muslim/features/backup/data/services/prefs_backup_log.dart';

void main() {
  late SharedPreferences prefs;
  late PrefsBackupLog log;
  final day = DateTime(2026, 7, 1, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    log = PrefsBackupLog(prefs);
  });

  test('a phone is linked to one account at a time', () async {
    expect(log.isLinked('a'), isFalse);
    await log.link('a');
    expect(log.isLinked('a'), isTrue);
    await log.link('b');
    expect(log.isLinked('a'), isFalse);
    expect(log.isLinked('b'), isTrue);
  });

  test('backups of one day share a name, other days do not', () async {
    await log.link('a');
    final first = PrefsBackupLog.nameOf(prefs, day);
    await log.link('a');
    expect(PrefsBackupLog.nameOf(prefs, day.add(const Duration(hours: 5))),
        first);
    expect(PrefsBackupLog.nameOf(prefs, day.add(const Duration(days: 1))),
        isNot(first));
  });

  test('after a reinstall the earlier backup of the day is not replaced',
      () async {
    await log.link('a');
    final before = PrefsBackupLog.nameOf(prefs, day);
    await prefs.clear();
    await log.link('a');
    expect(PrefsBackupLog.nameOf(prefs, day), isNot(before));
  });

  test('the phone knows when its data belongs to another account', () async {
    expect(log.isLinkedToAnother('a'), isFalse);
    await log.link('a');
    expect(log.isLinkedToAnother('a'), isFalse);
    expect(log.isLinkedToAnother('b'), isTrue);
  });
}
