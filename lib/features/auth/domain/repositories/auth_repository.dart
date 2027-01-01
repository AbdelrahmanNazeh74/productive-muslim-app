import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthUser>> signInWithGoogle();
  Future<Either<Failure, AuthUser>> signInAsGuest();
  Future<Either<Failure, Unit>> signOut();

  /// Deletes the signed-in account. [eraseCloudData] runs once the person has
  /// proved who they are, and the account goes only if it returns true.
  Future<Either<Failure, Unit>> deleteAccount(
      Future<bool> Function(String userId) eraseCloudData);

  Future<Either<Failure, AuthUser?>> getCurrentUser();
  Stream<AuthUser?> authStateChanges();
}
