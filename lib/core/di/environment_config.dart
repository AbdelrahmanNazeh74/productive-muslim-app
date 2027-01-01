import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/repositories/firebase_auth_repository_impl.dart';
import '../../features/auth/data/repositories/mock_auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/backup/data/repositories/firebase_backup_repository_impl.dart';
import '../../features/backup/data/repositories/mock_backup_repository_impl.dart';
import '../../features/backup/data/services/prefs_backup_log.dart';
import '../../features/backup/domain/repositories/backup_repository.dart';
import '../../firebase_options.dart';

class EnvironmentConfig {
  EnvironmentConfig._();

  static bool _firebaseAvailable = false;
  static bool get firebaseAvailable => _firebaseAvailable;

  /// Call once at app startup before [AppDependencies.init].
  /// Initialises Firebase; on any failure the app continues with mock repositories.
  static Future<void> initializeIfAvailable() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _firebaseAvailable = true;
    } catch (_) {
      _firebaseAvailable = false;
      return;
    }
    await _keepNoCloudCopy();
  }

  /// Firestore would keep a copy of every backup on the phone, and signing out
  /// does not erase it. The app reads from the server only, so it needs none.
  static Future<void> _keepNoCloudCopy() async {
    final db = FirebaseFirestore.instance;
    db.settings = const Settings(persistenceEnabled: false);
    try {
      // What earlier versions left behind.
      await db.clearPersistence();
    } catch (e) {
      log('Could not clear the Firestore copy',
          name: 'EnvironmentConfig', error: e);
    }
  }

  static AuthRepository authRepository(SharedPreferences prefs) {
    if (_firebaseAvailable) return FirebaseAuthRepositoryImpl(prefs);
    return MockAuthRepositoryImpl(prefs, allowDemoAccount: !kReleaseMode);
  }

  static BackupRepository backupRepository(SharedPreferences prefs) {
    if (_firebaseAvailable) {
      return FirebaseBackupRepositoryImpl(
          (day) => PrefsBackupLog.nameOf(prefs, day));
    }
    return MockBackupRepositoryImpl();
  }
}
