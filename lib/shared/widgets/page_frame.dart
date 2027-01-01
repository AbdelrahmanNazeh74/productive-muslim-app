import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Side padding that keeps the text column at a readable width on tablets.
double pageSide(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return width > 720 ? (width - 672) / 2 : 24;
}

/// A tab page: a tinted band that runs behind the status bar with the one
/// thing that matters, then the details on the page ground.
class TintedPage extends StatelessWidget {
  final Color tint;

  /// Words on [tint]; the page's own ink when left out.
  final Color? onTint;

  /// Small line above the headline, such as a date.
  final String eyebrow;
  final Widget? trailing;
  final String headline;

  /// Sits inside the band, under the headline.
  final Widget? headerChild;
  final List<Widget> children;

  const TintedPage({
    super.key,
    required this.tint,
    required this.eyebrow,
    required this.headline,
    required this.children,
    this.onTint,
    this.trailing,
    this.headerChild,
  });

  @override
  Widget build(BuildContext context) {
    final side = pageSide(context);
    final ink = onTint ?? context.colors.ink;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: tint.computeLuminance() > 0.4
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ColoredBox(
                color: tint,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                      side, MediaQuery.paddingOf(context).top + 8, side, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(eyebrow,
                                  style: context.text.labelLarge
                                      .copyWith(color: ink)),
                            ),
                            if (trailing != null)
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.sizeOf(context).width * 0.5),
                                child: trailing,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Semantics(
                        header: true,
                        child: Text(headline,
                            style: context.text.displayMedium
                                .copyWith(color: ink)),
                      ),
                      if (headerChild != null) ...[
                        const SizedBox(height: 20),
                        headerChild!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 24, side, 40),
              sliver: SliverList.list(children: children),
            ),
          ],
        ),
      ),
    );
  }
}

/// A heading inside a page, with an optional action at the end of the line.
class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionTitle(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.headlineMedium),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

/// One of a few choices, drawn as joined pills.
class ChoicePills<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  const ChoicePills({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          Semantics(
            button: true,
            selected: value == selected,
            inMutuallyExclusiveGroup: true,
            child: Material(
              color: value == selected ? c.primary : c.soft,
              borderRadius: BorderRadius.circular(AppRadius.md),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(value),
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minHeight: 48, minWidth: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Text(
                      label(value),
                      style: context.text.labelLarge.copyWith(
                          color: value == selected ? c.onPrimary : c.ink),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
