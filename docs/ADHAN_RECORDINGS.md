# Adhan recordings

The files are in `android/app/src/main/res/raw`. The app is public and may be
sold in stores, so a recording needs a licence that allows copying, changing
and commercial use. "Free to download" is not enough. Recordings of famous
muezzins and of the Haram are not openly licensed.

| File | Caller | Licence | Source |
| --- | --- | --- | --- |
| `adhan_khalaf_1.ogg` | Ahmed Khalaf | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | `Developer_Athan-1.mp3` in [nandxorandor/Athan](https://github.com/nandxorandor/Athan) at `ad2bf17` |
| `adhan_khalaf_2.ogg` | Ahmed Khalaf | CC BY 4.0 | `Developer_Athan-2.mp3`, same place |
| `adhan_fajr_khalaf.ogg` | Ahmed Khalaf | CC BY 4.0 | `Developer_Athan-3_Fajr.mp3`, same place |
| `adhan_aaqib.ogg` | Aaqib Azeez | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) on 1 January 2027; listed as CC BY-SA 4.0 before | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:The_Adhan_-_Muslim_Call_to_Prayer_-_Aaqib_Azeez.mp3) |
| `adhan_asim.ogg` | Asim Javed | CC0 | [Internet Archive](https://archive.org/details/icr-friday-prayer-1st-adhan-17th-may-2024-9th-dhul-qadah-1445-by-asim-javed) |

Changes made: converted to mono Ogg Vorbis, volume evened out, silence at the
ends trimmed, short fades added. `Developer_Athan-2.mp3` starts a second adhan
after the first one ends, and Asim Javed's recording goes on with a dua and an
announcement; both are cut where the adhan ends.

Each file's wording was checked phrase by phrase with speech recognition: every
phrase is there and in order, and only the Fajr one has "prayer is better than
sleep". Do the same for any new recording.

Android plays them as notification sounds. iPhone limits a notification sound
to 30 seconds, so it uses the phone's own sound.

## A person's own file

Known voices such as Mahmoud Khalil Al-Husary or Yasser Al-Dosari are not
bundled: no recording of theirs was found with a licence for it. Old Egyptian
recordings may be free in Egypt after 50 years, but not in every country the
stores serve. Instead a person can pick an audio file of their own on Android 10
and later. It is copied to the phone's notification sounds and never leaves the
phone: it is not uploaded, backed up or part of a build.
