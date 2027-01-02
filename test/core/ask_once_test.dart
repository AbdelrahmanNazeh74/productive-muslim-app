import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/core/services/prayer_notification_service.dart';
import 'package:productive_muslim/features/settings/presentation/widgets/phone_refuses_note.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/localized_app.dart';

void main() {
  test('the phone is asked for permission only once', () async {
    SharedPreferences.setMockInitialValues({});
    var asked = 0;
    for (var i = 0; i < 3; i++) {
      await PrayerNotificationService.askOnce(() async => asked++);
    }
    expect(asked, 1);
  });

  testWidgets('a refusal is shown until the person allows notifications',
      (tester) async {
    var allowed = false;
    var opened = 0;
    await tester.pumpWidget(localizedApp(
      locale: const Locale('en'),
      home: Material(
        child: PhoneRefusesNote(
          allowed: () async => allowed,
          openSettings: () async => opened++,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications are off on this phone'));
    expect(opened, 1);

    allowed = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Notifications are off on this phone'), findsNothing);
  });
}
