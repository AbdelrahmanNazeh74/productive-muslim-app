import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../shared/l10n/labels.dart';
import '../../../../../shared/widgets/form_rows.dart';
import '../../bloc/onboarding_bloc.dart';
import '../../widgets/onboarding_widgets.dart';

class Step5Sleep extends StatelessWidget {
  const Step5Sleep({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<OnboardingBloc>();
    String wake(int offset) => offset == 0
        ? l.obAtFajr
        : context.digits(offset < 0
            ? l.obBeforeFajr('${-offset}')
            : l.obAfterFajr('$offset'));
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) => OnboardingStep(
        title: l.obSleepTitle,
        subtitle: l.obSleepSub,
        children: [
          SliderRow(
            title: l.sleepANight,
            label: context.hours,
            value: state.targetSleepHours,
            min: 5,
            max: 10,
            onChanged: (v) => bloc.add(OnboardingTargetSleepHoursChanged(v)),
          ),
          SliderRow(
            title: l.obWake,
            label: wake,
            value: state.wakeUpOffsetFromFajrMinutes,
            min: -45,
            max: 30,
            step: 15,
            onChanged: (v) => bloc.add(OnboardingFajrOffsetChanged(v)),
          ),
          SliderRow(
            title: l.quranADay,
            label: context.pages,
            note: context.khatm(state.dailyQuranPagesGoal),
            value: state.dailyQuranPagesGoal,
            min: 0,
            max: 20,
            onChanged: (v) => bloc.add(OnboardingQuranGoalChanged(v)),
          ),
          if (state.gender == 'female') ...[
            const SizedBox(height: 16),
            SwitchRow(
              title: l.obCycle,
              note: l.obCycleSub,
              value: state.cycleAwareStreaks,
              onChanged: (v) => bloc.add(OnboardingCycleAwareToggled(v)),
            ),
          ],
        ],
      ),
    );
  }
}
