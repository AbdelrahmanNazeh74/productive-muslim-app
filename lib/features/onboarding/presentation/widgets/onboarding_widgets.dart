import 'package:flutter/material.dart';

import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/page_frame.dart';
import '../../../../shared/widgets/prayer_arch.dart';

/// One question of the set-up: a headline, a line about why it is asked, and
/// the answers.
class OnboardingStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const OnboardingStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final side = pageSide(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(side, 16, side, 24),
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.text.displayMedium),
        ),
        const SizedBox(height: 6),
        Text(subtitle,
            style: context.text.bodyLarge
                .copyWith(color: context.colors.muted)),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }
}

/// The steps as a row of arches that fill one by one.
class OnboardingProgress extends StatelessWidget {
  final int step;
  final int total;
  final String label;

  const OnboardingProgress({
    super.key,
    required this.step,
    required this.total,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < total; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: PrayerArch(
                  level: i < step
                      ? 1
                      : i == step
                          ? 0.5
                          : 0,
                  width: 16,
                ),
              ),
          ],
        ),
      );
}
