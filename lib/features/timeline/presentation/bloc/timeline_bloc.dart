import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../onboarding/domain/entities/user_profile.dart';
import '../../domain/entities/time_block.dart';
import '../../domain/usecases/timeline_usecases.dart';
import '../../../prayer/data/repositories/prayer_time_service.dart';
import '../../../prayer/domain/entities/prayer_times.dart';
import '../../../../core/services/widget_update_service.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────
abstract class TimelineEvent extends Equatable {
  const TimelineEvent();
  @override
  List<Object?> get props => [];
}

class TimelineLoadRequested extends TimelineEvent {
  final UserProfile profile;
  final DateTime date;
  const TimelineLoadRequested({required this.profile, required this.date});
  @override
  List<Object?> get props => [date];
}

/// Reads the day again without showing it as loading.
class TimelineRefreshRequested extends TimelineEvent {
  const TimelineRefreshRequested();
}

class TimelineGenerateRequested extends TimelineEvent {
  final UserProfile profile;
  final DateTime date;
  const TimelineGenerateRequested({required this.profile, required this.date});
  @override
  List<Object?> get props => [date];
}

class TimelineBlockCompleted extends TimelineEvent {
  final String blockId;
  const TimelineBlockCompleted(this.blockId);
  @override
  List<Object?> get props => [blockId];
}

class TimelineBlockSkipped extends TimelineEvent {
  final String blockId;
  const TimelineBlockSkipped(this.blockId);
  @override
  List<Object?> get props => [blockId];
}

class TimelineBlockReopened extends TimelineEvent {
  final String blockId;
  const TimelineBlockReopened(this.blockId);
  @override
  List<Object?> get props => [blockId];
}

class TimelineMorningIntentionSet extends TimelineEvent {
  final String text;
  const TimelineMorningIntentionSet(this.text);
  @override
  List<Object?> get props => [text];
}

class TimelineEveningReflectionSet extends TimelineEvent {
  final String text;
  const TimelineEveningReflectionSet(this.text);
  @override
  List<Object?> get props => [text];
}

class TimelineDateChanged extends TimelineEvent {
  final DateTime date;
  final UserProfile profile;
  const TimelineDateChanged({required this.date, required this.profile});
  @override
  List<Object?> get props => [date];
}

class TimelineTick extends TimelineEvent {
  const TimelineTick();
}

// ─── STATES ───────────────────────────────────────────────────────────────────
enum TimelineStatus { initial, loading, generating, loaded, error }

class TimelineState extends Equatable {
  final TimelineStatus status;
  final DateTime selectedDate;
  final DailyTimeline? timeline;
  final DailyPrayerTimes? prayerTimes;

  /// Fajr of the day after [selectedDate], for the hours after Isha.
  final PrayerTime? followingFajr;
  final String? errorMessage;
  final DateTime? lastRefreshed;

  const TimelineState({
    this.status = TimelineStatus.initial,
    required this.selectedDate,
    this.timeline,
    this.prayerTimes,
    this.followingFajr,
    this.errorMessage,
    this.lastRefreshed,
  });

  /// The next prayer after [now], or the following day's Fajr once Isha has
  /// come in.
  PrayerTime? nextPrayerAfter(DateTime now) {
    for (final prayer in prayerTimes?.ordered ?? const <PrayerTime>[]) {
      if (prayer.time.isAfter(now)) return prayer;
    }
    return followingFajr;
  }

  bool get hasTimeline => timeline != null;
  bool get isToday {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  TimelineState copyWith({
    TimelineStatus? status,
    DateTime? selectedDate,
    DailyTimeline? timeline,
    DailyPrayerTimes? prayerTimes,
    PrayerTime? followingFajr,
    String? errorMessage,
    DateTime? lastRefreshed,
  }) {
    return TimelineState(
      status: status ?? this.status,
      selectedDate: selectedDate ?? this.selectedDate,
      timeline: timeline ?? this.timeline,
      prayerTimes: prayerTimes ?? this.prayerTimes,
      followingFajr: followingFajr ?? this.followingFajr,
      errorMessage: errorMessage,
      lastRefreshed: lastRefreshed ?? this.lastRefreshed,
    );
  }

  @override
  List<Object?> get props =>
      [status, selectedDate, timeline, prayerTimes, followingFajr, errorMessage];
}

// ─── BLOC ─────────────────────────────────────────────────────────────────────
class TimelineBloc extends Bloc<TimelineEvent, TimelineState> {
  final GenerateAndSaveTimeline generateAndSaveTimeline;
  final GetTimeline getTimeline;
  final CompleteBlock completeBlock;
  final SkipBlock skipBlock;
  final ReopenBlock reopenBlock;
  final SetMorningIntention setMorningIntention;
  final SetEveningReflection setEveningReflection;
  final PrayerTimeService prayerTimeService;

  Timer? _tickTimer;

  TimelineBloc({
    required this.generateAndSaveTimeline,
    required this.getTimeline,
    required this.completeBlock,
    required this.skipBlock,
    required this.reopenBlock,
    required this.setMorningIntention,
    required this.setEveningReflection,
    required this.prayerTimeService,
  }) : super(TimelineState(selectedDate: DateTime.now())) {
    on<TimelineLoadRequested>(_onLoadRequested);
    on<TimelineGenerateRequested>(_onGenerateRequested);
    on<TimelineRefreshRequested>(_onRefreshRequested);
    on<TimelineBlockCompleted>(_onBlockCompleted);
    on<TimelineBlockSkipped>(_onBlockSkipped);
    on<TimelineBlockReopened>(_onBlockReopened);
    on<TimelineMorningIntentionSet>(_onMorningIntentionSet);
    on<TimelineEveningReflectionSet>(_onEveningReflectionSet);
    on<TimelineDateChanged>(_onDateChanged);
    on<TimelineTick>(_onTick);

    _tickTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => add(const TimelineTick()),
    );
  }

