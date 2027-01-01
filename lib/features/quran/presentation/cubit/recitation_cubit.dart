import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/mushaf.dart';
import '../../domain/quran_choices.dart';

class RecitationState extends Equatable {
  /// The ayah being read, or null when nothing plays.
  final int? ayah;
  final bool isPlaying;
  final bool isLoading;

  /// The ayahs are read over and over.
  final bool isRepeating;

  /// The last attempt stopped, most likely for want of internet.
  final bool hasFailed;

  const RecitationState({
    this.ayah,
    this.isPlaying = false,
    this.isLoading = false,
    this.isRepeating = false,
    this.hasFailed = false,
  });

  bool get isOn => ayah != null;

  RecitationState _with({
    int? ayah,
    bool? isPlaying,
    bool? isLoading,
    bool? isRepeating,
  }) =>
      RecitationState(
        ayah: ayah ?? this.ayah,
        isPlaying: isPlaying ?? this.isPlaying,
        isLoading: isLoading ?? this.isLoading,
        isRepeating: isRepeating ?? this.isRepeating,
      );

  @override
  List<Object?> get props =>
      [ayah, isPlaying, isLoading, isRepeating, hasFailed];
}

/// Plays ayahs one after the other, straight from everyayah.com.
class RecitationCubit extends Cubit<RecitationState> {
  final AudioPlayer Function() _newPlayer;
  AudioPlayer? _player;
  final _listening = <StreamSubscription<Object?>>[];

  /// The ayah each recording in the queue belongs to.
  var _queue = <int>[];

  RecitationCubit({AudioPlayer Function()? player})
      : _newPlayer = player ?? AudioPlayer.new,
        super(const RecitationState());

  /// A surah read from its first ayah opens with the basmala, except the two
  /// where it is the first ayah or is not said.
  static List<(int ayah, int surah, int number)> queueFor(
      Mushaf mushaf, AyahRange range) {
    final queue = <(int, int, int)>[];
    for (var i = range.first; i <= range.last; i++) {
      final surah = mushaf.surahOf(i).number, number = mushaf.numberInSurah(i);
      if (number == 1 && surah != 1 && surah != 9) queue.add((i, 1, 1));
      queue.add((i, surah, number));
    }
    return queue;
  }

  Future<void> play(Mushaf mushaf, AyahRange range, Reciter reciter) async {
    final queue = queueFor(mushaf, range);
    _queue = [for (final (ayah, _, _) in queue) ayah];
    emit(state._with(ayah: range.first, isPlaying: true, isLoading: true));
    final player = _player ??= _start();
    try {
      await player.setLoopMode(state.isRepeating ? LoopMode.all : LoopMode.off);
      await player.setAudioSources([
        for (final (_, surah, number) in queue)
          AudioSource.uri(reciter.recording(surah, number)),
      ]);
      // It ends with the recitation, so it is not waited for.
      unawaited(player.play());
    } on PlayerInterruptedException {
      // Another choice was made while this one was loading.
    } catch (_) {
      await _fail();
    }
  }

  AudioPlayer _start() {
    final player = _newPlayer();
    _listening.addAll([
      player.currentIndexStream.listen((index) {
        if (index != null && index < _queue.length && state.isOn) {
          emit(state._with(ayah: _queue[index]));
        }
      }),
      player.playerStateStream.listen((now) {
        if (!state.isOn) return;
        if (now.processingState == ProcessingState.completed) {
          stop();
          return;
        }
        if (now.processingState == ProcessingState.idle) return;
        emit(state._with(
          isPlaying: now.playing,
          isLoading: now.processingState == ProcessingState.loading ||
              now.processingState == ProcessingState.buffering,
        ));
      }),
      player.errorStream.listen((_) => _fail()),
    ]);
    return player;
  }

  Future<void> _fail() async {
    if (isClosed || !state.isOn) return;
    emit(RecitationState(isRepeating: state.isRepeating, hasFailed: true));
    await _player?.stop();
  }

  void toggle() {
    final player = _player;
    if (player == null || !state.isOn) return;
    unawaited(state.isPlaying ? player.pause() : player.play());
  }

  /// To the ayah after or before, over the basmala that opens a surah.
  Future<void> move(int step) async {
    final at = _queue.indexOf(state.ayah ?? -1);
    if (at < 0) return;
    final to = _queue.indexWhere((ayah) => ayah == _queue[at] + step);
    if (to >= 0) await _player?.seek(Duration.zero, index: to);
  }

  Future<void> repeat(bool on) async {
    emit(state._with(isRepeating: on));
    await _player?.setLoopMode(on ? LoopMode.all : LoopMode.off);
  }

  Future<void> stop() async {
    emit(RecitationState(isRepeating: state.isRepeating));
    await _player?.stop();
  }

  @override
  Future<void> close() async {
    for (final listening in _listening) {
      await listening.cancel();
    }
    await _player?.dispose();
    return super.close();
  }
}
