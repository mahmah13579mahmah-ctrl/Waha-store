#!/usr/bin/env python3
"""Makes a web page for each app in catalog.json, at docs/app/<id>/index.html.

This is the page that the store's "share" button sends. Run it after you add
an app or change one:  python3 tools/make_pages.py
"""
import html, json, os, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE = 'https://mahmah13579mahmah-ctrl.github.io/Waha-store'
cat = json.loads((ROOT / 'catalog.json').read_text(encoding='utf-8'))
store = cat.get('store', {})
E = lambda s: html.escape(str(s), quote=True)
AR = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')

def mb(n):
    return f"{round(n / 1048576):d}".translate(AR) + ' م.ب' if n else ''

PAGE = """<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{name} | واحة ستور</title>
<meta name="description" content="{desc}">
<meta property="og:type" content="website">
<meta property="og:title" content="{name}">
<meta property="og:description" content="{tagline}. حمّله مجانًا لجوالك الأندرويد.">
<meta property="og:image" content="{icon}">
<meta property="og:url" content="{url}">
<meta name="theme-color" content="#0E9AA0">
<link rel="icon" href="{icon}">
<style>
@font-face{{font-family:Baloo;src:url(../../assets/fonts/BalooBhaijaan2-400.ttf);font-weight:400;font-display:swap}}
@font-face{{font-family:Baloo;src:url(../../assets/fonts/BalooBhaijaan2-700.ttf);font-weight:700;font-display:swap}}
@font-face{{font-family:Baloo;src:url(../../assets/fonts/BalooBhaijaan2-800.ttf);font-weight:800;font-display:swap}}
:root{{color-scheme:light dark;--bg:light-dark(#F2FAF8,#0B1B20);--card:light-dark(#fff,#13292F);--ink:light-dark(#10343C,#E8F6F4);--soft:light-dark(#4a6a70,#a9c7c4);--line:light-dark(#d9ece9,#22414a);--sand:light-dark(#F6E3B4,#3a3420)}}
*{{box-sizing:border-box}}
body{{margin:0;background:var(--bg);color:var(--ink);font:17px/1.6 Baloo,"Segoe UI",Tahoma,sans-serif}}
a{{color:inherit}}
.top{{background:linear-gradient(160deg,#14B8A6,#0B6E7A);color:#fff;padding:14px 18px 64px}}
.top a{{display:inline-flex;align-items:center;gap:10px;text-decoration:none;font-weight:800;font-size:20px}}
.top img{{width:36px;height:36px;border-radius:10px}}
main{{max-width:720px;margin:-48px auto 0;padding:0 16px 40px}}
.card{{background:var(--card);border-radius:24px;padding:20px;box-shadow:0 4px 0 var(--sand)}}
.head{{display:flex;gap:16px;align-items:center}}
.head img{{width:92px;height:92px;border-radius:22px;flex:none}}
h1{{margin:0;font-size:28px;line-height:1.2}}
.by{{color:var(--soft);font-size:14px}}
.tag{{margin:2px 0 0;font-size:16px}}
.stats{{display:flex;gap:0;margin:18px 0;border:1px solid var(--line);border-radius:16px;overflow:hidden}}
.stats div{{flex:1;text-align:center;padding:10px 4px;border-inline-start:1px solid var(--line)}}
.stats div:first-child{{border:0}}
.stats b{{display:block;font-size:16px}}
.stats span{{font-size:13px;color:var(--soft)}}
.btn{{display:flex;justify-content:center;align-items:center;min-height:56px;border-radius:999px;background:#FFC83D;color:#10343C;font-weight:800;font-size:20px;text-decoration:none;box-shadow:0 5px 0 #d99d12}}
.alt{{display:block;text-align:center;margin-top:12px;font-size:15px;color:var(--soft)}}
h2{{font-size:20px;margin:26px 0 8px}}
.shots{{display:flex;gap:12px;overflow-x:auto;padding-bottom:6px;scroll-snap-type:x mandatory}}
.shots img{{height:360px;border-radius:18px;border:1px solid var(--line);scroll-snap-align:start}}
.shots img.wide{{height:auto;width:min(86vw,520px)}}
.steps{{padding-inline-start:20px;margin:0}}
.store{{display:flex;gap:12px;align-items:center;margin-top:26px;padding:16px;border:2px dashed var(--line);border-radius:20px}}
.store img{{width:52px;height:52px;border-radius:14px}}
.store p{{margin:0;font-size:15px}}
footer{{text-align:center;color:var(--soft);font-size:13px;padding:10px}}
</style>
</head>
<body>
<div class="top"><a href="../../"><img src="{store_icon}" alt="">واحة ستور</a></div>
<main>
<div class="card">
  <div class="head">
    <img src="{icon}" alt="أيقونة {name}">
    <div><h1>{name}</h1><div class="by">من واحة ستوديو</div><p class="tag">{tagline}</p></div>
  </div>
  <div class="stats">
    <div><b dir="ltr">{version}</b><span>الإصدار</span></div>
    <div><b>{size}</b><span>الحجم</span></div>
    <div><b>{category}</b><span>التصنيف</span></div>
  </div>
  <a class="btn" href="{apk}">حمّل {name}</a>
  {alt}
</div>
{shots}
<h2>عن التطبيق</h2>
<p>{desc}</p>
<h2>التثبيت</h2>
<ol class="steps">
  <li>اضغط زر التحميل وانتظر حتى ينتهي.</li>
  <li>افتح الملف من التنبيهات أو من مجلد التنزيلات.</li>
  <li>إن طلب الجوال إذنًا، اسمح بالتثبيت من هذا المصدر ثم اضغط «تثبيت».</li>
</ol>
<div class="store">
  <img src="{store_icon}" alt="">
  <p><b>تصلك التحديثات أولًا بأول مع واحة ستور.</b> متجر تطبيقاتنا: ثبّت منه {name} وبقية تطبيقاتنا من مكان واحد. <a href="{store_apk}">حمّل واحة ستور</a></p>
</div>
</main>
<footer>يعمل على جوالات أندرويد {minos}</footer>
</body>
</html>
"""