  DailyPrayerTimes? _prayerTimes(UserProfile profile, DateTime date) =>
      prayerTimeService
          .getPrayerTimes(profile: profile, date: date)
          .fold((_) => null, (times) => times);

  PrayerTime? _followingFajr(UserProfile profile, DateTime date) =>
      _prayerTimes(profile, DateTime(date.year, date.month, date.day + 1))
          ?.fajr;

  // ── LOAD ─────────────────────────────────────────────────────────────────────
  Future<void> _onLoadRequested(
      TimelineLoadRequested event, Emitter<TimelineState> emit) async {
    emit(state.copyWith(
      status: TimelineStatus.loading,
      selectedDate: event.date,
    ));

    // Always compute fresh prayer times (cheap, synchronous)
    final prayers = _prayerTimes(event.profile, event.date);
    final followingFajr = _followingFajr(event.profile, event.date);

    // Try to load cached timeline from Isar
    final result = await getTimeline(event.date);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TimelineStatus.error,
        errorMessage: failure.message,
        prayerTimes: prayers,
      )),
      (timeline) {
        if (timeline == null) {
          // No cached timeline — auto-generate
          add(TimelineGenerateRequested(
              profile: event.profile, date: event.date));
        } else {
          emit(state.copyWith(
            status: TimelineStatus.loaded,
            timeline: timeline,
            prayerTimes: prayers,
            followingFajr: followingFajr,
            lastRefreshed: DateTime.now(),
          ));
          WidgetUpdateService.update(
            timeline: timeline,
            prayerTimes: prayers,
            now: DateTime.now(),
          ).ignore();
        }
      },
    );
  }

  // ── REFRESH ──────────────────────────────────────────────────────────────────
  Future<void> _onRefreshRequested(
      TimelineRefreshRequested event, Emitter<TimelineState> emit) async {
    final result = await getTimeline(state.selectedDate);
    final timeline = result.fold((_) => null, (t) => t);
    if (timeline != null) emit(state.copyWith(timeline: timeline));
  }

  // ── GENERATE ─────────────────────────────────────────────────────────────────
  Future<void> _onGenerateRequested(
      TimelineGenerateRequested event, Emitter<TimelineState> emit) async {
    emit(state.copyWith(status: TimelineStatus.generating));

    final result = await generateAndSaveTimeline(
      GenerateTimelineParams(profile: event.profile, date: event.date),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: TimelineStatus.error,
        errorMessage: failure.message,
      )),
      (timeline) {
        final prayers = _prayerTimes(event.profile, event.date);

        emit(state.copyWith(
          status: TimelineStatus.loaded,
          timeline: timeline,
          prayerTimes: prayers,
          followingFajr: _followingFajr(event.profile, event.date),
          lastRefreshed: DateTime.now(),
        ));
        WidgetUpdateService.update(
          timeline: timeline,
          prayerTimes: prayers,
          now: DateTime.now(),
        ).ignore();
      },
    );
  }

  // ── ONE BLOCK ────────────────────────────────────────────────────────────────
  Future<void> _onBlockCompleted(
          TimelineBlockCompleted event, Emitter<TimelineState> emit) =>
      _change(event.blockId, completeBlock.call, emit);

  Future<void> _onBlockSkipped(
          TimelineBlockSkipped event, Emitter<TimelineState> emit) =>
      _change(event.blockId, skipBlock.call, emit);

  Future<void> _onBlockReopened(
          TimelineBlockReopened event, Emitter<TimelineState> emit) =>
      _change(event.blockId, reopenBlock.call, emit);

  Future<void> _change(
    String blockId,
    Future<Either<Failure, TimeBlock>> Function(CompleteBlockParams) save,
    Emitter<TimelineState> emit,
  ) async {
    final result =
        await save(CompleteBlockParams(blockId: blockId, date: state.selectedDate));
    result.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (updated) {
        final timeline = state.timeline;
        if (timeline == null) return;
        emit(state.copyWith(
          timeline: timeline.copyWith(blocks: [
            for (final b in timeline.blocks) b.id == blockId ? updated : b,
          ]),
        ));
      },
    );
  }

  // ── INTENTION / REFLECTION ───────────────────────────────────────────────────
  Future<void> _onMorningIntentionSet(
      TimelineMorningIntentionSet event, Emitter<TimelineState> emit) async {
    final result = await setMorningIntention(
      SetIntentionParams(date: state.selectedDate, text: event.text),
    );
    result.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (timeline) => emit(state.copyWith(timeline: timeline)),
    );
  }

  Future<void> _onEveningReflectionSet(
      TimelineEveningReflectionSet event, Emitter<TimelineState> emit) async {
    final result = await setEveningReflection(
      SetIntentionParams(date: state.selectedDate, text: event.text),
    );
    result.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (timeline) => emit(state.copyWith(timeline: timeline)),
    );
  }

  // ── DATE CHANGE ──────────────────────────────────────────────────────────────
  Future<void> _onDateChanged(
      TimelineDateChanged event, Emitter<TimelineState> emit) async {
    add(TimelineLoadRequested(profile: event.profile, date: event.date));
  }

  // ── TICK ─────────────────────────────────────────────────────────────────────
  void _onTick(TimelineTick event, Emitter<TimelineState> emit) {
    // Screens keep their own clock; this keeps the home screen widget current.
    if (state.timeline != null) {
      WidgetUpdateService.update(
        timeline: state.timeline,
        prayerTimes: state.prayerTimes,
        now: DateTime.now(),
      ).ignore();
    }
  }

  @override
  Future<void> close() {
    _tickTimer?.cancel();
    return super.close();
  }
}
