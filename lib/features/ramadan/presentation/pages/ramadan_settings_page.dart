import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../domain/entities/ramadan_entities.dart';
import '../bloc/ramadan_bloc.dart';

class RamadanSettingsPage extends StatefulWidget {
  final UserProfile profile;
  const RamadanSettingsPage({super.key, required this.profile});

  @override
  State<RamadanSettingsPage> createState() => _RamadanSettingsPageState();
}

class _RamadanSettingsPageState extends State<RamadanSettingsPage> {
  RamadanProfile? _draft;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<RamadanBloc>();
    _draft = bloc.state.ramadanProfile;
    // Opened before the Ramadan tab ever was: read what is saved first.
    if (_draft == null) bloc.add(RamadanInitialised(widget.profile));
  }

  void _set(RamadanProfile next) => setState(() => _draft = next);

  void _save() {
    final bloc = context.read<RamadanBloc>();
    bloc.add(RamadanProfileUpdated(
        _draft!.copyWith(updatedAt: DateTime.now())));
    if (bloc.state.isRamadanMode) {
      bloc.add(RamadanTimelineRequested(
          date: DateTime.now(), userProfile: widget.profile));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = _draft;
    return BlocListener<RamadanBloc, RamadanState>(
      listenWhen: (_, state) => _draft == null && state.ramadanProfile != null,
      listener: (_, state) => _set(state.ramadanProfile!),
      child: RowsPage(
        title: l.ramSettings,
        footer: BusyButton(
            label: l.buttonSave, onPressed: d == null ? null : _save),
        children: d == null ? const [] : _rows(context, d),
      ),
    );
  }

  List<Widget> _rows(BuildContext context, RamadanProfile d) {
    final l = context.l10n;
    return [
      RowGroup(
        title: l.suhoor,
        children: [
          SliderRow(
            title: l.ramWakeBefore,
            label: context.minutes,
            value: d.suhoorWakeMinutesBeforeFajr,
            min: 20,
            max: 90,
            step: 5,
            onChanged: (v) => _set(d.copyWith(suhoorWakeMinutesBeforeFajr: v)),
          ),
          SliderRow(
            title: l.ramMealLength,
            label: context.minutes,
            value: d.suhoorDurationMinutes,
            min: 15,
            max: 45,
            step: 5,
            onChanged: (v) => _set(d.copyWith(suhoorDurationMinutes: v)),
          ),
        ],
      ),
      RowGroup(
        title: l.iftar,
        children: [
          SwitchRow(
            title: l.ramGathering,
            note: l.ramGatheringSub,
            value: d.hasIftarGathering,
            onChanged: (v) => _set(d.copyWith(hasIftarGathering: v)),
          ),
          SliderRow(
            title: l.ramMealLength,
            label: context.minutes,
            value: d.iftarDurationMinutes,
            min: 20,
            max: 90,
            step: 5,
            onChanged: (v) => _set(d.copyWith(iftarDurationMinutes: v)),
          ),
        ],
      ),
      RowGroup(
        title: l.tarawih,
        children: [
          SwitchRow(
            title: l.ramPrayTarawih,
            value: d.praysTarawih,
            onChanged: (v) => _set(d.copyWith(praysTarawih: v)),
          ),
          if (d.praysTarawih) ...[
            SwitchRow(
              title: l.ramWitr,
              value: d.praysWitr,
              onChanged: (v) => _set(d.copyWith(praysWitr: v)),
            ),
            SwitchRow(
              title: l.ramQadr,
              note: l.ramQadrSub,
              value: d.hasLaylatAlQadrMode,
              onChanged: (v) => _set(d.copyWith(hasLaylatAlQadrMode: v)),
            ),
            SliderRow(
              title: l.ramLength,
              label: context.duration,
              value: d.tarawihDurationMinutes,
              min: 30,
              max: 120,
              step: 15,
              onChanged: (v) => _set(d.copyWith(tarawihDurationMinutes: v)),
            ),
          ],
        ],
      ),
      RowGroup(
        title: l.blockWork,
        children: [
          SwitchRow(
            title: l.ramShortWork,
            value: d.hasReducedWorkHours,
            onChanged: (v) => _set(d.copyWith(hasReducedWorkHours: v)),
          ),
          if (d.hasReducedWorkHours)
            TimeRow(
              title: l.ramWorkEnds,
              hour: d.reducedWorkEndHour,
              minute: d.reducedWorkEndMinute,
              onChanged: (t) => _set(d.copyWith(
                  reducedWorkEndHour: t.hour, reducedWorkEndMinute: t.minute)),
            ),
        ],
      ),
      RowGroup(
        title: l.ramSleep,
        children: [
          SliderRow(
            title: l.ramNight,
            label: context.hours,
            value: d.nightSleepHours,
            min: 2,
            max: 6,
            onChanged: (v) => _set(d.copyWith(nightSleepHours: v)),
          ),
          SliderRow(
            title: l.ramNap,
            label: context.minutes,
            value: d.daySleepMinutes,
            min: 30,
            max: 120,
            step: 10,
            onChanged: (v) => _set(d.copyWith(daySleepMinutes: v)),
          ),
        ],
      ),
      RowGroup(
        title: l.blockQuran,
        children: [
          SliderRow(
            title: l.quranADay,
            label: context.pages,
            note: context.khatm(d.ramadanQuranPagesGoal),
            value: d.ramadanQuranPagesGoal,
            min: 5,
            max: 60,
            step: 5,
            onChanged: (v) => _set(d.copyWith(ramadanQuranPagesGoal: v)),
          ),
        ],
      ),
    ];
  }
}
