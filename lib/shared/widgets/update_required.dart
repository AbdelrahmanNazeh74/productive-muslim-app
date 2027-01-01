import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../l10n/labels.dart';
import '../theme/app_theme.dart';

/// Shows [child], or the way to the new version once [closed] is true.
class UpdateRequired extends StatelessWidget {
  final ValueListenable<bool> closed;
  final Widget child;
  const UpdateRequired({super.key, required this.closed, required this.child});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: closed,
        builder: (_, closed, child) => closed ? const _UpdatePage() : child!,
        child: child,
      );
}

class _UpdatePage extends StatefulWidget {
  const _UpdatePage();

  @override
  State<_UpdatePage> createState() => _UpdatePageState();
}

class _UpdatePageState extends State<_UpdatePage> {
  bool _failed = false;

  Future<void> _open() async {
    var opened = false;
    try {
      // The address is part of the app. One sent from outside could lead
      // people to a harmful app.
      opened = await launchUrl(Uri.parse(AppConstants.downloadPage),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (mounted) setState(() => _failed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.updateTitle,
                      textAlign: TextAlign.center, style: text.headlineMedium),
                  const SizedBox(height: 12),
                  Text(l.updateBody,
                      textAlign: TextAlign.center, style: text.bodyLarge),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                        onPressed: _open, child: Text(l.updateButton)),
                  ),
                  if (_failed) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(l.updateFailed,
                          style: text.bodyMedium
                              .copyWith(color: context.colors.error)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
