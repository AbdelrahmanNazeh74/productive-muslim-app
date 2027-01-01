import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../domain/quran_choices.dart';
import '../../domain/quran_marks.dart';
import '../cubit/marks_cubit.dart';
import 'quran_labels.dart';

/// What each colour of the page fonts stands for, by day and by night. The
/// colours are the fonts' own.
enum TajweedRule {
  necessary(Color(0xFFB50000), Color(0xFFE30000)),
  obligatory(Color(0xFFF40000), Color(0xFFFF5E8E)),
  permissible(Color(0xFFFF7B00), Color(0xFFFF8E3B)),
  normal(Color(0xFFCE9E00), Color(0xFFFFC1E0)),
  ghunnah(Color(0xFF09B000), Color(0xFF26B55D)),
  heavy(Color(0xFF3F48E6), Color(0xFF3C84D5)),
  qalqalah(Color(0xFF2FADFF), Color(0xFF00DEFF)),
  silent(Color(0xFFA5A5A5), Color(0xFF9D9999));

  const TajweedRule(this.day, this.night);
  final Color day;
  final Color night;

  String name(AppLocalizations l) => switch (this) {
        necessary => l.tajNecessary,
        obligatory => l.tajObligatory,
        permissible => l.tajPermissible,
        normal => l.tajNormal,
        ghunnah => l.tajGhunnah,
        heavy => l.tajHeavy,
        qalqalah => l.tajQalqalah,
        silent => l.tajSilent,
      };
}

class OptionsSheet extends StatelessWidget {
  const OptionsSheet({super.key});

  static Future<void> show(BuildContext context) {
    final marks = context.read<MarksCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) =>
          BlocProvider.value(value: marks, child: const OptionsSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final marks = context.read<MarksCubit>();
    final night = Theme.of(context).brightness == Brightness.dark;
    return FractionallySizedBox(
      heightFactor: 0.8,
      child: BlocBuilder<MarksCubit, QuranMarks>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Semantics(
              header: true,
              child: Text(l.quranOptions, style: context.text.headlineMedium),
            ),
            SwitchRow(
              title: l.quranTajweed,
              note: l.quranTajweedSub,
              value: state.tajweed,
              onChanged: marks.showTajweed,
            ),
            if (state.tajweed) ...[
              const SizedBox(height: 14),
              for (final rule in TajweedRule.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: night ? rule.night : rule.day,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child:
                            Text(rule.name(l), style: context.text.bodyLarge),
                      ),
                    ],
                  ),
                ),
            ],
            RowGroup(
              title: l.quranReciter,
              note: l.quranReciterSub,
              children: [
                for (final reciter in Reciter.values)
                  ChoiceRow(
                    title: context.reciterName(reciter),
                    selected: state.reciter == reciter,
                    onTap: () => marks.chooseReciter(reciter),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l.quranSources, style: context.text.bodyMedium),
          ],
        ),
      ),
    );
  }
}
