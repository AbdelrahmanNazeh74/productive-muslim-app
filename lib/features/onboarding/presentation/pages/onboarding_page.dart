import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../habits/domain/usecases/habit_usecases.dart';
import '../bloc/onboarding_bloc.dart';
import '../widgets/onboarding_widgets.dart';
import 'steps/step_0_welcome.dart';
import 'steps/step_1_occupation.dart';
import 'steps/step_2_work_schedule.dart';
import 'steps/step_3_prayer_settings.dart';
import 'steps/step_4_fitness.dart';
import 'steps/step_5_sleep.dart';

/// Six short questions, then the first day is built.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _steps = [
    Step0Welcome(),
    Step1Occupation(),
    Step2WorkSchedule(),
    Step3PrayerSettings(),
    Step4Fitness(),
    Step5Sleep(),
  ];

  late int _shown = context.read<OnboardingBloc>().state.currentStep;
  bool _forward = true;

  void _back() =>
      context.read<OnboardingBloc>().add(const OnboardingPreviousStep());

  void _next() {
    FocusScope.of(context).unfocus();
    context.read<OnboardingBloc>().add(const OnboardingNextStep());
  }

  Future<void> _finish() async {
    final result = await AppDependencies.getUserProfile(const NoParams());
    final profile = result.fold((_) => null, (p) => p);
    if (profile != null) {
      // So that the first visit to Habits is not empty.
      await AppDependencies.seedDefaultHabits(
          SeedDefaultHabitsParams.of(profile));
    }
    if (!mounted) return;
    context.go(AppRouter.home, extra: profile);
  }

  String? _problem(BuildContext context, OnboardingState state) {
    final l = context.l10n;
    return switch (state.status) {
      OnboardingStatus.stepInvalid => switch (state.currentStep) {
          0 => l.obErrName,
          1 => l.obErrWork,
          2 => l.obErrHours,
          _ => l.obErrPlace,
        },
      OnboardingStatus.failure =>
        state.currentStep == 3 ? l.obErrLocation : l.saveFailed,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final side = pageSide(context);
    const total = OnboardingBloc.totalSteps;
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listenWhen: (before, after) =>
          before.currentStep != after.currentStep ||
          before.status != after.status,
      listener: (context, state) {
        if (state.currentStep != _shown) {
          setState(() {
            _forward = state.currentStep > _shown;
            _shown = state.currentStep;
          });
        }
        if (state.status == OnboardingStatus.success) _finish();
      },
      builder: (context, state) {
        final step = state.currentStep;
        final problem = _problem(context, state);
        final still = MediaQuery.disableAnimationsOf(context);
        return PopScope(
          // The system back button goes to the question before.
          canPop: step == 0,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) _back();
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 88,
                          child: step == 0
                              ? null
                              : Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: BackButton(onPressed: _back),
                                ),
                        ),
                        Expanded(
                          child: Center(
                            child: OnboardingProgress(
                              step: step,
                              total: total,
                              label: context.digits(
                                  l.obStep('${step + 1}', '$total')),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 88,
                          // Workouts are the only question with no answer
                          // needed; the last step already has good defaults.
                          child: step == 4
                              ? TextButton(
                                  onPressed: _next,
                                  child: Text(l.buttonSkip),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: still
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) {
                        final ltr =
                            Directionality.of(context) == TextDirection.ltr;
                        final from = _forward == ltr ? 0.08 : -0.08;
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: Offset(from, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                          key: ValueKey(_shown), child: _steps[_shown]),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 12, side, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (problem != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                problem,
                                style: context.text.bodyMedium
                                    .copyWith(color: context.colors.error),
                              ),
                            ),
                          ),
                        BusyButton(
                          label:
                              step == total - 1 ? l.obFinish : l.buttonContinue,
                          busy: state.status == OnboardingStatus.submitting,
                          onPressed: _next,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
