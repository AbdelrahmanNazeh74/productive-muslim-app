import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_muslim/core/services/push_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockMessaging extends Mock implements FirebaseMessaging {}

class _MockSettings extends Mock implements NotificationSettings {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _MockMessaging messaging;

  Future<PushService> service([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues(saved);
    return PushService(await SharedPreferences.getInstance(),
        messaging: messaging, createChannel: (_, __) async {});
  }

  setUp(() {
    messaging = _MockMessaging();
    when(() => messaging.setAutoInitEnabled(any())).thenAnswer((_) async {});
    when(() => messaging.deleteToken()).thenAnswer((_) async {});
    when(() => messaging.getToken()).thenAnswer((_) async => 'token');
    when(() => messaging.requestPermission())
        .thenAnswer((_) async => _MockSettings());
    when(() => messaging.subscribeToTopic(any())).thenAnswer((_) async {});
    when(() => messaging.unsubscribeFromTopic(any())).thenAnswer((_) async {});
  });

  test('subscribes to the language in use, once', () async {
    final push = await service();
    await push.apply(enabled: true, language: 'ar');
    await push.apply(enabled: true, language: 'ar');
    verify(() => messaging.subscribeToTopic('updates_ar')).called(1);
    verifyNever(() => messaging.unsubscribeFromTopic(any()));
  });

  test('a new language moves to the other topic', () async {
    final push = await service();
    await push.apply(enabled: true, language: 'ar');
    await push.apply(enabled: true, language: 'en');
    verify(() => messaging.subscribeToTopic('updates_en')).called(1);
    verify(() => messaging.unsubscribeFromTopic('updates_ar')).called(1);
  });

  test('turning it off deletes the token', () async {
    final push = await service();
    await push.apply(enabled: true, language: 'ar');
    await push.apply(enabled: false, language: 'ar');
    verify(() => messaging.setAutoInitEnabled(false)).called(1);
    verify(() => messaging.deleteToken()).called(1);
  });

  test('someone who never had it on is never registered', () async {
    final push = await service();
    await push.apply(enabled: false, language: 'ar');
    verifyNever(() => messaging.setAutoInitEnabled(any()));
    verifyNever(() => messaging.subscribeToTopic(any()));
  });

  test('a failure is tried again next time', () async {
    final push = await service();
    when(() => messaging.subscribeToTopic(any())).thenThrow(Exception('offline'));
    await push.apply(enabled: true, language: 'ar');
    when(() => messaging.subscribeToTopic(any())).thenAnswer((_) async {});
    await push.apply(enabled: true, language: 'ar');
    verify(() => messaging.subscribeToTopic('updates_ar')).called(2);
  });
}
