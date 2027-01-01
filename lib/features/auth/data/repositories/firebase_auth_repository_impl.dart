import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../firebase_options.dart';

/// Google accounts through Firebase. A guest is only a note on this device, so
/// guest mode works offline and sends nothing anywhere.
class FirebaseAuthRepositoryImpl implements AuthRepository {
  static const _guestKey = 'guest_id';

  final SharedPreferences _prefs;
  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthRepositoryImpl(
    this._prefs, {
    fb.FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(
              scopes: ['email'],
              serverClientId: DefaultFirebaseOptions.webClientId,
            );

  Future<fb.AuthCredential?> _askGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account == null) return null;
    final google = await account.authentication;
    return fb.GoogleAuthProvider.credential(
      accessToken: google.accessToken,
      idToken: google.idToken,
    );
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithGoogle() async {
    try {
      final credential = await _askGoogle();
      if (credential == null) {
        return const Left(AuthFailure('Google Sign-In was cancelled.'));
      }
      final user = (await _auth.signInWithCredential(credential)).user;
      if (user == null) {
        return const Left(AuthFailure('Sign-in returned no user.'));
      }
      await _prefs.remove(_guestKey);
      return Right(_toAuthUser(user));
    } on fb.FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Firebase auth error: ${e.code}'));
    } catch (e) {
      return Left(AuthFailure('Google Sign-In failed: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInAsGuest() async {
    final id = _prefs.getString(_guestKey) ?? 'guest_${const Uuid().v4()}';
    await _prefs.setString(_guestKey, id);
    return Right(_guest(id));
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _prefs.remove(_guestKey);
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
      return const Right(unit);
    } catch (e) {
      return Left(AuthFailure('Sign-out failed: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount(
      Future<bool> Function(String userId) eraseCloudData) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      return const Left(AuthFailure('No account to delete.'));
    }
    try {
      // Firebase deletes an account only after a recent sign-in. Asking first
      // means nothing is erased when the person changes their mind here.
      final credential = await _askGoogle();
      if (credential == null) {
        return const Left(AuthFailure('Google Sign-In was cancelled.'));
      }
      await user.reauthenticateWithCredential(credential);
      if (!await eraseCloudData(user.uid)) {
        return const Left(AuthFailure('Cloud data could not be erased.'));
      }
      await user.delete();
      await _googleSignIn.disconnect();
      return const Right(unit);
    } catch (e) {
      return Left(AuthFailure('Account deletion failed: $e'));
    }
  }

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async =>
      Right(_current(_auth.currentUser));

  @override
  Stream<AuthUser?> authStateChanges() => _auth.authStateChanges().map(_current);

  AuthUser? _current(fb.User? user) {
    if (user != null) return _toAuthUser(user);
    final guest = _prefs.getString(_guestKey);
    return guest == null ? null : _guest(guest);
  }

  AuthUser _guest(String id) => AuthUser(
      id: id, email: '', displayName: 'Guest', isAnonymous: true);

  AuthUser _toAuthUser(fb.User user) => AuthUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        isAnonymous: user.isAnonymous,
      );
}
