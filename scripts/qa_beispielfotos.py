#!/usr/bin/env python3
"""Beispielfotos für Bildschirmfotos (Messlatte Nr. 31): holt je Eintrag aus qa/beispielfotos/anfrage.json bis zu 6
gemeinfreie Kandidaten (CC0 / Public Domain) aus Wikimedia Commons nach qa/beispielfotos/<App>/kandidaten/.
Lizenz, Urheber und Quelle stehen in kandidaten.json. Keine KI-Aufrufe, keine Kosten.
Aufruf: qa_beispielfotos.py <repo> [App ...]"""
import io
import json
import sys
import time
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import qa_ki_eval as q  # noqa: E402

FREI = ("cc0", "public domain", "pd", "cc-zero")
PX = 1600


def frei(lic):
    l = lic.lower()
    return any(l.startswith(f) or f in l for f in FREI) and "by" not in l.replace("public domain", "")


def candidates(search, n=6):
    params = {"action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
              "gsrsearch": f"{search} filetype:bitmap", "gsrlimit": "40", "prop": "imageinfo",
              "iiprop": "url|mime|size|extmetadata", "iiurlwidth": str(PX)}
    data = q._commons("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params))
    pages = sorted((data.get("query") or {}).get("pages", {}).values(), key=lambda p: p.get("index", 99))
    out = []
    for page in pages:
        info = (page.get("imageinfo") or [{}])[0]
        meta = info.get("extmetadata") or {}
        lic = (meta.get("LicenseShortName") or {}).get("value", "")
        if info.get("mime") != "image/jpeg" or not frei(lic) or min(info.get("width", 0), info.get("height", 0)) < 900:
            continue
        out.append({"title": page.get("title"), "url": info.get("thumburl") or info.get("url"), "license": lic,
                    "author": (meta.get("Artist") or {}).get("value", "")[:200], "page": info.get("descriptionurl", "")})
        if len(out) >= n:
            break
    return out


def fetch(url):
    from PIL import Image
    for attempt in range(5):
        try:
            req = q.urllib.request.Request(url, headers={"User-Agent": q.UA})
            with q.urllib.request.urlopen(req, timeout=60) as r:
                im = Image.open(io.BytesIO(r.read())).convert("RGB")
            im.thumbnail((PX, PX))
            buf = io.BytesIO()
            im.save(buf, "JPEG", quality=85)
            time.sleep(1)
            return buf.getvalue()
        except Exception:  # noqa: BLE001
            time.sleep(8 * (attempt + 1))
    return None


def main():
    repo = Path(sys.argv[1])
    spec = json.loads((repo / "qa/beispielfotos/anfrage.json").read_text())
    apps = sys.argv[2:] or [k for k in spec if not k.startswith("_")]
    for app in apps:
        dest = repo / "qa/beispielfotos" / app / "kandidaten"
        dest.mkdir(parents=True, exist_ok=True)
        old = dest / "kandidaten.json"
        listing = json.loads(old.read_text()) if old.exists() else {}
        for entry in spec[app]:
            if listing.get(entry["name"]):
                continue  # schon geholt
            found = []
            for i, c in enumerate(candidates(entry["search"]), 1):
                data = fetch(c["url"])
                if not data:
                    continue
                name = f"{entry['name']}-{i}.jpg"
                (dest / name).write_bytes(data)
                found.append({"datei": name, **c})
            listing[entry["name"]] = found
            print(f"{app}/{entry['name']}: {len(found)} Kandidaten")
        (dest / "kandidaten.json").write_text(json.dumps(listing, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()
