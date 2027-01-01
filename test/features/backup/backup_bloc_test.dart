import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/core/errors/failures.dart';
import 'package:productive_muslim/core/usecases/usecase.dart';
import 'package:productive_muslim/features/auth/domain/entities/auth_user.dart';
import 'package:productive_muslim/features/auth/domain/usecases/auth_usecases.dart';
import 'package:productive_muslim/features/backup/domain/entities/backup_snapshot.dart';
import 'package:productive_muslim/features/backup/domain/usecases/backup_usecases.dart';
import 'package:productive_muslim/features/backup/presentation/bloc/backup_bloc.dart';

// ── Mocks ─────────────────────────────────────────────────────────────────────

class MockCreateBackup extends Mock implements CreateBackup {}
class MockRestoreBackup extends Mock implements RestoreBackup {}
class MockListBackups extends Mock implements ListBackups {}
class MockGetCurrentUser extends Mock implements GetCurrentUser {}
class MockCheckAccount extends Mock implements CheckAccount {}
class MockLinkAccount extends Mock implements LinkAccount {}
class MockBackupLog extends Mock implements BackupLog {}

// ── Helpers ───────────────────────────────────────────────────────────────────

const _authUser = AuthUser(
  id: 'user_001',
  email: 'user@test.com',
  isAnonymous: false,
);

const _guestUser = AuthUser(
  id: 'guest_001',
  email: '',
  isAnonymous: true,
);

BackupSnapshot _snapshot({String userId = 'user_001'}) => BackupSnapshot(
      userId: userId,
      createdAt: DateTime(2026, 6, 28, 12),
      appVersion: '1.0.0',
      userProfile: const {},
      habits: const [],
      streakRecords: const [],
      settings: const {},
    );

BackupMetadata _meta({String userId = 'user_001', int habitCount = 5}) =>
    BackupMetadata(
      id: '${userId}_1234567890',
      createdAt: DateTime(2026, 6, 28, 10),
      appVersion: '1.0.0',
      habitCount: habitCount,
      userId: userId,
    );

BackupBloc _makeBloc({
  required MockCreateBackup create,
  required MockRestoreBackup restore,
  required MockListBackups list,
  required MockGetCurrentUser getUser,
  required MockBackupLog log,
  required MockCheckAccount check,
  required MockLinkAccount link,
}) =>
    BackupBloc(
      createBackup: create,
      restoreBackup: restore,
      listBackups: list,
      getCurrentUser: getUser,
      log: log,
      checkAccount: check,
      linkAccount: link,
    );

