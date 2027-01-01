import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../shared/l10n/labels.dart';
import '../../../../../shared/theme/app_theme.dart';
import '../../../../../shared/widgets/city_picker.dart';
import '../../../../../shared/widgets/form_rows.dart';
import '../../bloc/onboarding_bloc.dart';
import '../../widgets/onboarding_widgets.dart';

class Step3PrayerSettings extends StatelessWidget {
  const Step3PrayerSettings({super.key});

  Future<void> _chooseCity(BuildContext context) async {
    final bloc = context.read<OnboardingBloc>();
    final city = await showCityPicker(context);
    if (city == null) return;
    bloc.add(OnboardingLocationReceived(
      latitude: city.latitude,
      longitude: city.longitude,
      city: city.name,
      timezone: DateTime.now().timeZoneName,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<OnboardingBloc>();
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) {
        final locating = state.status == OnboardingStatus.locationLoading;
        return OnboardingStep(
          title: l.obPlaceTitle,
          subtitle: l.obPlaceSub,
          children: [
            if (state.hasLocationPermission)
              LinkRow(
                title: context.cityName(state.city),
                note: l.obChange,
                onTap: () => _chooseCity(context),
              )
            else ...[
              OutlinedButton.icon(
                onPressed: locating
                    ? null
                    : () => bloc.add(const OnboardingLocationRequested()),
                icon: const Icon(Icons.my_location, size: 20),
                label: Text(locating ? l.obLocating : l.obUseLocation),
              ),
              LinkRow(
                  title: l.obOrCity, onTap: () => _chooseCity(context)),
            ],
            RowGroup(
              title: l.prepareTime,
              note: l.prepareTimeSub,
              children: [
                SliderRow(
                  title: l.prepareTime,
                  label: context.minutes,
                  value: state.prayerBufferMinutes,
                  min: 0,
                  max: 30,
                  step: 5,
                  onChanged: (v) => bloc.add(OnboardingPrayerBufferChanged(v)),
                ),
              ],
            ),
            RowGroup(
              title: l.asrTime,
              children: [
                for (final m in MadhabConstants.madhhabs)
                  ChoiceRow(
                    title: context.labelOf(m),
                    note: context.labelOf(m, 'description'),
                    selected: state.madhab == m['id'],
                    onTap: () => bloc.add(OnboardingMadhabChanged(m['id']!)),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  key: ValueKey(state.calculationMethod),
                  tilePadding: EdgeInsets.zero,
                  title: Text(l.calcMethod, style: context.text.titleMedium),
                  subtitle: Text(
                    context.labelOf(PrayerCalculationMethods.methods.firstWhere(
                      (m) => m['id'] == state.calculationMethod,
                      orElse: () => PrayerCalculationMethods.methods.first,
                    )),
                    style: context.text.bodyMedium,
                  ),
                  children: [
                    for (final m in PrayerCalculationMethods.methods)
                      ChoiceRow(
                        title: context.labelOf(m),
                        note: context.labelOf(m, 'region'),
                        selected: state.calculationMethod == m['id'],
                        onTap: () => bloc.add(
                            OnboardingCalculationMethodChanged(m['id']!)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
