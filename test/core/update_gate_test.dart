import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/core/constants/app_constants.dart';
import 'package:productive_muslim/core/services/update_gate.dart';
import 'package:productive_muslim/shared/widgets/update_required.dart';

import '../helpers/localized_app.dart';

class _Config extends Mock implements FirebaseRemoteConfig {}

void main() {
  late _Config config;
  var stored = '';
  String? online;

  setUpAll(() => registerFallbackValue(RemoteConfigSettings(
      fetchTimeout: Duration.zero, minimumFetchInterval: Duration.zero)));

  setUp(() {
    stored = '';
    online = null;
    config = _Config();
    when(() => config.setConfigSettings(any())).thenAnswer((_) async {});
    when(() => config.getString('min_version_android'))
        .thenAnswer((_) => stored);
    when(config.fetchAndActivate).thenAnswer((_) async {
      if (online == null) throw Exception('no network');
      stored = online!;
      return true;
    });
  });

  Future<bool> closed(String version) async {
    final gate = UpdateGate(config: config, version: version);
    await gate.check();
    return gate.closed.value;
  }

  test('an older version closes, the named one and newer ones run', () async {
    online = '1.2.10';
    expect(await closed('1.2.9'), isTrue);
    expect(await closed('1.2.10'), isFalse);
    expect(await closed('1.3.0'), isFalse);
    expect(await closed('2.0.0'), isFalse);
  });

  test('being offline is no way around it, and no reason to close', () async {
    expect(await closed('1.0.0'), isFalse);
    stored = '1.0.1';
    expect(await closed('1.0.0'), isTrue);
  });

  test('it opens again when the parameter is taken back', () async {
    stored = '9.0.0';
    online = '';
    expect(await closed('1.0.0'), isFalse);
  });

  test('a value that is not a version closes nothing', () async {
    for (final value in ['', 'abc', '2', '2.0', '-1.0.0', '9.9.9.9', 'v9.0.0']) {
      online = value;
      expect(await closed('1.0.0'), isFalse, reason: value);
    }
  });

  test('the version in the code is the one in pubspec.yaml', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line, contains(' ${AppConstants.appVersion}+'));
  });

  testWidgets('the app goes behind the update page and comes back',
      (tester) async {
    final closed = ValueNotifier(false);
    await tester.pumpWidget(localizedApp(
        home: UpdateRequired(closed: closed, child: const Text('the app'))));
    expect(find.text('the app'), findsOneWidget);
    closed.value = true;
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsNothing);
    expect(find.byType(ElevatedButton), findsOneWidget);
    closed.value = false;
    await tester.pumpAndSettle();
    expect(find.text('the app'), findsOneWidget);
  });
}
