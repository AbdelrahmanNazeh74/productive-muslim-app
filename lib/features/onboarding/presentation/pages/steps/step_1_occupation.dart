import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/l10n/labels.dart';
import '../../../../../shared/widgets/form_rows.dart';
import '../../bloc/onboarding_bloc.dart';
import '../../widgets/onboarding_widgets.dart';

class Step1Occupation extends StatelessWidget {
  const Step1Occupation({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OnboardingBloc, OnboardingState>(
        builder: (context, state) => OnboardingStep(
          title: context.l10n.obWorkTitle,
          subtitle: context.l10n.obWorkSub,
          children: [
            for (final o in OccupationConstants.occupations)
              ChoiceRow(
                title: context.labelOf(o),
                selected: state.occupationId == o['id'],
                onTap: () => context
                    .read<OnboardingBloc>()
                    .add(OnboardingOccupationSelected(
                      occupationId: o['id'] as String,
                      // Saved in English; the screen picks its own language.
                      occupationLabel: o['label'] as String,
                      occupationType: o['type'] as String,
                    )),
              ),
          ],
        ),
      );
}
