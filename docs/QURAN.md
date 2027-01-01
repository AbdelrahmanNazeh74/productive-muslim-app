# The Quran: where it comes from and how it is checked

Nothing in the text was typed or changed by hand. `tool/mushaf/build_data.py`
builds the files in `assets/quran` from published sources and stops if they
disagree.

| Part | Source | Terms |
|---|---|---|
| Page writing, one font per page (604) | King Fahd Complex V4 fonts, 1441 AH Madinah mushaf, from [quran_library](https://pub.dev/packages/quran_library) 6.0.3 | Free use in software |
| Tajweed colours inside those fonts | Dar Al-Maarifa | **Charity only. Not for sale. No printing or publishing without permission** from the Complex and Dar Al-Maarifa |
| What stands on each line and page | quran_library 6.0.3 | MIT |
| Uthmanic Hafs font and word text | King Fahd Complex | Free use in software |
| Standard text for copying | quran-validator 1.4.0 (npm) | MIT |
| Everyday spelling for the search | Tanzil, from `ar.tanzil.quran-simple.txt` 1.0.0 (npm) | Text unchanged, source named |
| At-Tafsir Al-Muyassar, and the other books online | [tafsir_api](https://github.com/spa5k/tafsir_api) v1.4.0 | See its list of text licences |
| English translation | Saheeh International, from quran_library 6.0.3 | |
| Recitations | Streamed from [everyayah.com](https://everyayah.com), never copied into the app | |

**So the mushaf has to stay free: no price, subscription or ads on it.** Ask the
Complex and Dar Al-Maarifa for permission before a store release.

## What is checked

When the files are built:

- the letters of all 6,236 ayahs are the same in three separately published
  texts, and the search text is the same apart from modern spelling;
- each of the 604 pages starts with the same word as in the Complex's own data;
- every word is on exactly one line.

On every push, [mushaf_test.dart](../test/features/quran/mushaf_test.dart) checks
the finished files again, with pages and juz known from the printed mushaf.

## Fonts

The page fonts are 67 MB and are not in this repository. Run this once after
cloning. It downloads one fixed version and checks its SHA-256:

```bash
tool/mushaf/fetch_fonts.sh
```

Each font carries six sets of colours and Flutter always uses the first, so
[page_fonts.dart](../lib/features/quran/data/page_fonts.dart) puts the wanted set
first as the font is loaded.
