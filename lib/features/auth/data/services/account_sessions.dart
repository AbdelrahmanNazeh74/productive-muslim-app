import 'package:cloud_firestore/cloud_firestore.dart';

/// Signing out of every phone, without a server of our own.
///
/// Firebase can only take back a sign-in from a server. Here the account keeps
/// the time of the last "sign out everywhere", and firestore.rules refuses
/// every sign-in from before it.
class AccountSessions {
  static const _patience = Duration(seconds: 15);

  final FirebaseFirestore _db;
  AccountSessions({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String userId) => _db
      .collection('users')
      .doc(userId)
      .collection('security')
      .doc('sessions');

  /// Ends every session, this one too. A transaction, because that fails
  /// without a connection. A plain write would wait and go out much later, and
  /// end a session that is newer than the wish.
  Future<void> endAll(String userId) => _db.runTransaction<void>(
        (t) async =>
            t.set(_doc(userId), {'validAfter': FieldValue.serverTimestamp()}),
        timeout: _patience,
        maxAttempts: 1,
      ).timeout(_patience);

  /// Sign-ins from before this time are over. Null when that never happened.
  Future<DateTime?> endedAt(String userId) async {
    final doc = await _doc(userId)
        .get(const GetOptions(source: Source.server))
        .timeout(_patience);
    return (doc.data()?['validAfter'] as Timestamp?)?.toDate();
  }

  /// For an account that is being deleted.
  Future<void> forget(String userId) =>
      _doc(userId).delete().timeout(_patience);
}
