import 'dart:developer';
import 'dart:ui' show Locale;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import 'prayer_notification_service.dart';

/// News from the app's maker, sent from the Firebase console.
///
/// Prayer alerts do not come from here: the phone schedules those itself.
/// Android shows a message on its own while the app is closed or in the
/// background. While it is open nothing would appear, so [_show] does it.
class PushService {
  PushService(
    this._prefs, {
    FirebaseMessaging? messaging,
    Future<void> Function(String id, String name)? createChannel,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _createChannel =
            createChannel ?? PrayerNotificationService.createUpdatesChannel;

  final SharedPreferences _prefs;
  final FirebaseMessaging _messaging;
  final Future<void> Function(String id, String name) _createChannel;

  /// Also named in AndroidManifest.xml.
  static const channelId = 'app_updates';

  static const languages = ['ar', 'en'];

  /// The topic to send to, so that people get the message in their language.
  static String topicFor(String language) => 'updates_$language';

  static const _kApplied = 'push_applied';

  bool _listening = false;
  String _language = languages.first;
  Future<void>? _running;

  /// Leaves the permission to [PrayerNotificationService], which asks once.
  ///
  /// Makes Firebase match the person's choice. Safe to call often: it only
  /// reaches the network when the choice or the language has changed.
  Future<void> apply({required bool enabled, required String language}) {
    final previous = _running ?? Future<void>.value();
    return _running = previous.then((_) => _apply(enabled, language));
  }

  Future<void> _apply(bool enabled, String language) async {
    final wanted = enabled ? language : 'off';
    try {
      if (enabled) await _prepare(language);
      final applied = _prefs.getString(_kApplied);
      if (applied == wanted) return;
      // Nobody has been registered yet, so there is nothing to undo.
      if (!enabled && applied == null) return;

      if (enabled) {
        await _messaging.setAutoInitEnabled(true);
        await _messaging.getToken();
        // Only a topic that was joined can be left: Firebase refuses the rest.
        if (languages.contains(applied)) {
          await _messaging.unsubscribeFromTopic(topicFor(applied!));
        }
        await _messaging.subscribeToTopic(topicFor(language));
      } else {
        // Without its token the phone can no longer be reached at all.
        await _messaging.setAutoInitEnabled(false);
        await _messaging.deleteToken();
      }
      await _prefs.setString(_kApplied, wanted);
    } catch (e, stack) {
      // Usually no network. Not saved, so the next launch tries again.
      log('Could not update push messages',
          name: 'PushService', error: e, stackTrace: stack);
    }
  }

  Future<void> _prepare(String language) async {
    _language = language;
    await _createChannel(
        channelId, lookupAppLocalizations(Locale(language)).notifUpdates);
    if (_listening) return;
    _listening = true;
    FirebaseMessaging.onMessage.listen(_show);
  }

  Future<void> _show(RemoteMessage message) async {
    final n = message.notification;
    if (n == null || _prefs.getString(_kApplied) == 'off') return;
    await PrayerNotificationService.showNow(
      id: message.messageId.hashCode & 0x3fffffff | 0x20000000,
      title: n.title,
      body: n.body,
      android: AndroidNotificationDetails(
        channelId,
        lookupAppLocalizations(Locale(_language)).notifUpdates,
        styleInformation: const BigTextStyleInformation(''),
      ),
    );
  }
}
