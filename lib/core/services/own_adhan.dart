import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which prayers a file is for.
enum OwnAdhanSlot { daily, fajr }

/// An adhan file the person picked. It is copied to the phone's own list of
/// notification sounds and never leaves the phone.
class OwnAdhan {
  final String uri;
  final String name;
  final int seconds;

  const OwnAdhan({
    required this.uri,
    required this.name,
    required this.seconds,
  });
}

/// The picked file can't be used: not audio, or far too long.
class UnusableAdhanFile implements Exception {
  const UnusableAdhanFile();
}

class OwnAdhanStore {
  OwnAdhanStore(this._prefs);

  final SharedPreferences _prefs;

  static const _channel = MethodChannel('productive_muslim/own_adhan');

  static String _key(OwnAdhanSlot slot) => 'own_adhan_${slot.name}';

  /// Android 10 is the first that lets an app add a sound without asking for
  /// access to all files.
  static Future<bool> isSupported() async {
    try {
      return await _channel.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  OwnAdhan? saved(OwnAdhanSlot slot) {
    final text = _prefs.getString(_key(slot));
    if (text == null) return null;
    final map = jsonDecode(text) as Map<String, dynamic>;
    return OwnAdhan(
      uri: map['uri'] as String,
      name: map['name'] as String,
      seconds: map['seconds'] as int,
    );
  }

  /// The saved file, unless it has been deleted from the phone since.
  Future<OwnAdhan?> playable(OwnAdhanSlot slot) async {
    final own = saved(slot);
    if (own == null) return null;
    final exists =
        await _channel.invokeMethod<bool>('exists', own.uri) ?? false;
    if (exists) return own;
    await _prefs.remove(_key(slot));
    return null;
  }

  /// Opens the phone's file picker. Null when nothing was picked.
  ///
  /// The file it replaces stays until [forget] is called with it, so that the
  /// alerts already scheduled keep their sound until they are made again.
  Future<OwnAdhan?> pick(OwnAdhanSlot slot) async {
    final Map<String, dynamic>? picked;
    try {
      picked = await _channel.invokeMapMethod<String, dynamic>('pick');
    } on PlatformException {
      throw const UnusableAdhanFile();
    }
    if (picked == null) return null;
    final own = OwnAdhan(
      uri: picked['uri'] as String,
      name: picked['name'] as String,
      seconds: picked['seconds'] as int,
    );
    await _prefs.setString(
        _key(slot),
        jsonEncode(
            {'uri': own.uri, 'name': own.name, 'seconds': own.seconds}));
    return own;
  }

  Future<void> clear(OwnAdhanSlot slot) => _prefs.remove(_key(slot));

  /// Deletes the app's copy of the file.
  static Future<void> forget(OwnAdhan own) async {
    try {
      await _channel.invokeMethod<void>('delete', own.uri);
    } on MissingPluginException {
      // Nothing was copied on this platform.
    }
  }
}