void main() {
  late MockCreateBackup mockCreate;
  late MockRestoreBackup mockRestore;
  late MockListBackups mockList;
  late MockGetCurrentUser mockGetUser;
  late MockBackupLog mockLog;
  late MockCheckAccount mockCheck;
  late MockLinkAccount mockLink;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const CreateBackupParams(userId: 'user_001'));
    registerFallbackValue(const RestoreBackupParams(backupId: 'id'));
    registerFallbackValue(const ListBackupsParams(userId: 'user_001'));
  });

  setUp(() {
    mockCreate = MockCreateBackup();
    mockRestore = MockRestoreBackup();
    mockList = MockListBackups();
    mockGetUser = MockGetCurrentUser();
    mockLog = MockBackupLog();
    mockCheck = MockCheckAccount();
    mockLink = MockLinkAccount();
    when(() => mockLog.lastBackupAt).thenReturn(null);
    when(() => mockLink(any())).thenAnswer((_) async => const Right(unit));
    when(() => mockCheck(any())).thenAnswer((_) async =>
        const Right(AccountCheck(linked: true, hasLocalData: true)));
  });

  // 1 ─ Initial state
  test('initial state is BackupInitial', () {
    final bloc = _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink);
    expect(bloc.state, const BackupInitial());
    bloc.close();
  });

  // 2 ─ BackupRequested success
  blocTest<BackupBloc, BackupState>(
    'BackupRequested emits InProgress → Loaded on success',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCreate(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => mockList(any()))
          .thenAnswer((_) async => Right([_meta()]));
    },
    act: (b) => b.add(const BackupRequested()),
    expect: () => [
      const BackupInProgress(),
      BackupLoaded(backups: [_meta()], lastBackupAt: null),
    ],
    verify: (_) => verify(() => mockCreate(any())).called(1),
  );

  // 3 ─ BackupRequested failure
  blocTest<BackupBloc, BackupState>(
    'BackupRequested emits InProgress → Error on failure',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCreate(any())).thenAnswer(
          (_) async => const Left(BackupFailure('disk full')));
    },
    act: (b) => b.add(const BackupRequested()),
    expect: () =>
        [const BackupInProgress(), const BackupError('disk full')],
  );

  // 4 ─ BackupRequested: guest cannot backup
  blocTest<BackupBloc, BackupState>(
    'BackupRequested emits Error when user is anonymous guest',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () => when(() => mockGetUser(any()))
        .thenAnswer((_) async => const Right(_guestUser)),
    act: (b) => b.add(const BackupRequested()),
    expect: () => [
      const BackupError('Sign in to enable cloud backup'),
    ],
    verify: (_) => verifyNever(() => mockCreate(any())),
  );

  // 5 ─ BackupListRequested success
  blocTest<BackupBloc, BackupState>(
    'BackupListRequested emits InProgress → Loaded with list',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () => when(() => mockList(any()))
        .thenAnswer((_) async => Right([_meta(), _meta(habitCount: 3)])),
    act: (b) => b.add(const BackupListRequested('user_001')),
    expect: () => [
      const BackupInProgress(),
      BackupLoaded(
          backups: [_meta(), _meta(habitCount: 3)], lastBackupAt: null),
    ],
  );

  // 6 ─ BackupListRequested empty list
  blocTest<BackupBloc, BackupState>(
    'BackupListRequested emits empty Loaded when no backups',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () => when(() => mockList(any()))
        .thenAnswer((_) async => const Right([])),
    act: (b) => b.add(const BackupListRequested('user_001')),
    expect: () => [
      const BackupInProgress(),
      const BackupLoaded(backups: [], lastBackupAt: null),
    ],
  );

  // 7 ─ BackupListRequested failure
  blocTest<BackupBloc, BackupState>(
    'BackupListRequested emits BackupError on failure',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () => when(() => mockList(any()))
        .thenAnswer((_) async => const Left(BackupFailure('io error'))),
    act: (b) => b.add(const BackupListRequested('user_001')),
    expect: () =>
        [const BackupInProgress(), const BackupError('io error')],
  );

  // 8 ─ RestoreRequested success
  blocTest<BackupBloc, BackupState>(
    'RestoreRequested emits InProgress → RestoreSuccess',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockRestore(any()))
          .thenAnswer((_) async => Right(_snapshot()));
    },
    act: (b) => b.add(const RestoreRequested('user_001_1234567890')),
    expect: () => [
      const BackupInProgress(),
      RestoreSuccess(_snapshot()),
    ],
  );

  // 9 ─ RestoreRequested failure
  blocTest<BackupBloc, BackupState>(
    'RestoreRequested emits BackupError on failure',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockRestore(any())).thenAnswer(
          (_) async => const Left(BackupFailure('not found')));
    },
    act: (b) => b.add(const RestoreRequested('bad_id')),
    expect: () =>
        [const BackupInProgress(), const BackupError('not found')],
  );

  // 10 ─ RestoreRequested: guest cannot restore
  blocTest<BackupBloc, BackupState>(
    'RestoreRequested emits Error when user is anonymous',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () => when(() => mockGetUser(any()))
        .thenAnswer((_) async => const Right(_guestUser)),
    act: (b) => b.add(const RestoreRequested('some_id')),
    expect: () => [const BackupError('Sign in to restore backups')],
    verify: (_) => verifyNever(() => mockRestore(any())),
  );

  // 11 ─ Auto-backup: skips when user is anonymous
  blocTest<BackupBloc, BackupState>(
    'BackupAutoRequested emits nothing when user is anonymous',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () => when(() => mockGetUser(any()))
        .thenAnswer((_) async => const Right(_guestUser)),
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [],
    verify: (_) => verifyNever(() => mockCreate(any())),
  );

  // ─── Saving by itself ───

  blocTest<BackupBloc, BackupState>(
    'a change is saved, and the list shows it',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCreate(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => mockList(any()))
          .thenAnswer((_) async => Right([_meta()]));
    },
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [BackupLoaded(backups: [_meta()])],
    verify: (_) {
      final params = verify(() => mockCreate(captureAny())).captured.single
          as CreateBackupParams;
      expect(params.onlyIfChanged, isTrue);
    },
  );

  blocTest<BackupBloc, BackupState>(
    'nothing is shown when nothing has changed',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCreate(any()))
          .thenAnswer((_) async => const Right(false));
    },
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [],
    verify: (_) => verifyNever(() => mockList(any())),
  );

  blocTest<BackupBloc, BackupState>(
    'a failed save stays quiet',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCreate(any())).thenAnswer(
          (_) async => const Left(BackupFailure('offline')));
    },
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [],
  );

  blocTest<BackupBloc, BackupState>(
    'nothing is saved over an account that already has data',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCheck(any())).thenAnswer((_) async => Right(
          AccountCheck(linked: false, latest: _meta(), hasLocalData: true)));
    },
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [BackupChoice(_meta())],
    verify: (_) {
      verifyNever(() => mockCreate(any()));
      verifyNever(() => mockLink(any()));
    },
  );

  blocTest<BackupBloc, BackupState>(
    'an empty account is linked and saved to',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCheck(any())).thenAnswer((_) async => const Right(
          AccountCheck(linked: false, hasLocalData: true)));
      when(() => mockCreate(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => mockList(any()))
          .thenAnswer((_) async => const Right([]));
    },
    act: (b) => b.add(const BackupAutoRequested()),
    verify: (_) {
      verify(() => mockLink(any())).called(1);
      verify(() => mockCreate(any())).called(1);
    },
  );

  blocTest<BackupBloc, BackupState>(
    'nothing is saved while the account cannot be checked',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCheck(any())).thenAnswer((_) async => const Left(BackupFailure('offline')));
    },
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [],
    verify: (_) => verifyNever(() => mockCreate(any())),
  );

  blocTest<BackupBloc, BackupState>(
    'keeping this phone links it before saving',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCreate(any()))
          .thenAnswer((_) async => const Right(true));
      when(() => mockList(any()))
          .thenAnswer((_) async => Right([_meta()]));
    },
    act: (b) => b.add(const BackupKeepPhoneRequested()),
    verify: (_) => verifyInOrder([
      () => mockLink(any()),
      () => mockCreate(any()),
    ]),
  );

  // ─── After signing in on a new phone ───

  blocTest<BackupBloc, BackupState>(
    'the newest backup comes back',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCheck(any())).thenAnswer((_) async => Right(
          AccountCheck(linked: false, latest: _meta(), hasLocalData: false)));
      when(() => mockRestore(any()))
          .thenAnswer((_) async => Right(_snapshot()));
    },
    act: (b) => b.add(const AccountRestoreRequested()),
    expect: () => [const BackupInProgress(), RestoreSuccess(_snapshot())],
    verify: (_) {
      final params = verify(() => mockRestore(captureAny())).captured.single
          as RestoreBackupParams;
      expect(params.backupId, _meta().id);
    },
  );

  blocTest<BackupBloc, BackupState>(
    'an account with nothing says so',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCheck(any())).thenAnswer((_) async => const Right(
          AccountCheck(linked: false, hasLocalData: false)));
    },
    act: (b) => b.add(const AccountRestoreRequested()),
    expect: () => [const BackupInProgress(), const AccountEmpty()],
  );

  blocTest<BackupBloc, BackupState>(
    'no connection is an error, not an empty account',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockGetUser(any()))
          .thenAnswer((_) async => const Right(_authUser));
      when(() => mockCheck(any())).thenAnswer((_) async => const Left(BackupFailure('offline')));
    },
    act: (b) => b.add(const AccountRestoreRequested()),
    expect: () => [const BackupInProgress(), const BackupError('offline')],
  );

  // 15 ─ BackupLoaded state carries correct lastBackupAt
  blocTest<BackupBloc, BackupState>(
    'BackupLoaded exposes lastBackupAt from throttle after list',
    build: () => _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink),
    setUp: () {
      when(() => mockList(any()))
          .thenAnswer((_) async => const Right([]));
      when(() => mockLog.lastBackupAt)
          .thenReturn(DateTime(2026, 6, 28, 8));
    },
    act: (b) => b.add(const BackupListRequested('user_001')),
    verify: (bloc) {
      final state = bloc.state as BackupLoaded;
      expect(state.lastBackupAt, DateTime(2026, 6, 28, 8));
    },
  );

  BackupBloc signedIn() {
    when(() => mockGetUser(any()))
        .thenAnswer((_) async => const Right(_authUser));
    return _makeBloc(
        create: mockCreate,
        restore: mockRestore,
        list: mockList,
        getUser: mockGetUser,
        log: mockLog,
        check: mockCheck,
        link: mockLink);
  }

  blocTest<BackupBloc, BackupState>(
    'the data of another account is never saved without asking',
    build: signedIn,
    setUp: () => when(() => mockCheck(any())).thenAnswer((_) async =>
        const Right(AccountCheck(
            linked: false, hasLocalData: true, fromOtherAccount: true))),
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => const [BackupOtherAccount()],
    verify: (_) {
      verifyNever(() => mockLink(any()));
      verifyNever(() => mockCreate(any()));
    },
  );

  blocTest<BackupBloc, BackupState>(
    'a sign-in that the cloud refuses is reported',
    build: signedIn,
    setUp: () => when(() => mockCreate(any()))
        .thenAnswer((_) async => const Left(AccessRefusedFailure())),
    act: (b) => b.add(const BackupAutoRequested()),
    expect: () => [BackupRefused(const AccessRefusedFailure().message)],
  );
}
