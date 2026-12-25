#!/usr/bin/env python3
"""Holt freie Beispielfotos: fest ausgewählte (fest.json: Adresse, Urheber, Lizenz) und Kandidaten (anfrage.json, nur CC0 / gemeinfrei) aus Wikimedia Commons."""
import io, json, subprocess, sys, time, urllib.parse, urllib.request
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
UA = {"User-Agent": "free-photo-finder/1.0"}
def get(url, tries=3):
    for i in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=25) as r: return r.read()
        except Exception as e:
            print("  ", type(e).__name__, getattr(e, "code", ""), url[:100], flush=True); time.sleep(4 * (i + 1))
def bild(url):
    d = get(url)
    try: im = ImageOps.exif_transpose(Image.open(io.BytesIO(d)))
    except Exception as e: print("  kein Bild", url[:90], flush=True); return None
    icc = im.info.get("icc_profile")
    if icc:
        from PIL import ImageCms
        try: im = ImageCms.profileToProfile(im, ImageCms.ImageCmsProfile(io.BytesIO(icc)), ImageCms.createProfile("sRGB"), outputMode="RGB")
        except Exception: pass
    im = im.convert("RGB"); im.info.clear(); im.thumbnail((2400, 2400)); return im
def sichern(was):
    subprocess.run("git add -A . && git commit -qm '%s [skip ci]' && git pull -q --rebase && git push -q" % was, shell=True)
def bogen(bilder, ziel):
    W = 5; b = Image.new("RGB", (W * 330, max(1, (len(bilder) + W - 1) // W) * 350), "white"); dr = ImageDraw.Draw(b)
    for i, (n, im) in enumerate(bilder):
        im = im.copy(); im.thumbnail((320, 320)); b.paste(im, (i % W * 330 + 5, i // W * 350 + 22)); dr.text((i % W * 330 + 8, i // W * 350 + 4), n, fill="black")
    b.save(ziel, "JPEG", quality=80)
def commons(s, n):
    p = {"action": "query", "format": "json", "generator": "search", "gsrnamespace": "6", "gsrsearch": s + " filetype:bitmap", "gsrlimit": "50",
         "prop": "imageinfo", "iiprop": "url|mime|size|extmetadata", "iiurlwidth": "1920"}
    d = get("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(p)); out = []
    for pg in sorted((json.loads(d).get("query") or {}).get("pages", {}).values(), key=lambda x: x.get("index", 99)) if d else []:
        i = (pg.get("imageinfo") or [{}])[0]; m = i.get("extmetadata") or {}; lic = (m.get("LicenseShortName") or {}).get("value", "").lower()
        if i.get("mime") != "image/jpeg" or not ("cc0" in lic or "public domain" in lic) or min(i.get("width", 0), i.get("height", 0)) < 1000: continue
        out.append({"titel": pg["title"], "url": i.get("thumburl") or i["url"], "lizenz": lic, "urheber": (m.get("Artist") or {}).get("value", "")[:200], "quelle": i.get("descriptionurl", "")})
    return out[:n]
Path("fest").mkdir(exist_ok=True); B = []
for name, e in json.loads(Path("fest.json").read_text()).items():
    f = Path("fest") / f"{name}.jpg"
    if f.exists(): continue
    im = bild(e["url"])
    if im: im.save(f, "JPEG", quality=90); B.append((name, im)); print("fest", name, im.size, flush=True)
    time.sleep(1)
if B: bogen(B, "fest/bogen.jpg"); sichern("Ausgewählte Fotos")
for name, suche in json.loads(Path("anfrage.json").read_text()).items():
    z = Path("kandidaten") / name
    if (z / "liste.json").exists(): continue
    z.mkdir(parents=True, exist_ok=True); L = []; B = []; seen = set()
    for s in suche:
        for c in commons(s, 6):
            if c["url"] in seen or len(L) >= 15: continue
            seen.add(c["url"]); im = bild(c["url"]); time.sleep(1)
            if not im: continue
            f = f"{len(L)+1}.jpg"; im.thumbnail((1600, 1600)); im.save(z / f, "JPEG", quality=88); L.append({"datei": f, **c}); B.append((str(len(L)), im))
    if B: bogen(B, z / "bogen.jpg")
    (z / "liste.json").write_text(json.dumps(L, ensure_ascii=False, indent=1)); print(name, len(L), flush=True); sichern(name)
