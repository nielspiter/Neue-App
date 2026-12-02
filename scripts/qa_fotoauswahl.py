#!/usr/bin/env python3
"""Fotoauswahl für den verdeckten Freigabesatz (Messlatte 3.0/3.1: feste, geprüfte Fotos statt Suche bei jedem Lauf).

Für jeden Fall ohne festes Foto ("file"/"files") werden bis zu 4 freie Kandidaten aus Wikimedia Commons geholt und
als Übersichtsbilder (ein Fall je Zeile, Kandidaten nummeriert) zusammengestellt. Das Paket wird für den
Leser-Schlüssel verschlüsselt (docs/qualitaet/freigabe/kandidaten-<rezept>.enc), denn schon die Suchbegriffe
würden den Satz verraten. Der Test-Strang sieht die Bilder an und trägt das passende Foto fest in den Satz ein.
Keine KI-Aufrufe, keine Kosten.

Aufruf: qa_fotoauswahl.py <repo> <freigabe.json> <rezept-id> [...]
"""
import io
import json
import sys
import tarfile
import time
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import qa_ki_eval as q  # noqa: E402
from qa_geheim import encrypt  # noqa: E402

THUMB = 300
PER_SHEET = 6


def candidates(search, n=4):
    params = {"action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
              "gsrsearch": f"{search} filetype:bitmap", "gsrlimit": "15", "prop": "imageinfo",
              "iiprop": "url|mime|extmetadata", "iiurlwidth": str(THUMB)}
    data = q._commons("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params))
    pages = sorted((data.get("query") or {}).get("pages", {}).values(), key=lambda p: p.get("index", 99))
    out = []
    for page in pages:
        info = (page.get("imageinfo") or [{}])[0]
        lic = ((info.get("extmetadata") or {}).get("LicenseShortName") or {}).get("value", "")
        if info.get("mime") in ("image/jpeg", "image/png") and lic and "fair use" not in lic.lower():
            out.append({"title": page.get("title"), "thumb": info.get("thumburl") or info.get("url"), "license": lic})
        if len(out) >= n:
            break
    return out


def thumb(url):
    from PIL import Image
    for attempt in range(6):
        try:
            req = q.urllib.request.Request(url, headers={"User-Agent": q.UA})
            with q.urllib.request.urlopen(req, timeout=60) as r:
                im = Image.open(io.BytesIO(r.read())).convert("RGB")
            im.thumbnail((THUMB, THUMB))
            time.sleep(0.5)
            return im
        except q.urllib.error.HTTPError as e:
            if e.code not in (429, 503) or attempt == 5:
                return None
            time.sleep(10 * (attempt + 1))
        except Exception:
            return None
    return None


def sheet(rows):
    from PIL import Image, ImageDraw
    w, h = 40 + 4 * (THUMB + 10), len(rows) * (THUMB + 40)
    img = Image.new("RGB", (w, h), "white")
    d = ImageDraw.Draw(img)
    for r, (label, ims) in enumerate(rows):
        y = r * (THUMB + 40)
        d.text((5, y + 5), label, fill="black")
        for i, im in enumerate(ims):
            x = 40 + i * (THUMB + 10)
            d.text((x, y + 20), str(i + 1), fill="red")
            if im:
                img.paste(im, (x, y + 35))
    return img


def main():
    repo, spec_path, ids = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3:]
    spec = json.loads(spec_path.read_text())
    pub = (repo / "qa/testfotos/freigabe.leser.pub").read_text()
    out_dir = repo / "docs/qualitaet/freigabe"
    out_dir.mkdir(parents=True, exist_ok=True)
    for app_id in ids or list(spec["apps"]):
        app = spec["apps"].get(app_id)
        if not app:
            continue
        listing, rows, sheets = {}, [], []
        for case in app["cases"]:
            if case.get("file") or case.get("files") or case.get("url") or case.get("text"):
                continue
            try:
                cands = candidates(case["search"])
            except Exception as e:  # noqa: BLE001
                print(f"{app_id}: Suche fehlgeschlagen ({type(e).__name__})")
                cands = []
            listing[case["id"]] = cands
            rows.append((case["id"], [thumb(c["thumb"]) for c in cands]))
            if len(rows) == PER_SHEET:
                sheets.append(sheet(rows)); rows = []
        if rows:
            sheets.append(sheet(rows))
        buf = io.BytesIO()
        with tarfile.open(fileobj=buf, mode="w") as tar:
            def add(name, data):
                info = tarfile.TarInfo(name); info.size = len(data); tar.addfile(info, io.BytesIO(data))
            add("kandidaten.json", json.dumps(listing, ensure_ascii=False, indent=1).encode())
            for i, s in enumerate(sheets):
                b = io.BytesIO(); s.save(b, "JPEG", quality=80); add(f"blatt-{i + 1:02d}.jpg", b.getvalue())
        (out_dir / f"kandidaten-{app_id}.enc").write_bytes(encrypt(pub, buf.getvalue()))
        print(f"{app_id}: {len(listing)} Fälle, {len(sheets)} Übersichtsblätter")


if __name__ == "__main__":
    main()
