import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/core/errors/failures.dart';
import 'package:productive_muslim/core/usecases/usecase.dart';
import 'package:productive_muslim/features/auth/data/repositories/mock_auth_repository_impl.dart';
import 'package:productive_muslim/features/auth/domain/usecases/auth_usecases.dart';
import 'package:productive_muslim/features/backup/domain/repositories/backup_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Backups extends Mock implements BackupRepository {}

void main() {
  late MockAuthRepositoryImpl auth;
  late _Backups backups;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    auth = MockAuthRepositoryImpl(await SharedPreferences.getInstance());
    backups = _Backups();
    when(() => backups.deleteAllBackups(any()))
        .thenAnswer((_) async => const Right(unit));
  });

  Future<bool> signedIn() async =>
      (await auth.getCurrentUser()).fold((_) => false, (u) => u != null);

  test('the backups go first, then the account', () async {
    final user = (await auth.signInWithGoogle()).getOrElse(() => throw '');
    final result = await DeleteAccount(auth, backups)(const NoParams());
    expect(result.isRight(), isTrue);
    verify(() => backups.deleteAllBackups(user.id)).called(1);
    expect(await signedIn(), isFalse);
  });

  test('the account stays when its backups could not be erased', () async {
    await auth.signInWithGoogle();
    when(() => backups.deleteAllBackups(any()))
        .thenAnswer((_) async => const Left(BackupFailure('offline')));
    final result = await DeleteAccount(auth, backups)(const NoParams());
    expect(result.isLeft(), isTrue);
    expect(await signedIn(), isTrue);
  });

  test('a guest has no account to delete', () async {
    await auth.signInAsGuest();
    final result = await DeleteAccount(auth, backups)(const NoParams());
    expect(result.isLeft(), isTrue);
    verifyNever(() => backups.deleteAllBackups(any()));
  });

  test('a release build never signs in to the demo account', () async {
    final release = MockAuthRepositoryImpl(
        await SharedPreferences.getInstance(),
        allowDemoAccount: false);
    expect((await release.signInWithGoogle()).isLeft(), isTrue);
  });
}
