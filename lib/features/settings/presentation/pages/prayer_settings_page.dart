import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/city_picker.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../widgets/save_profile.dart';

class PrayerSettingsPage extends StatefulWidget {
  final UserProfile? profile;
  const PrayerSettingsPage({super.key, this.profile});

  @override
  State<PrayerSettingsPage> createState() => _PrayerSettingsPageState();
}

class _PrayerSettingsPageState extends State<PrayerSettingsPage> {
  late String _method = widget.profile?.calculationMethod ?? 'Egyptian';
  late String _madhab = widget.profile?.madhab ?? 'shafi';
  late int _prepare = widget.profile?.prayerBufferMinutes ?? 10;
  CityChoice? _city;
  bool _saving = false;

  Future<void> _save() async {
    final profile = widget.profile;
    if (profile == null) return;
    setState(() => _saving = true);
    final saved = await saveProfileAndClose(
      context,
      profile.copyWith(
        calculationMethod: _method,
        madhab: _madhab,
        prayerBufferMinutes: _prepare,
        city: _city?.name,
        latitude: _city?.latitude,
        longitude: _city?.longitude,
      ),
    );
    if (!saved && mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return RowsPage(
      title: l.setPrayerTitle,
      footer: BusyButton(label: l.buttonSave, busy: _saving, onPressed: _save),
      children: [
        LinkRow(
          title: context.cityName(_city?.name ?? widget.profile?.city ?? ''),
          note: l.obChooseCity,
          onTap: () async {
            final city = await showCityPicker(context);
            if (city != null && mounted) setState(() => _city = city);
          },
        ),
        RowGroup(
          title: l.prepareTime,
          note: l.prepareTimeSub,
          children: [
            SliderRow(
              title: l.prepareTime,
              label: context.minutes,
              value: _prepare,
              min: 0,
              max: 30,
              step: 5,
              onChanged: (v) => setState(() => _prepare = v),
            ),
          ],
        ),
        RowGroup(
          title: l.asrTime,
          children: [
            for (final madhab in MadhabConstants.madhhabs)
              ChoiceRow(
                title: context.labelOf(madhab),
                note: context.labelOf(madhab, 'description'),
                selected: _madhab == madhab['id'],
                onTap: () => setState(() => _madhab = madhab['id']!),
              ),
          ],
        ),
        RowGroup(
          title: l.calcMethod,
          note: l.calcMethodSub,
          children: [
            for (final method in PrayerCalculationMethods.methods)
              ChoiceRow(
                title: context.labelOf(method),
                note: context.labelOf(method, 'region'),
                selected: _method == method['id'],
                onTap: () => setState(() => _method = method['id']!),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l.saveRebuilds, style: context.text.bodyMedium),
      ],
    );
  }
}
