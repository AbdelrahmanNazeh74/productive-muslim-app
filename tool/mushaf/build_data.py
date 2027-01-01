#!/usr/bin/env python3
"""Builds assets/quran/*.json.gz and checks the text while doing so.

Sources, unpacked side by side in the folder given as the only argument:
  ql/         quran_library 6.0.3 (pub.dev): page layout and page glyphs of the
              1441 AH Madinah mushaf, word-by-word text, Saheeh International.
  ws/         @quran.ws/text 1.0.0 (npm): the King Fahd Complex's 2026 text.
  val/        quran-validator 1.4.0 (npm): standard Unicode text, plain text.
  simple/     @quran/ar.tanzil.quran-simple.txt 1.0.0 (npm): everyday spelling.
  muyassar/   N.json per surah, tafsir_api v1.4.0 (GitHub), ar-tafsir-muyassar.

It stops when the three texts differ in a single letter.
"""
import gzip, json, re, sys, unicodedata, collections, pathlib

src = pathlib.Path(sys.argv[1])
out = pathlib.Path(__file__).resolve().parents[2] / 'assets' / 'quran'


def gz(name):
    return json.loads(gzip.open(src / 'ql' / 'assets' / name).read())


def save(name, data):
    raw = json.dumps(data, ensure_ascii=False, separators=(',', ':')).encode()
    (out / name).write_bytes(gzip.compress(raw, 9, mtime=0))


def letters(text):
    """Only the letters: both ways of writing a final ya count as one."""
    text = unicodedata.normalize('NFD', text).replace('ى', 'ي')
    return ''.join(c for c in text if unicodedata.category(c) == 'Lo')


glyphs = sorted(gz('jsons/qpc-v4.json.gz').values(), key=lambda w: w['id'])
words = sorted(gz('jsons/qpc-hafs-word-by-word.json.gz').values(),
               key=lambda w: w['id'])
layout = gz('jsons/qpc_v4_ayah_info.json.gz')
saheeh = gz('en.json.gz')
ws = json.loads((src / 'ws/package/data/hafs.json').read_text())
plain = json.loads((src / 'val/package/data/quran-verses.json').read_text())

assert [w['location'] for w in glyphs] == [w['location'] for w in words]
assert [w['id'] for w in glyphs] == list(range(1, 83669))
ayahs = collections.OrderedDict()
for w in words:
    ayahs.setdefault((int(w['surah']), int(w['ayah'])), []).append(w)
assert len(ayahs) == 6236

starts = ws['ayah_starts'] + [len(ws['words'])]
for i, (key, own) in enumerate(ayahs.items()):
    assert re.fullmatch('[٠-٩]+', own[-1]['text']), key
    a = letters(''.join(w['text'] for w in own[:-1]))
    b = letters(''.join(ws['words'][starts[i]:starts[i + 1]]))
    assert (plain[i]['surah'], plain[i]['ayah']) == key
    c = letters(plain[i]['text'])
    assert a == b, key
    # Unicode can write a hamza as a letter or as a mark, so the third text
    # is compared without the ones that are letters.
    if c.replace('ء', '') != b.replace('ء', ''):
        sys.exit(f'{key} differs:\n{c}\n{b}')

# ── Pages: every line is a surah title, a basmala or words first..last ──────
pages = [[] for _ in range(604)]
expected = 1
for line in layout:
    page = pages[line['page_number'] - 1]
    assert line['line_number'] == len(page) + 1
    kind = line['line_type']
    if kind == 'surah_name':
        page.append([int(line['surah_number'])])
    elif kind == 'basmallah':
        page.append([])
    else:
        assert line['first_word_id'] == expected
        expected = line['last_word_id'] + 1
        page.append([line['first_word_id'], line['last_word_id'],
                     line['is_centered']])
assert expected == 83669

# The Complex's own text starts every page with the same word.
keys = list(ayahs)
first = [next(l[0] for l in page if len(l) == 3) for page in pages]
for page, start in zip(first, ws['page_starts']):
    i = max(i for i in range(6236) if starts[i] <= start)
    s, a, w = map(int, words[page - 1]['location'].split(':'))
    assert keys[i] == (s, a) and start - starts[i] + 1 == w



