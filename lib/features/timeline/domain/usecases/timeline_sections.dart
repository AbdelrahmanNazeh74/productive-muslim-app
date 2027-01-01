import '../../../prayer/domain/entities/prayer_times.dart';
import '../entities/time_block.dart';

/// A run of consecutive blocks shown under one heading.
class TimelineSection {
  /// The prayer that opens the section, or null for the time before Fajr.
  final PrayerName? prayer;
  final List<TimeBlock> blocks;

  const TimelineSection({required this.prayer, required this.blocks});

  String get label => switch (prayer) {
        null => 'Pre-Dawn',
        PrayerName.fajr => 'Fajr & Morning',
        PrayerName.dhuhr => 'Dhuhr & Midday',
        PrayerName.asr => 'Asr & Afternoon',
        PrayerName.maghrib => 'Maghrib & Evening',
        PrayerName.isha => 'Isha & Night',
      };
}

/// Splits a day into sections, a new one starting at each prayer (or at its
/// preparation block). Every block appears exactly once, in time order.
List<TimelineSection> splitIntoSections(List<TimeBlock> blocks) {
  final sorted = List.of(blocks)
    ..sort((a, b) => a.startTime.compareTo(b.startTime));

  final sections = <TimelineSection>[];
  PrayerName? current;
  for (final block in sorted) {
    final opensPrayer = block.type == TimeBlockType.prayer ||
        block.type == TimeBlockType.prayerBuffer;
    if (opensPrayer && block.linkedPrayer != null) {
      current = block.linkedPrayer;
    }
    if (sections.isEmpty || sections.last.prayer != current) {
      sections.add(TimelineSection(prayer: current, blocks: []));
    }
    sections.last.blocks.add(block);
  }
  return sections;
}
