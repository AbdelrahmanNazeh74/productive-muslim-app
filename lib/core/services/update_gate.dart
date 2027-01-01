import 'dart:async';
import 'dart:developer';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';

/// Closes versions that have a security problem.
///
/// The oldest version that may still run is a parameter in Firebase Remote
/// Config, one for each platform. Without the parameter, without a connection
/// or with a value that is not a version, every version runs.
class UpdateGate {
  UpdateGate({
    FirebaseRemoteConfig? config,
    String version = AppConstants.appVersion,
  })  : _config = config ?? FirebaseRemoteConfig.instance,
        _version = version;

  final FirebaseRemoteConfig _config;
  final String _version;

  static String? get parameter => switch (defaultTargetPlatform) {
        TargetPlatform.android => 'min_version_android',
        TargetPlatform.iOS => 'min_version_ios',
        _ => null,
      };

  final ValueNotifier<bool> closed = ValueNotifier(false);

  /// First what the last check found, so that going offline is no way around
  /// it, then a new check.
  Future<void> check() async {
    final name = parameter;
    if (name == null) return;
    try {
      await _config.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 20),
        minimumFetchInterval: const Duration(hours: 1),
      ));
      closed.value = isOlder(_version, _config.getString(name));
      await _config.fetchAndActivate();
      closed.value = isOlder(_version, _config.getString(name));
    } catch (e, stack) {
      // Usually no network. The next start tries again.
      log('Could not check for a required update',
          name: 'UpdateGate', error: e, stackTrace: stack);
    }
  }

  @visibleForTesting
  static bool isOlder(String version, String minimum) {
    final mine = _parts(version), least = _parts(minimum);
    if (mine == null || least == null) return false;
    for (var i = 0; i < 3; i++) {
      if (mine[i] != least[i]) return mine[i] < least[i];
    }
    return false;
  }

  static List<int>? _parts(String version) {
    final match = RegExp(r'^(\d{1,6})\.(\d{1,6})\.(\d{1,6})$')
        .firstMatch(version.trim());
    return match == null
        ? null
        : [for (var i = 1; i <= 3; i++) int.parse(match[i]!)];
  }
}
