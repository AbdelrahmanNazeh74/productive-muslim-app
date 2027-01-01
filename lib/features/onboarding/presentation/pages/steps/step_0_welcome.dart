import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../shared/l10n/labels.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/page_frame.dart';
import '../../bloc/onboarding_bloc.dart';
import '../../widgets/onboarding_widgets.dart';

class Step0Welcome extends StatefulWidget {
  const Step0Welcome({super.key});

  @override
  State<Step0Welcome> createState() => _Step0WelcomeState();
}

class _Step0WelcomeState extends State<Step0Welcome> {
  late final _name = TextEditingController(
      text: context.read<OnboardingBloc>().state.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<OnboardingBloc>();
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) => OnboardingStep(
        title: l.obWelcome,
        subtitle: l.obWelcomeSub,
        children: [
          Text(l.obYourName, style: context.text.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            maxLength: 40,
            onChanged: (v) => bloc.add(OnboardingNameChanged(v)),
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            style: context.text.bodyLarge,
            decoration:
                InputDecoration(hintText: l.obNameHint, counterText: ''),
          ),
          const SizedBox(height: 24),
          Text(l.obIAm, style: context.text.labelLarge),
          const SizedBox(height: 8),
          ChoicePills(
            values: const ['male', 'female'],
            selected: state.gender,
            label: (g) => g == 'male' ? l.male : l.female,
            onChanged: (g) => bloc.add(OnboardingGenderChanged(g)),
          ),
          if (state.gender == 'female') ...[
            const SizedBox(height: 12),
            Text(l.obCycleNote, style: context.text.bodyMedium),
          ],
        ],
      ),
    );
  }
}
