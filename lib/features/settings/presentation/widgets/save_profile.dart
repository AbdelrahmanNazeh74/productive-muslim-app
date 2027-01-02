import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../../timeline/presentation/bloc/timeline_bloc.dart';

/// Saves [profile], builds today again from it and closes the page. Returns
/// false when it could not be saved.
Future<bool> saveProfileAndClose(
    BuildContext context, UserProfile profile) async {
  final result = await AppDependencies.updateUserProfile(profile);
  final saved = result.fold((_) => null, (p) => p);
  if (saved == null) {
    if (context.mounted) showNote(context, context.l10n.saveFailed);
    return false;
  }
  await AppDependencies.forgetDaysAhead();
  unawaited(AppDependencies.refreshPrayerNotifications());
  if (context.mounted) {
    context.read<TimelineBloc>().add(
        TimelineGenerateRequested(profile: saved, date: DateTime.now()));
    Navigator.of(context).pop();
  }
  return true;
}
