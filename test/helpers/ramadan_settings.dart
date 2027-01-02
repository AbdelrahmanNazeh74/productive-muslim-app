import 'package:productive_muslim/features/ramadan/domain/entities/ramadan_entities.dart';

/// Ramadan settings as someone who prays Tarawih would have them.
RamadanProfile ramadanSettings() => RamadanProfile(
      id: 1,
      suhoorWakeMinutesBeforeFajr: 45,
      suhoorDurationMinutes: 30,
      hasIftarGathering: false,
      iftarDurationMinutes: 30,
      praysTarawih: true,
      tarawihDurationMinutes: 75,
      praysWitr: true,
      hasReducedWorkHours: false,
      reducedWorkEndHour: 14,
      reducedWorkEndMinute: 0,
      nightSleepHours: 4,
      daySleepMinutes: 90,
      ramadanQuranPagesGoal: 20,
      hasLaylatAlQadrMode: true,
      createdAt: DateTime(2027),
      updatedAt: DateTime(2027),
    );
