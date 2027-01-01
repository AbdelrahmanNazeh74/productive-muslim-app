import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/sky/sky_look.dart';
import '../../../../shared/sky/sky_painter.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../../../ramadan/domain/usecases/hijri_converter.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../domain/entities/auth_user.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_widgets.dart';

/// Sign in, or carry on as a guest, under the sky of this hour.
class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  Future<void> _enter(BuildContext context, AuthUser user) async {
    final result = await AppDependencies.getUserProfile(const NoParams());
    if (!context.mounted) return;
    final profile = result.fold((_) => null, (p) => p);
    if (profile?.isOnboardingComplete == true) {
      if (!_isTheirs(user)) return _askToStartFresh(context, user);
      context.go(AppRouter.home, extra: profile);
    } else {
      context.go(user.isAnonymous ? AppRouter.onboarding : AppRouter.restore);
    }
  }

  /// Data that was saved to an account opens for that account only.
  bool _isTheirs(AuthUser user) => user.isAnonymous
      ? !AppDependencies.backupLog.hasOwner
      : !AppDependencies.backupLog.isLinkedToAnother(user.id);

  Future<void> _askToStartFresh(BuildContext context, AuthUser user) async {
    final l = context.l10n;
    final auth = context.read<AuthBloc>();
    final settings = context.read<SettingsBloc>();
    final fresh = await confirmAction(
      context,
      title: l.lockedDataTitle,
      body: l.lockedDataBody,
      action: l.lockedDataStart,
      destructive: true,
    );
    if (!fresh) {
      auth.add(const AuthSignOutRequested());
      return;
    }
    await AppDependencies.startFresh();
    settings.add(const SettingsLoadRequested());
    if (!context.mounted) return;
    context.go(user.isAnonymous ? AppRouter.onboarding : AppRouter.restore);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    final arabic = l.localeName == 'ar';
    final now = DateTime.now();
    final look = SkyLook.at(now, SkyTimes.typical(now));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: look.prefersDarkInk
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) _enter(context, state.user);
        },
        builder: (context, state) {
          final busy = state is AuthLoading;
          return Scaffold(
            body: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: CustomPaint(
                            painter: SkyPainter(
                              look: look,
                              sun: look.night > 0.3 ? -1 : 0.5,
                              showPath: false,
                              marks: const [],
                              moonDay:
                                  const HijriConverter().toHijri(now).day,
                              ground: context.colors.ground,
                              labelStyle: text.labelSmall,
                            ),
                            child: SafeArea(
                              bottom: false,
                              child: Padding(
                                // Room under the words for the sun and city.
                                padding: const EdgeInsets.fromLTRB(
                                    32, 8, 20, 220),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // In the other language's own words, so
                                    // that its readers can find it.
                                    Align(
                                      alignment: AlignmentDirectional.topEnd,
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                            foregroundColor: look.ink),
                                        onPressed: () => context
                                            .read<SettingsBloc>()
                                            .add(SettingsLanguageChanged(
                                                arabic ? 'en' : 'ar')),
                                        child: Text(
                                            arabic ? 'English' : 'العربية'),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Productive Muslim',
                                        style: text.displayMedium
                                            .copyWith(color: look.ink)),
                                    const SizedBox(height: 8),
                                    Text(l.authIntro,
                                        style: text.bodyLarge
                                            .copyWith(color: look.ink)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (state is AuthError) ...[
                                  Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      l.authFailed,
                                      style: text.bodyMedium.copyWith(
                                          color: context.colors.error),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                GoogleSignInButton(
                                  isLoading: busy,
                                  onTap: () => context
                                      .read<AuthBloc>()
                                      .add(const AuthSignInRequested()),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => context
                                          .read<AuthBloc>()
                                          .add(const AuthGuestRequested()),
                                  child: Text(l.continueAsGuest),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l.authGuestNote,
                                  style: text.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
