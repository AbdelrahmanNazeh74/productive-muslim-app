import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../widgets/save_profile.dart';

class ProfileEditPage extends StatefulWidget {
  final UserProfile? profile;
  const ProfileEditPage({super.key, this.profile});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile?.name ?? '');
  late String _occupationId = widget.profile?.occupationId ?? 'other';
  late TimeOfDay _start = TimeOfDay(
      hour: widget.profile?.workStartHour ?? 9,
      minute: widget.profile?.workStartMinute ?? 0);
  late TimeOfDay _end = TimeOfDay(
      hour: widget.profile?.workEndHour ?? 17,
      minute: widget.profile?.workEndMinute ?? 0);
  late final _days = {...?widget.profile?.workDays};
  late int _pages = widget.profile?.dailyQuranPagesGoal ?? 2;
  late int _sleep = widget.profile?.targetSleepHours ?? 7;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _hoursValid =>
      _end.hour * 60 + _end.minute > _start.hour * 60 + _start.minute;

  Future<void> _save() async {
    final profile = widget.profile;
    if (!_form.currentState!.validate() || !_hoursValid || profile == null) {
      return;
    }
    // A saved occupation from an older version may not be in the list.
    final occupation = OccupationConstants.occupations
        .where((o) => o['id'] == _occupationId)
        .firstOrNull;
    setState(() => _saving = true);
    final saved = await saveProfileAndClose(
      context,
      profile.copyWith(
        name: _name.text.trim(),
        occupationId: _occupationId,
        occupationLabel: occupation?['label'] as String?,
        occupationType: occupation?['type'] as String?,
        workStartHour: _start.hour,
        workStartMinute: _start.minute,
        workEndHour: _end.hour,
        workEndMinute: _end.minute,
        workDays: _days.toList()..sort(),
        dailyQuranPagesGoal: _pages,
        targetSleepHours: _sleep,
      ),
    );
    if (!saved && mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Form(
      key: _form,
      child: RowsPage(
        title: l.profileTitle,
        footer:
            BusyButton(label: l.buttonSave, busy: _saving, onPressed: _save),
        children: [
          Text(l.fieldName, style: context.text.labelLarge),
          const SizedBox(height: 8),
          TextFormField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            style: context.text.bodyLarge,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? l.nameRequired : null,
            decoration:
                InputDecoration(hintText: l.obNameHint, counterText: ''),
          ),
          RowGroup(
            title: l.fieldWork,
            children: [
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: OccupationConstants.occupations
                        .any((o) => o['id'] == _occupationId)
                    ? _occupationId
                    : null,
                isExpanded: true,
                style: context.text.bodyLarge,
                dropdownColor: context.colors.surface,
                items: [
                  for (final o in OccupationConstants.occupations)
                    DropdownMenuItem(
                      value: o['id'] as String,
                      child: Text(context.labelOf(o)),
                    ),
                ],
                onChanged: (id) => setState(() => _occupationId = id!),
              ),
              const SizedBox(height: 8),
              TimeRow(
                title: l.fieldWorkStart,
                hour: _start.hour,
                minute: _start.minute,
                onChanged: (t) => setState(() => _start = t),
              ),
              TimeRow(
                title: l.fieldWorkEnd,
                hour: _end.hour,
                minute: _end.minute,
                onChanged: (t) => setState(() => _end = t),
              ),
              if (!_hoursValid)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l.obEndAfterStart,
                      style: context.text.bodyMedium
                          .copyWith(color: context.colors.error)),
                ),
              const SizedBox(height: 16),
              DayPicker(
                selected: _days,
                onToggle: (d) => setState(
                    () => _days.contains(d) ? _days.remove(d) : _days.add(d)),
              ),
            ],
          ),
          RowGroup(
            title: l.fieldGoals,
            children: [
              SliderRow(
                title: l.quranADay,
                label: context.pages,
                note: context.khatm(_pages),
                value: _pages,
                min: 0,
                max: 20,
                onChanged: (v) => setState(() => _pages = v),
              ),
              SliderRow(
                title: l.sleepANight,
                label: context.hours,
                value: _sleep,
                min: 5,
                max: 10,
                onChanged: (v) => setState(() => _sleep = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.saveRebuilds, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
