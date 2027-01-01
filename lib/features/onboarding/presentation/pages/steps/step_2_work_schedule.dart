import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../shared/l10n/labels.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/form_rows.dart';
import '../../bloc/onboarding_bloc.dart';
import '../../widgets/onboarding_widgets.dart';

class Step2WorkSchedule extends StatelessWidget {
  const Step2WorkSchedule({super.key});

  // 0 is Monday.
  static const _monToFri = {0, 1, 2, 3, 4};
  static const _sunToThu = {6, 0, 1, 2, 3};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<OnboardingBloc>();

    void choose(List<int> current, Set<int> wanted) {
      for (var day = 0; day < 7; day++) {
        if (current.contains(day) != wanted.contains(day)) {
          bloc.add(OnboardingWorkDayToggled(day));
        }
      }
    }

    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) {
        final minutes = state.workEndHour * 60 +
            state.workEndMinute -
            state.workStartHour * 60 -
            state.workStartMinute;
        return OnboardingStep(
          title: switch (state.occupationType) {
            'student' => l.obHoursStudy,
            'home' => l.obHoursHome,
            _ => l.obHoursWork,
          },
          subtitle: l.obHoursSub,
          children: [
            TimeRow(
              title: l.fieldWorkStart,
              hour: state.workStartHour,
              minute: state.workStartMinute,
              onChanged: (t) =>
                  bloc.add(OnboardingWorkStartTimeChanged(t.hour, t.minute)),
            ),
            TimeRow(
              title: l.fieldWorkEnd,
              hour: state.workEndHour,
              minute: state.workEndMinute,
              onChanged: (t) =>
                  bloc.add(OnboardingWorkEndTimeChanged(t.hour, t.minute)),
            ),
            const SizedBox(height: 8),
            Text(
              minutes > 0 ? context.duration(minutes) : l.obEndAfterStart,
              style: context.text.bodyMedium.copyWith(
                  color: minutes > 0 ? null : context.colors.error),
            ),
            const SizedBox(height: 24),
            Text(l.fieldWorkDays, style: context.text.labelLarge),
            const SizedBox(height: 8),
            DayPicker(
              selected: state.workDays,
              onToggle: (d) => bloc.add(OnboardingWorkDayToggled(d)),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => choose(state.workDays, _sunToThu),
                  child: Text(l.obSunThu),
                ),
                TextButton(
                  onPressed: () => choose(state.workDays, _monToFri),
                  child: Text(l.obMonFri),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
