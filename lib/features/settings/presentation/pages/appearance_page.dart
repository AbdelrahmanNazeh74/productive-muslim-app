import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../ramadan/domain/usecases/hijri_converter.dart';
import '../bloc/settings_bloc.dart';
import '../widgets/loaded_settings.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<SettingsBloc>();
    return LoadedSettings(
      title: l.appearanceTitle,
      builder: (context, s) => [
        RowGroup(
          title: l.theme,
          children: [
            for (final (mode, label) in [
              ('system', l.themeSystem),
              ('light', l.themeLight),
              ('dark', l.themeDark),
            ])
              ChoiceRow(
                title: label,
                selected: s.themeMode == mode,
                onTap: () => bloc.add(SettingsThemeModeChanged(mode)),
              ),
          ],
        ),
        RowGroup(
          title: l.language,
          children: [
            // Each language in its own words, so it can be found from the
            // other one.
            for (final (code, label) in const [
              ('en', 'English'),
              ('ar', 'العربية'),
            ])
              ChoiceRow(
                title: label,
                selected: s.language == code,
                onTap: () => bloc.add(SettingsLanguageChanged(code)),
              ),
          ],
        ),
        RowGroup(
          title: l.dateTime,
          children: [
            SwitchRow(
              title: l.showHijri,
              note: l.showHijriSub,
              value: s.showHijriDate,
              onChanged: (v) => bloc.add(SettingsHijriDisplayToggled(v)),
            ),
            SliderRow(
              title: l.hijriAdjust,
              label: (days) => [
                l.hijriBack2,
                l.hijriBack1,
                l.hijriSame,
                l.hijriAhead1,
                l.hijriAhead2,
              ][days + 2],
              note: l.hijriAdjustSub(context.hijriDate(
                  const HijriConverter().toHijri(DateTime.now()))),
              value: s.hijriAdjustment,
              min: -2,
              max: 2,
              onChanged: (v) => bloc.add(SettingsHijriAdjusted(v)),
            ),
            SwitchRow(
              title: l.use24h,
              note: l.use24hSub,
              value: s.show24HourTime,
              onChanged: (v) => bloc.add(Settings24HourToggled(v)),
            ),
          ],
        ),
      ],
    );
  }
}
