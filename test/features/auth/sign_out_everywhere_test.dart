import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/core/usecases/usecase.dart';
import 'package:productive_muslim/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:productive_muslim/features/auth/data/services/account_sessions.dart';
import 'package:productive_muslim/features/auth/domain/usecases/auth_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends Mock implements fb.FirebaseAuth {}

class _User extends Mock implements fb.User {}

class _Token extends Mock implements fb.IdTokenResult {}

class _Google extends Mock implements GoogleSignIn {}

class _Sessions extends Mock implements AccountSessions {}

void main() {
  late _Auth auth;
  late _Google google;
  late _Sessions sessions;
  late FirebaseAuthRepositoryImpl repository;
  final signedInAt = DateTime.utc(2027, 1, 2, 9);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    auth = _Auth();
    google = _Google();
    sessions = _Sessions();
    final user = _User();
    final token = _Token();
    when(() => user.uid).thenReturn('amal');
    when(() => user.isAnonymous).thenReturn(false);
    when(user.getIdTokenResult).thenAnswer((_) async => token);
    when(() => token.authTime).thenReturn(signedInAt);
    when(() => auth.currentUser).thenReturn(user);
    when(auth.signOut).thenAnswer((_) async {});
    when(google.signOut).thenAnswer((_) async => null);
    when(() => sessions.endAll('amal')).thenAnswer((_) async {});
    repository = FirebaseAuthRepositoryImpl(
        await SharedPreferences.getInstance(),
        auth: auth,
        googleSignIn: google,
        sessions: sessions);
  });

  test('every session ends before this phone signs out', () async {
    final result = await SignOutEverywhere(repository)(const NoParams());
    expect(result.isRight(), isTrue);
    verifyInOrder([() => sessions.endAll('amal'), auth.signOut]);
  });

  test('without a connection the person stays signed in and is told', () async {
    when(() => sessions.endAll('amal')).thenThrow(Exception('offline'));
    final result = await SignOutEverywhere(repository)(const NoParams());
    expect(result.isLeft(), isTrue);
    verifyNever(auth.signOut);
  });

  test('a problem at Google does not keep anyone signed in', () async {
    when(google.signOut).thenThrow(Exception('no play services'));
    expect((await repository.signOut()).isRight(), isTrue);
    verify(auth.signOut).called(1);
  });

  group('this phone signs out', () {
    Future<bool> ends(DateTime? endedAt) async {
      when(() => sessions.endedAt('amal')).thenAnswer((_) async => endedAt);
      return EndClosedSession(repository)();
    }

    test('when it signed in before the end', () async {
      expect(await ends(signedInAt.add(const Duration(hours: 1))), isTrue);
      verify(auth.signOut).called(1);
    });

    test('and not when it signed in later, or nothing was ended', () async {
      expect(await ends(signedInAt.subtract(const Duration(seconds: 1))),
          isFalse);
      expect(await ends(null), isFalse);
      verifyNever(auth.signOut);
    });

    test('and not because the question could not be answered', () async {
      when(() => sessions.endedAt('amal')).thenThrow(Exception('offline'));
      expect(await EndClosedSession(repository)(), isFalse);
      verifyNever(auth.signOut);
    });
  });
}
