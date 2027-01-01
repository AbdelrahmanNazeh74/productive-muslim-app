import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../backup/domain/repositories/backup_repository.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class SignInWithGoogle extends UseCase<AuthUser, NoParams> {
  final AuthRepository _repository;
  SignInWithGoogle(this._repository);

  @override
  Future<Either<Failure, AuthUser>> call(NoParams params) =>
      _repository.signInWithGoogle();
}

class SignInAsGuest extends UseCase<AuthUser, NoParams> {
  final AuthRepository _repository;
  SignInAsGuest(this._repository);

  @override
  Future<Either<Failure, AuthUser>> call(NoParams params) =>
      _repository.signInAsGuest();
}

class SignOut extends UseCase<Unit, NoParams> {
  final AuthRepository _repository;
  SignOut(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.signOut();
}

/// For a lost or borrowed phone: no device can reach the account any more until
/// someone signs in on it again.
class SignOutEverywhere extends UseCase<Unit, NoParams> {
  final AuthRepository _repository;
  SignOutEverywhere(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.signOutEverywhere();
}

/// Signs out when another device has ended this session. Gives true when it did.
class EndClosedSession {
  final AuthRepository _repository;
  EndClosedSession(this._repository);

  Future<bool> call() async {
    if (!await _repository.sessionHasEnded()) return false;
    return (await _repository.signOut()).isRight();
  }
}

/// Deletes every cloud backup, then the account itself.
class DeleteAccount extends UseCase<Unit, NoParams> {
  final AuthRepository _auth;
  final BackupRepository _backups;
  DeleteAccount(this._auth, this._backups);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _auth.deleteAccount((userId) async =>
          (await _backups.deleteAllBackups(userId)).isRight());
}

class GetCurrentUser extends UseCase<AuthUser?, NoParams> {
  final AuthRepository _repository;
  GetCurrentUser(this._repository);

  @override
  Future<Either<Failure, AuthUser?>> call(NoParams params) =>
      _repository.getCurrentUser();
}

// WatchAuthState returns a Stream — not a Future — so it does not extend UseCase.
class WatchAuthState {
  final AuthRepository _repository;
  WatchAuthState(this._repository);

  Stream<AuthUser?> call() => _repository.authStateChanges();
}
