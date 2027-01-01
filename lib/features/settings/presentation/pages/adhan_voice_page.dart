import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/services/adhan_choice.dart';
import '../../../../core/services/adhan_player.dart';
import '../../../../core/services/adhan_voice.dart';
import '../../../../core/services/own_adhan.dart';
import '../../../../shared/l10n/labels.dart';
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

  /// Null where the phone can't use a file of the person's own.
  OwnAdhanStore? _store;
  final _own = <OwnAdhanSlot, OwnAdhan>{};
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _loadOwn();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadOwn() async {
    if (!await OwnAdhanStore.isSupported()) return;
    final store = await AppDependencies.ownAdhanStore();
    final found = {
      for (final slot in OwnAdhanSlot.values) slot: await store.playable(slot),
    };
    if (!mounted) return;
    setState(() {
      _store = store;
      for (final MapEntry(:key, :value) in found.entries) {
        if (value != null) _own[key] = value;
      }
    });
  }

  Future<void> _pick(OwnAdhanSlot slot) async {
    if (_picking) return;
    _picking = true;
    try {
      await _player.stop();
      final picked = await _store!.pick(slot);
      if (picked == null || !mounted) return;
      final replaced = _own[slot];
      setState(() => _own[slot] = picked);
      if (slot == OwnAdhanSlot.daily) _choose(AdhanVoice.own);
      await _reschedule(replaced);
    } on UnusableAdhanFile {
      if (mounted) showNote(context, context.l10n.adhanOwnError);
    } finally {
      _picking = false;
    }
  }

  Future<void> _useBuiltInFajr() async {
    final replaced = _own[OwnAdhanSlot.fajr];
    if (replaced == null) return;
    await _player.stop();
    await _store!.clear(OwnAdhanSlot.fajr);
    if (mounted) setState(() => _own.remove(OwnAdhanSlot.fajr));
    await _reschedule(replaced);
  }

  /// The alerts are made again before the old file goes, so that none of them
  /// points at a missing sound.
  Future<void> _reschedule(OwnAdhan? replaced) async {
    await AppDependencies.refreshPrayerNotifications();
    if (replaced != null) await OwnAdhanStore.forget(replaced);
  }

  void _choose(AdhanVoice voice) =>
      context.read<SettingsBloc>().add(SettingsAdhanVoiceChanged(voice.id));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final daily = _own[OwnAdhanSlot.daily];
    final fajr = _own[OwnAdhanSlot.fajr];
    return ValueListenableBuilder(
      valueListenable: _player.playing,
      builder: (context, playing, _) => LoadedSettings(
        title: l.adhanVoice,
        builder: (context, s) {
          final chosen =
              AdhanChoice(AdhanVoice.byId(s.adhanVoice), ownDaily: daily).voice;
          return [
            RowGroup(
              title: l.adhanChoose,
              note: l.adhanVoiceSub,
              children: [
                if (_store != null)
                  _ownRow(
                    slot: OwnAdhanSlot.daily,
                    emptyNote: l.adhanOwnSub,
                    playing: playing,
                    selected: chosen == AdhanVoice.own,
                    onSelect: () => _choose(AdhanVoice.own),
                  ),
                if (daily != null)
                  LinkRow(
                    title: l.adhanOwnChange,
                    onTap: () => _pick(OwnAdhanSlot.daily),
                  ),
                for (final voice in AdhanVoice.values)
                  if (voice != AdhanVoice.own)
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
                              : _length(AdhanVoice.lengths[voice.sound!]!),
                      selected: voice == chosen,
                      onTap: () => _choose(voice),
                    ),
              ],
            ),
            if (chosen != AdhanVoice.phone)
              RowGroup(
                title: l.adhanFajr,
                note: l.adhanFajrSub,
                children: [
                  if (_store != null)
                    _ownRow(
                      slot: OwnAdhanSlot.fajr,
                      emptyNote: l.adhanFajrOwnSub,
                      playing: playing,
                      selected: fajr != null,
                      onSelect: () => _pick(OwnAdhanSlot.fajr),
                    ),
                  ChoiceRow(
                    leading: _listen(
                        AdhanVoice.fajrSound, l.adhanFajrBuiltIn, playing),
                    title: l.adhanFajrBuiltIn,
                    note: playing == AdhanVoice.fajrSound
                        ? l.adhanPlaying
                        : _length(AdhanVoice.lengths[AdhanVoice.fajrSound]!),
                    selected: fajr == null,
                    onTap: _useBuiltInFajr,
                  ),
                ],
              ),
            RowGroup(
              title: l.adhanCredits,
              note: _store == null
                  ? l.adhanCreditsBody
                  : '${l.adhanOwnNote}\n\n${l.adhanCreditsBody}',
              children: const [],
            ),
          ];
        },
      ),
    );
  }

  Widget _ownRow({
    required OwnAdhanSlot slot,
    required String emptyNote,
    required String? playing,
    required bool selected,
    required VoidCallback onSelect,
  }) {
    final l = context.l10n;
    final own = _own[slot];
    return ChoiceRow(
      leading: own == null
          ? IconButton.filledTonal(
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              tooltip: l.adhanOwnPick,
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _pick(slot),
            )
          : _listen(own.uri, own.name, playing),
      title: l.adhanOwn,
      note: own == null
          ? emptyNote
          : playing == own.uri
              ? l.adhanPlaying
              : '${own.name}\n${_length(own.seconds)}',
      selected: selected,
      onTap: own == null ? () => _pick(slot) : onSelect,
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

  String _length(int seconds) => context.digits(
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}');
}
