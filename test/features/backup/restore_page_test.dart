import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:productive_muslim/features/backup/presentation/pages/restore_page.dart';

import '../../helpers/localized_app.dart';

class _Bloc extends MockBloc<BackupEvent, BackupState> implements BackupBloc {}

void main() {
  testWidgets('a failure offers another try before the questions',
      (tester) async {
    final bloc = _Bloc();
    when(() => bloc.state).thenReturn(const BackupError('offline'));
    await tester.pumpWidget(localizedApp(
      home: BlocProvider<BackupBloc>.value(
          value: bloc, child: const RestorePage()),
    ));
    verify(() => bloc.add(const AccountRestoreRequested())).called(1);
    expect(find.text('Set up from the start'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    verify(() => bloc.add(const AccountRestoreRequested())).called(1);
  });
}
