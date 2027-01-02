import 'package:flutter/material.dart';

import '../../../../core/services/prayer_notification_service.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/widgets/form_rows.dart';

/// Says so when the phone blocks the app's notifications, and leads to the
/// place to allow them. Looks again when the person comes back.
class PhoneRefusesNote extends StatefulWidget {
  final Future<bool> Function() allowed;
  final Future<void> Function() openSettings;

  const PhoneRefusesNote({
    super.key,
    this.allowed = PrayerNotificationService.allowed,
    this.openSettings = PrayerNotificationService.openPhoneSettings,
  });

  @override
  State<PhoneRefusesNote> createState() => _PhoneRefusesNoteState();
}

class _PhoneRefusesNoteState extends State<PhoneRefusesNote> {
  late final AppLifecycleListener _lifecycle;
  bool _refused = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _look);
    _look();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _look() async {
    final allowed = await widget.allowed();
    if (mounted && _refused == allowed) setState(() => _refused = !allowed);
  }

  @override
  Widget build(BuildContext context) => _refused
      ? LinkRow(
          title: context.l10n.notifRefused,
          note: context.l10n.notifRefusedSub,
          destructive: true,
          onTap: widget.openSettings,
        )
      : const SizedBox.shrink();
}
