#!/usr/bin/env python3
"""Holt je Eintrag aus anfrage.json gemeinfreie Foto-Kandidaten (nur CC0 / Public Domain) aus Openverse und Wikimedia Commons."""
import io, json, time, urllib.parse, urllib.request
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
UA = {"User-Agent": "free-photo-finder/1.0"}
def get(url, tries=4):
    for i in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r: return r.read()
        except Exception as e:
            print("  ", type(e).__name__, getattr(e, "code", ""), url[:90]); time.sleep(6 * (i + 1))
def openverse(s, n):
    d = get("https://api.openverse.org/v1/images/?" + urllib.parse.urlencode({"q": s, "license": "cc0,pdm", "page_size": 20, "category": "photograph"}))
    time.sleep(3); out = []
    for r in (json.loads(d).get("results", []) if d else []):
        if min(r.get("width") or 0, r.get("height") or 0) < 900: continue
        out.append({"titel": r.get("title"), "url": r["url"], "lizenz": r["license"], "urheber": r.get("creator") or "", "quelle": r.get("foreign_landing_url") or ""})
    return out[:n]
def commons(s, n):
    p = {"action": "query", "format": "json", "generator": "search", "gsrnamespace": "6", "gsrsearch": s + " filetype:bitmap", "gsrlimit": "40",
         "prop": "imageinfo", "iiprop": "url|mime|size|extmetadata", "iiurlwidth": "1600"}
    d = get("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(p)); out = []
    for pg in sorted((json.loads(d).get("query") or {}).get("pages", {}).values(), key=lambda x: x.get("index", 99)) if d else []:
        i = (pg.get("imageinfo") or [{}])[0]; m = i.get("extmetadata") or {}; lic = (m.get("LicenseShortName") or {}).get("value", "").lower()
        if i.get("mime") != "image/jpeg" or not ("cc0" in lic or "public domain" in lic) or min(i.get("width", 0), i.get("height", 0)) < 900: continue
        out.append({"titel": pg["title"], "url": i.get("thumburl") or i["url"], "lizenz": lic, "urheber": (m.get("Artist") or {}).get("value", "")[:200], "quelle": i.get("descriptionurl", "")})
    return out[:n]
spec = json.loads(Path("anfrage.json").read_text())
for name, suche in spec.items():
    z = Path("kandidaten") / name
    if (z / "liste.json").exists(): continue
    z.mkdir(parents=True, exist_ok=True); L = []; seen = set(); bilder = []
    for s in suche if isinstance(suche, list) else [suche]:
        for c in openverse(s, 8) + commons(s, 5):
            if c["url"] in seen or len(L) >= 15: continue
            seen.add(c["url"]); d = get(c["url"], 2)
            try: im = ImageOps.exif_transpose(Image.open(io.BytesIO(d))).convert("RGB")
            except Exception: continue
            im.thumbnail((1600, 1600)); f = f"{len(L)+1}.jpg"; im.save(z / f, "JPEG", quality=88); L.append({"datei": f, **c}); bilder.append(im.copy())
    W = 5; b = Image.new("RGB", (W * 330, max(1, (len(bilder) + W - 1) // W) * 350), "white"); dr = ImageDraw.Draw(b)
    for i, im in enumerate(bilder):
        im.thumbnail((320, 320)); b.paste(im, (i % W * 330 + 5, i // W * 350 + 22)); dr.text((i % W * 330 + 8, i // W * 350 + 4), str(i + 1), fill="black")
    b.save(z / "bogen.jpg", "JPEG", quality=80); (z / "liste.json").write_text(json.dumps(L, ensure_ascii=False, indent=1)); print(name, len(L))
