#!/usr/bin/env python3
"""Downloads the app's offline data at build time (runs in GitHub Actions).

Writes into assets/data/:
  quran.json           Tanzil Uthmani text (verbatim) + juz, quarter and page starts
  tanzil-license.txt   Tanzil's terms of use, shown in the app's "about" screen
  hadiths.json         a set of short hadiths with their simple explanation, from HadeethEnc.com
  reciters.json        reciters whose per-ayah recordings answer on everyayah.com

Any missing or malformed source stops the build, so a broken APK is never produced.
"""
import json, os, re, sys, time, urllib.request, urllib.parse

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'assets', 'data')
UA = {'User-Agent': 'Mozilla/5.0 (compatible; app-data-build)'}


def get(url, tries=4, binary=False):
    last = None
    for i in range(tries):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=60) as r:
                data = r.read()
                return data if binary else data.decode('utf-8-sig')
        except Exception as e:  # network hiccup: wait and retry
            last = e
            time.sleep(2 + i * 3)
    raise SystemExit(f'Download failed: {url}\n{last}')


def head_ok(url):
    try:
        req = urllib.request.Request(url, headers=UA, method='HEAD')
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status == 200 and 'audio' in r.headers.get('Content-Type', 'audio')
    except Exception:
        return False


# ---------------------------------------------------------------- Quran text
def quran():
    surahs = json.load(open(os.path.join(HERE, 'surahs.json'), encoding='utf-8'))
    q = urllib.parse.urlencode({
        'marks': 'true', 'sajdah': 'true', 'rub': 'true', 'alef': 'true',
        'quranType': 'uthmani', 'outType': 'txt-2', 'agree': 'true'})
    raw = get('https://tanzil.net/pub/download/index.php?' + q)
    ayat, license_lines = {}, []
    for line in raw.splitlines():
        m = re.match(r'^(\d+)\|(\d+)\|(.+)$', line)
        if m:
            ayat[(int(m[1]), int(m[2]))] = m[3].strip()
        elif line.startswith('#'):
            license_lines.append(line.lstrip('#').rstrip())
    if len(ayat) != 6236:
        raise SystemExit(f'Tanzil text: expected 6236 ayat, got {len(ayat)}\n{raw[:500]}')

    basmala = ayat[(1, 1)]
    stripped = 0
    out = []
    for s in surahs:
        n = s['n']
        texts = [ayat[(n, a)] for a in range(1, s['ayahs'] + 1)]
        # Tanzil puts the basmala at the start of ayah 1 of most surahs; the app shows it
        # as a separate line above the surah instead (it is not a numbered ayah there).
        if n not in (1, 9) and texts[0].startswith(basmala + ' '):
            texts[0] = texts[0][len(basmala) + 1:]
            stripped += 1
        out.append({'n': n, 'name': s['name'], 'type': s['type'], 'ayahs': texts})
    print(f'Quran: 6236 ayat, basmala separated in {stripped} surahs')

    meta = get('https://tanzil.net/res/text/metadata/quran-data.js')

    def pairs(name, expect):
        m = None
        for n in name.split('|'):
            m = m or re.search(r'QuranData\.' + n + r'\s*=\s*\[(.*?)\];', meta, re.S)
        if not m:
            raise SystemExit(f'Tanzil metadata: {name} not found')
        p = [[int(a), int(b)] for a, b in re.findall(r'\[\s*(\d+)\s*,\s*(\d+)\s*\]', m[1])]
        p = [x for x in p if x[0] <= 114]  # drop the [115, 1] end marker
        if len(p) != expect:
            raise SystemExit(f'Tanzil metadata: {name} has {len(p)} entries, expected {expect}')
        return p

    data = {
        'source': 'Tanzil Quran Text (Uthmani), tanzil.net',
        'surahs': out,
        'juz': pairs('Juz', 30),
        'quarters': pairs('HizbQaurter|HizbQuarter', 240),
        'pages': pairs('Page', 604),
    }
    with open(os.path.join(OUT, 'quran.json'), 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    with open(os.path.join(OUT, 'tanzil-license.txt'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(l for l in license_lines).strip() + '\n')


# ---------------------------------------------------------------- Hadiths
API = 'https://hadeethenc.com/api/v1/'
TABS = [  # (key, title shown in the app, words to look for in HadeethEnc category titles)
    ('quran', 'عن القرآن', ['فضائل القرآن', 'القرآن']),
    ('akhlaq', 'الأخلاق', ['الأخلاق', 'الآداب']),
    ('salah', 'الصلاة', ['الصلاة']),
    ('adhkar', 'الأذكار', ['الأذكار', 'الذكر']),
]


def hadiths():
    cats = json.loads(get(API + 'categories/list/?language=ar'))
    print(f'HadeethEnc: {len(cats)} categories')
    items, used, tabs = [], set(), []
    for key, title, words in TABS:
        pick = None
        for w in words:
            exact = [c for c in cats if c['title'].strip() == w]
            loose = [c for c in cats if w in c['title']]
            cand = exact or loose
            if cand:
                pick = max(cand, key=lambda c: int(c.get('hadeeths_count') or 0))
                break
        if not pick:
            print(f'  {title}: no matching category, skipped')
            continue
        print(f"  {title}: category {pick['id']} «{pick['title']}» ({pick.get('hadeeths_count')})")
        ids, page = [], 1
        while len(ids) < 80:
            r = json.loads(get(API + f"hadeeths/list/?language=ar&category_id={pick['id']}&page={page}&per_page=50"))
            ids += [int(h['id']) for h in r.get('data', [])]
            if page >= int(r.get('meta', {}).get('last_page', 1)):
                break
            page += 1
        kept = 0
        for hid in ids:
            if hid in used or kept >= 30:
                continue
            h = json.loads(get(API + f'hadeeths/one/?id={hid}&language=ar'))
            text = (h.get('hadeeth') or '').strip()
            grade = (h.get('grade') or '').strip()
            # short, well-graded hadiths suit a simple app for young and old
            if not text or len(text) > 320 or not ('صحيح' in grade or 'حسن' in grade):
                continue
            items.append({
                'id': hid, 'cat': key,
                'intro': (h.get('hadeeth_intro') or '').strip(),
                'text': text,
                'attribution': (h.get('attribution') or '').strip(),
                'grade': grade,
                'explanation': (h.get('explanation') or '').strip(),
                'hints': [x.strip() for x in (h.get('hints') or []) if x.strip()],
            })
            used.add(hid)
            kept += 1
            time.sleep(0.15)
        print(f'    kept {kept}')
        if kept:
            tabs.append({'key': key, 'title': title})
    if len(items) < 20:
        raise SystemExit(f'HadeethEnc: only {len(items)} hadiths collected')
    with open(os.path.join(OUT, 'hadiths.json'), 'w', encoding='utf-8') as f:
        json.dump({'source': 'موسوعة الأحاديث النبوية HadeethEnc.com', 'categories': tabs, 'items': items},
                  f, ensure_ascii=False, separators=(',', ':'))
    print(f'HadeethEnc: {len(items)} hadiths')


# ---------------------------------------------------------------- Reciters
RECITERS = [  # everyayah.com folder names; only those that answer are kept
    ('husary_muallim', 'الحصري (المعلّم)', 'Husary_Muallim_128kbps'),
    ('alafasy', 'مشاري العفاسي', 'Alafasy_128kbps'),
    ('husary', 'محمود خليل الحصري', 'Husary_128kbps'),
    ('minshawy', 'محمد صديق المنشاوي', 'Minshawy_Murattal_128kbps'),
    ('abdulbasit', 'عبد الباسط عبد الصمد', 'Abdul_Basit_Murattal_192kbps'),
    ('muaiqly', 'ماهر المعيقلي', 'MaherAlMuaiqly128kbps'),
]


def reciters():
    ok = []
    for rid, name, folder in RECITERS:
        url = f'https://everyayah.com/data/{folder}/001001.mp3'
        good = head_ok(url)
        print(f'  reciter {folder}: {"ok" if good else "not available"}')
        if good:
            ok.append({'id': rid, 'name': name, 'base': f'https://everyayah.com/data/{folder}/'})
    if not ok:
        raise SystemExit('No reciter recordings answered on everyayah.com')
    with open(os.path.join(OUT, 'reciters.json'), 'w', encoding='utf-8') as f:
        json.dump(ok, f, ensure_ascii=False, indent=1)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    quran()
    hadiths()
    reciters()
