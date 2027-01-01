import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../bloc/backup_bloc.dart';

/// After signing in on a phone that has not been set up: brings back what the
/// account holds, or goes on to the questions when it holds nothing.
class RestorePage extends StatefulWidget {
  const RestorePage({super.key});

  @override
  State<RestorePage> createState() => _RestorePageState();
}

class _RestorePageState extends State<RestorePage> {
  @override
  void initState() {
    super.initState();
    _look();
  }

  void _look() =>
      context.read<BackupBloc>().add(const AccountRestoreRequested());

  Future<void> _goHome() async {
    final result = await AppDependencies.getUserProfile(const NoParams());
    if (!mounted) return;
    final profile = result.fold((_) => null, (p) => p);
    if (profile?.isOnboardingComplete == true) {
      context.go(AppRouter.home, extra: profile);
    } else {
      context.go(AppRouter.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    return BlocConsumer<BackupBloc, BackupState>(
      listener: (context, state) {
        if (state is RestoreSuccess) _goHome();
        if (state is AccountEmpty) context.go(AppRouter.onboarding);
      },
      builder: (context, state) {
        final failed = state is BackupError;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: failed
                          ? [
                              Text(l.restoreFailedTitle,
                                  textAlign: TextAlign.center,
                                  style: text.headlineMedium),
                              const SizedBox(height: 8),
                              Text(l.restoreFailedBody,
                                  textAlign: TextAlign.center,
                                  style: text.bodyLarge),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                    onPressed: _look,
                                    child: Text(l.buttonRetry)),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () =>
                                    context.go(AppRouter.onboarding),
                                child: Text(l.restoreSkip),
                              ),
                            ]
                          : [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 24),
                              Text(l.restoreLooking,
                                  textAlign: TextAlign.center,
                                  style: text.bodyLarge),
                            ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
