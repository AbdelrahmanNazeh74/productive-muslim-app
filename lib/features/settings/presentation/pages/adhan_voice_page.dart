import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/adhan_player.dart';
import '../../../../core/services/adhan_voice.dart';
import '../../../../shared/l10n/labels.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/form_rows.dart';
import '../bloc/settings_bloc.dart';
import '../widgets/loaded_settings.dart';

/// Hear each voice, then pick the one that calls the prayers.
class AdhanVoicePage extends StatefulWidget {
  const AdhanVoicePage({super.key});

  @override
  State<AdhanVoicePage> createState() => _AdhanVoicePageState();
}

class _AdhanVoicePageState extends State<AdhanVoicePage> {
  final _player = AdhanPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<SettingsBloc>();
    return ValueListenableBuilder(
      valueListenable: _player.playing,
      builder: (context, playing, _) => LoadedSettings(
        title: l.adhanVoice,
        builder: (context, s) {
          final chosen = AdhanVoice.byId(s.adhanVoice);
          return [
            RowGroup(
              title: l.adhanChoose,
              note: l.adhanVoiceSub,
              children: [
                for (final voice in AdhanVoice.values)
                  ChoiceRow(
                    leading: voice.sound == null
                        ? const SizedBox(width: 48)
                        : _listen(voice.sound!, context.adhanVoice(voice),
                            playing),
                    title: context.adhanVoice(voice),
                    note: voice.sound == null
                        ? l.adhanPhoneSub
                        : playing == voice.sound
                            ? l.adhanPlaying
                            : _length(context, voice.sound!),
                    selected: voice == chosen,
                    onTap: () => bloc.add(SettingsAdhanVoiceChanged(voice.id)),
                  ),
              ],
            ),
            if (chosen != AdhanVoice.phone)
              RowGroup(
                title: l.adhanFajr,
                note: l.adhanFajrSub,
                children: [
                  Row(
                    children: [
                      _listen(
                          AdhanVoice.fajrSound, l.notifChannelFajr, playing),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          playing == AdhanVoice.fajrSound
                              ? l.adhanPlaying
                              : _length(context, AdhanVoice.fajrSound),
                          style: context.text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            RowGroup(
              title: l.adhanCredits,
              note: l.adhanCreditsBody,
              children: const [],
            ),
          ];
        },
      ),
    );
  }

  Widget _listen(String sound, String name, String? playing) {
    final l = context.l10n;
    final on = playing == sound;
    return IconButton.filledTonal(
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      tooltip: '${on ? l.adhanStop : l.adhanPlay}: $name',
      icon: Icon(on ? Icons.stop_rounded : Icons.play_arrow_rounded),
      onPressed: () => _player.toggle(sound),
    );
  }

  String _length(BuildContext context, String sound) {
    final d = AdhanVoice.lengths[sound]!;
    return context.digits(
        '${d ~/ 60}:${(d % 60).toString().padLeft(2, '0')}');
  }
}
