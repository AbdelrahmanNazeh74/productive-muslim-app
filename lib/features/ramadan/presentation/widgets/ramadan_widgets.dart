import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../domain/usecases/hijri_converter.dart';
import '../bloc/ramadan_bloc.dart';

/// Offers Ramadan mode when the month is here, and a way out once it is on.
class RamadanModeToggleCard extends StatelessWidget {
  final UserProfile profile;
  final bool isRamadanMode;
  final ValueChanged<bool> onToggle;

  const RamadanModeToggleCard({
    super.key,
    required this.profile,
    required this.isRamadanMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final inRamadan =
        const HijriConverter().toHijri(DateTime.now()).isRamadan;
    if (!isRamadanMode && !inRamadan) return const SizedBox.shrink();

    final l = context.l10n;
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isRamadanMode ? l.ramadanMode : l.ramadanMubarak,
                    style: context.text.titleMedium),
                Text(
                  isRamadanMode ? l.ramadanOnBody : l.ramadanOfferBody,
                  style: context.text.bodyMedium.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () =>
                isRamadanMode ? _confirmDisable(context) : onToggle(true),
            child: Text(
                isRamadanMode ? l.disableRamadanMode : l.enableRamadanMode),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDisable(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.l10n.ramadanOffTitle),
        content: Text(dialog.l10n.ramadanOffBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(dialog.l10n.buttonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(dialog.l10n.disableRamadanMode),
          ),
        ],
      ),
    );
    if (confirmed == true) onToggle(false);
  }
}

/// How long is left of the fast, shown while fasting in Ramadan mode.
class IftarMiniCountdown extends StatelessWidget {
  const IftarMiniCountdown({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RamadanBloc, RamadanState>(
      builder: (context, state) {
        final times = state.dayContext?.times;
        final now = DateTime.now();
        if (!state.isRamadanMode || times == null || !times.isFasting(now)) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(context.l10n.timeToIftar,
                    style: context.text.bodyLarge),
              ),
              Text(
                context.duration(times.timeUntilIftar(now).inMinutes),
                style: context.text.titleMedium
                    .copyWith(color: context.colors.accentText),
              ),
            ],
          ),
        );
      },
    );
  }
}
