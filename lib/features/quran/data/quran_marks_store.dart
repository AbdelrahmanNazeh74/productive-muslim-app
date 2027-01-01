import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/quran_marks.dart';

class QuranMarksStore {
  static const _key = 'quran_marks';

  final SharedPreferences _prefs;
  final _changes = StreamController<void>.broadcast();
  QuranMarksStore(this._prefs);

  /// Fires after every save.
  Stream<void> get changes => _changes.stream;

  QuranMarks load() {
    final saved = _prefs.getString(_key);
    if (saved == null) return const QuranMarks();
    try {
      return QuranMarks.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Unreadable marks should not keep the mushaf closed.
      return const QuranMarks();
    }
  }

  Future<void> save(QuranMarks marks) async {
    await _prefs.setString(_key, jsonEncode(marks.toJson()));
    _changes.add(null);
  }

  Future<void> clear() => _prefs.remove(_key);
}
