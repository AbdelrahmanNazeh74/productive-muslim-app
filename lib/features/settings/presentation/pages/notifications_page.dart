import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/adhan_player.dart';
import '../../../../core/services/adhan_voice.dart';
import '../../../../core/services/prayer_notification_planner.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../domain/entities/app_settings.dart';
import '../bloc/settings_bloc.dart';
import '../widgets/loaded_settings.dart';
import '../widgets/phone_refuses_note.dart';
import 'adhan_voice_page.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<SettingsBloc>();
    return LoadedSettings(
      title: l.notificationsTitle,
      builder: (context, s) => [
        const PhoneRefusesNote(),
        RowGroup(
          title: l.notifPrayers,
          note: l.notifPrayersSub,
          children: [
            for (final prayer in PrayerName.values)
              SwitchRow(
                title: context.prayer(prayer),
                value: s.prayerNotificationEnabled(prayer.name),
                onChanged: (v) => bloc.add(SettingsPrayerNotificationToggled(
                    prayer: prayer.name, enabled: v)),
              ),
            if (AdhanPlayer.isSupported)
              LinkRow(
                title: l.adhanVoice,
                note: context.adhanVoice(AdhanVoice.byId(s.adhanVoice)),
                onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const AdhanVoicePage())),
              ),
          ],
        ),
        RowGroup(
          title: l.notifReminders,
          children: [
            SwitchRow(
              title: l.notifQuran,
              note: l.notifQuranSub,
              value: s.quranReminder,
              onChanged: (v) => bloc.add(SettingsQuranReminderToggled(v)),
            ),
            SwitchRow(
              title: l.notifHabits,
              note: l.notifHabitsSub(context.time(DateTime(
                  2026, 1, 1, PrayerNotificationPlanner.habitReminderHour))),
              value: s.habitReminders,
              onChanged: (v) => bloc.add(SettingsHabitReminderToggled(v)),
            ),
          ],
        ),
        RowGroup(
          title: l.notifUpdates,
          children: [
            SwitchRow(
              title: l.notifUpdates,
              note: l.notifUpdatesSub,
              value: s.appUpdates,
              onChanged: (v) => bloc.add(SettingsAppUpdatesToggled(v)),
            ),
          ],
        ),
        RowGroup(
          title: l.quietHours,
          children: [
            SwitchRow(
              title: l.quietHours,
              note: l.quietHoursSub,
              value: s.quietHoursEnabled,
              onChanged: (v) => bloc.add(SettingsQuietHoursToggled(v)),
            ),
            if (s.quietHoursEnabled) ...[
              TimeRow(
                title: l.quietFrom,
                hour: s.quietHoursStartHour,
                minute: s.quietHoursStartMinute,
                onChanged: (t) => bloc.add(_window(s, start: t)),
              ),
              TimeRow(
                title: l.quietTo,
                hour: s.quietHoursEndHour,
                minute: s.quietHoursEndMinute,
                onChanged: (t) => bloc.add(_window(s, end: t)),
              ),
            ],
          ],
        ),
      ],
    );
  }

  SettingsQuietHoursChanged _window(AppSettings s,
          {TimeOfDay? start, TimeOfDay? end}) =>
      SettingsQuietHoursChanged(
        startHour: start?.hour ?? s.quietHoursStartHour,
        startMinute: start?.minute ?? s.quietHoursStartMinute,
        endHour: end?.hour ?? s.quietHoursEndHour,
        endMinute: end?.minute ?? s.quietHoursEndMinute,
      );
}