def plain_name(name):
    name = ''.join(c for c in name if unicodedata.category(c) != 'Mn')
    name = ''.join(c for c in unicodedata.normalize('NFD', name)
                   if c < '\u0300' or '\u0600' <= c < '\u064b' or
                   c in '\u0653\u0654\u0655ʿʾʻʼ’')
    name = re.sub('[ʿʾʻʼ’]', "'", unicodedata.normalize('NFC', name))
    return 'الشورى' if name == 'الشوري' else name


meta = ws['surahs']
save('mushaf.json.gz', {
    'pages': pages,
    # One string of glyphs per ayah, a space between words. The last one is
    # the numbered end mark.
    'glyphs': [' '.join(glyphs[w['id'] - 1]['text'] for w in own)
               for own in ayahs.values()],
    'surahs': [[plain_name(s['name_ar']), plain_name(s['name_en']), s['ayah_count'],
                1 if s['revelation'] == 'madani' else 0] for s in meta],
    # First ayah (0 to 6235) of every quarter of a hizb.
    'quarters': [max(i for i in range(6236) if starts[i] <= q)
                 for q in ws['rubu_al_hizb_starts']],
})
for q in ws['rubu_al_hizb_starts']:
    assert q in starts



def search_form(text):
    """What the search compares. lib/features/quran/domain/search_form.dart
    does the same to what a person types."""
    text = ''.join(c for c in text if c not in '\u0670\u0640'
                   and unicodedata.category(c) not in ('Mn', 'So', 'Lm'))
    return ' '.join(text.translate(str.maketrans('أإآىةؤئ', 'ااايهوي')).split())


simple = json.loads((src / 'simple/package/content.json').read_text())
assert len(simple) == 6236
# It puts the basmala in front of the first ayah of a surah, where it is not
# part of the ayah.
basmala = simple[0]
simple = [t[len(basmala):].strip() if a == 1 and s > 1 and
          t.startswith(basmala) else t for (s, a), t in zip(ayahs, simple)]
save('text.json.gz', {
    'copy': [v['text'] for v in plain],
    # Without the numbered end mark, which the font draws from digits alone.
    'hafs': [' '.join(w['text'] for w in own[:-1]) for own in ayahs.values()],
    'search': [search_form(t) for t in simple],
})


def skeleton(text):
    """Leaves out what the two spellings write differently: long vowels, the
    hamza, the double lam of \"night\" and seen for sad."""
    text = search_form(text.replace('ٱ', 'ا')).replace('ص', 'س')
    return re.sub('ل+', 'ل', re.sub('[اويء ]', '', text))


for (key, own), t in zip(ayahs.items(), simple):
    a, b = skeleton(t), skeleton(''.join(w['text'] for w in own[:-1]))
    # The mushaf writes one noon less in these two: a small mark in the first,
    # joined to the next word in the second.
    a = a.replace(*{(21, 88): ('ننجل', 'نجل'),
                    (72, 16): ('نلستقم', 'لستقم')}.get(key, ('', '')))
    if a != b:
        sys.exit(f'{key}, everyday spelling differs:\n{a}\n{b}')


def tafsir(text):
    """The meaning first, then what the book says about the whole surah."""
    text = text.replace('\u200a', '').strip()
    before, mark, meaning = text.rpartition('[التفسير]')
    parts = [meaning.strip(), before.strip()] if mark else [text]
    return '\n\n'.join(p for p in parts if p)


muyassar = []
for surah in range(1, 115):
    part = json.loads((src / 'muyassar' / f'{surah}.json').read_text())
    muyassar += [(a['surah'], a['ayah'], tafsir(a['text'])) for a in part]
assert [(s, a) for s, a, _ in muyassar] == list(ayahs)
assert all(t for _, _, t in muyassar)
save('muyassar.json.gz', [t for _, _, t in muyassar])


def clean(text):
    return re.sub(r'\s+', ' ', re.sub(r'<sup.*?</sup>', '', text)).strip()


english = [clean(saheeh[f'{s}:{a}']['t']) for s, a in ayahs]
assert all(english) and not any('<' in t for t in english)
save('saheeh.json.gz', english)
print('6236 ayahs, three texts agree;',
      {p.name: p.stat().st_size for p in sorted(out.glob('*.gz'))})
