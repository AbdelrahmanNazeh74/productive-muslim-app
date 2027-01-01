import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/l10n/labels.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/form_rows.dart';
import '../../bloc/onboarding_bloc.dart';
import '../../widgets/onboarding_widgets.dart';

class Step4Fitness extends StatelessWidget {
  const Step4Fitness({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<OnboardingBloc>();
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) => OnboardingStep(
        title: l.obFitTitle,
        subtitle: l.obFitSub,
        children: [
          for (final a in FitnessConstants.activities)
            ChoiceRow(
              multiple: true,
              title: context.labelOf(a),
              selected: state.fitnessActivityIds.contains(a['id']),
              onTap: () =>
                  bloc.add(OnboardingFitnessActivityToggled(a['id']!)),
            ),
          if (state.hasGymActivities) ...[
            const SizedBox(height: 24),
            Text(l.fieldWorkDays, style: context.text.labelLarge),
            const SizedBox(height: 8),
            DayPicker(
              selected: state.gymDays,
              onToggle: (d) => bloc.add(OnboardingGymDayToggled(d)),
            ),
            const SizedBox(height: 12),
            SliderRow(
              title: l.obFitLength,
              label: context.duration,
              value: state.gymDurationMinutes,
              min: 30,
              max: 120,
              step: 15,
              onChanged: (v) => bloc.add(OnboardingGymDurationChanged(v)),
            ),
            RowGroup(
              title: l.obFitWhen,
              children: [
                for (final t in FitnessConstants.preferredTimes)
                  ChoiceRow(
                    title: context.labelOf(t),
                    selected: state.preferredGymTime == t['id'],
                    onTap: () =>
                        bloc.add(OnboardingPreferredGymTimeChanged(t['id']!)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
