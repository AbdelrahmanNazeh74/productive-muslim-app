import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:productive_muslim/features/settings/data/services/settings_service.dart';
import 'package:productive_muslim/features/settings/domain/usecases/settings_usecases.dart';
import 'package:productive_muslim/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:productive_muslim/features/settings/presentation/pages/adhan_voice_page.dart';
import 'package:productive_muslim/features/settings/presentation/pages/notifications_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_app.dart';

const _channel = MethodChannel('productive_muslim/adhan_player');

void main() {
  late List<MethodCall> calls;
  late SettingsService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = SettingsService();
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      return null;
    });
  });

  Future<void> open(WidgetTester tester, Widget page,
      {Locale locale = const Locale('en'), double text = 1}) async {
    useScreen(tester, const Size(360, 800));
    final repository = SettingsRepositoryImpl(service);
    await tester.pumpWidget(BlocProvider(
      create: (_) => SettingsBloc(
        loadSettings: LoadSettings(repository),
        saveSettings: SaveSettings(repository),
        resetSettings: ResetSettings(repository),
      )..add(const SettingsLoadRequested()),
      child: localizedApp(
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: page,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('a voice can be heard without choosing it', (tester) async {
    await open(tester, const AdhanVoicePage());

    await tester.tap(find.byTooltip('Listen: Aaqib Azeez'));
    await tester.pumpAndSettle();
    expect(calls.single.method, 'play');
    expect(calls.single.arguments, 'adhan_aaqib');
    expect(find.text('Playing now'), findsOneWidget);
    expect((await service.load()).adhanVoice, 'khalaf_1');

    await tester.tap(find.byTooltip('Stop: Aaqib Azeez'));
    await tester.pumpAndSettle();
    expect(calls.last.method, 'stop');
    expect(find.text('Playing now'), findsNothing);
  });

  testWidgets('the button turns back when the recording ends', (tester) async {
    await open(tester, const AdhanVoicePage());
    await tester.tap(find.byTooltip('Listen: Asim Javed'));
    await tester.pumpAndSettle();

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        _channel.name,
        const StandardMethodCodec()
            .encodeMethodCall(const MethodCall('stopped')),
        (_) {});
    await tester.pumpAndSettle();
    expect(find.text('Playing now'), findsNothing);
  });

  testWidgets('choosing a voice saves it', (tester) async {
    await open(tester, const AdhanVoicePage());
    await tester.tap(find.text('Aaqib Azeez'));
    await tester.pumpAndSettle();
    expect((await service.load()).adhanVoice, 'aaqib');
    expect(calls, isEmpty);
  });

  testWidgets('leaving the page stops the recording', (tester) async {
    await open(tester, const AdhanVoicePage());
    await tester.tap(find.byTooltip('Listen: Aaqib Azeez'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    expect(calls.last.method, 'stop');
  });

  testWidgets('the row that leads here is a button of its own', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, const NotificationsPage());
    await tester.scrollUntilVisible(find.text('Adhan voice'), 100);
    expect(
        tester.getSemantics(find.text('Adhan voice')),
        isSemantics(
            label: 'Adhan voice\nAhmed Khalaf', isButton: true,
            hasTapAction: true));
    handle.dispose();
  });

  testWidgets('it fits in Arabic with large text', (tester) async {
    await open(tester, const AdhanVoicePage(),
        locale: const Locale('ar'), text: 1.6);
    expect(tester.takeException(), isNull);
    expect(find.text('عاقب عزيز'), findsOneWidget);
  });

  testWidgets('Notifications leads to it, on Android only', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await open(tester, const NotificationsPage());
    final onPhone = find.text('Adhan voice').evaluate().length;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(const SizedBox());
    await open(tester, const NotificationsPage());
    final onAndroid = find.text('Adhan voice').evaluate().length;
    await tester.scrollUntilVisible(find.text('Adhan voice'), 100);
    await tester.tap(find.text('Adhan voice'));
    await tester.pumpAndSettle();
    final opened = find.byType(AdhanVoicePage).evaluate().length;
    debugDefaultTargetPlatformOverride = null;
    expect([onPhone, onAndroid, opened], [0, 1, 1]);
  });
}