SDK = {21: '5', 23: '6', 24: '7', 26: '8', 28: '9', 29: '10', 30: '11'}
base = 'https://github.com/mahmah13579mahmah-ctrl/Waha-store/raw/main/'
for a in cat['apps']:
    apks = a.get('apks', [])
    if not apks:
        continue
    main = next((p for p in apks if 'arm64-v8a' in p.get('abis', [])), apks[0])
    others = [p for p in apks if p is not main]
    alt = ''
    if others:
        alt = f'<a class="alt" href="{E(others[0]["url"])}">جوالك قديم؟ حمّل النسخة الخاصة بالجوالات القديمة</a>'
    shots = ''
    if a.get('screenshots') or a.get('screenshotsWide'):
        imgs = ''.join(f'<img src="{E(s)}" alt="صورة من {E(a["name"])}" loading="lazy">' for s in a.get('screenshots', []))
        imgs += ''.join(f'<img class="wide" src="{E(s)}" alt="صورة من {E(a["name"])}" loading="lazy">' for s in a.get('screenshotsWide', []))
        shots = f'<h2>صور من التطبيق</h2><div class="shots">{imgs}</div>'
    minsdk = min(p.get('minSdk', 24) for p in apks)
    minos = ('من الإصدار ' + SDK.get(minsdk, '7') + ' فما فوق').translate(AR)
    out = ROOT / 'docs' / 'app' / a['id'] / 'index.html'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(PAGE.format(
        name=E(a['name']), tagline=E(a.get('tagline', '')), desc=E(a.get('description', '')),
        icon=E(a.get('icon', '')), url=E(f"{SITE}/app/{a['id']}/"), version=E(a.get('versionName', '')),
        size=mb(main.get('size', 0)), category=E(a.get('category', '')), apk=E(main['url']), alt=alt,
        shots=shots, store_icon=E(base + 'media/waha-store.png'), store_apk=E(store.get('url', '')), minos=minos,
    ), encoding='utf-8')
    print('wrote', out.relative_to(ROOT))
