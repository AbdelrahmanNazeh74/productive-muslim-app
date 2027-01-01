import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/l10n/labels.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../timeline/presentation/widgets/timeline_widgets.dart';
import '../../domain/entities/app_settings.dart';
import '../bloc/settings_bloc.dart';

/// A settings page that waits for the saved settings.
class LoadedSettings extends StatelessWidget {
  final String title;
  final List<Widget> Function(BuildContext, AppSettings) builder;

  const LoadedSettings({super.key, required this.title, required this.builder});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) => RowsPage(
          title: title,
          children: switch (state) {
            SettingsLoaded(:final settings) => builder(context, settings),
            SettingsError() => [
                TimelineMessage(
                  title: context.l10n.setLoadError,
                  body: context.l10n.errorTryAgainBody,
                  action: context.l10n.buttonRetry,
                  onAction: () => context
                      .read<SettingsBloc>()
                      .add(const SettingsLoadRequested()),
                ),
              ],
            _ => const [TimelineSkeleton()],
          },
        ),
      );
}
