#!/usr/bin/env python3
"""Holt frei nutzbare Beispielfotos (nur CC0 oder gemeinfrei) von Wikimedia Commons.

Aufruf: python3 qa/beispielfotos/holen.py  (liest qa/beispielfotos/anfrage.txt: je Zeile "name: Suchbegriff")
Ergebnis: qa/beispielfotos/kandidaten/<name>-<n>.jpg und KANDIDATEN.md mit Urheber, Lizenz und Quelle.
Ein Mensch oder ein Strang sieht die Bilder an und wählt aus; nichts wird ungesehen in eine App übernommen.
"""
import json, os, re, sys, urllib.parse, urllib.request

HIER = os.path.dirname(os.path.abspath(__file__))
ZIEL = os.path.join(HIER, "kandidaten")
API = "https://commons.wikimedia.org/w/api.php"
KOPF = {"User-Agent": "beispielfotos-ci/1.0 (generic CI client)"}
ERLAUBT = ("cc0", "public domain", "pd")
JE_BEGRIFF = 6


def hole(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=KOPF), timeout=60) as r:
        return r.read()


def ohne_html(s):
    return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", s or "")).strip()


def suche(begriff):
    q = urllib.parse.urlencode({
        "action": "query", "format": "json", "generator": "search", "gsrnamespace": 6,
        "gsrsearch": f"{begriff} filetype:bitmap haslicense:unrestricted -museum -uniform", "gsrlimit": 50, "prop": "imageinfo",
        "iiprop": "url|extmetadata|size|mime", "iiurlwidth": 800,
    })
    seiten = json.loads(hole(f"{API}?{q}")).get("query", {}).get("pages", {})
    for s in sorted(seiten.values(), key=lambda s: s.get("index", 0)):
        ii = (s.get("imageinfo") or [{}])[0]
        meta = ii.get("extmetadata", {})
        lizenz = ohne_html(meta.get("LicenseShortName", {}).get("value", ""))
        if ii.get("mime") != "image/jpeg" or ii.get("width", 0) < 800:
            continue
        if not any(lizenz.lower().startswith(e) for e in ERLAUBT):
            continue
        yield {"titel": s.get("title", ""), "bild": ii.get("thumburl") or ii.get("url"),
               "seite": ii.get("descriptionurl", ""), "lizenz": lizenz,
               "urheber": ohne_html(meta.get("Artist", {}).get("value", "")) or "unbekannt"}


def main():
    import shutil
    shutil.rmtree(ZIEL, ignore_errors=True)
    os.makedirs(ZIEL, exist_ok=True)
    zeilen = ["# Kandidaten für Beispielfotos (nur CC0 oder gemeinfrei, Quelle Wikimedia Commons)", "",
              "| Datei | Urheber | Lizenz | Quelle |", "|---|---|---|---|"]
    for zeile in open(os.path.join(HIER, "anfrage.txt"), encoding="utf-8"):
        if ":" not in zeile or zeile.startswith("#"):
            continue
        name, begriff = [t.strip() for t in zeile.split(":", 1)]
        n = 0
        try:
            for t in suche(begriff):
                n += 1
                datei = f"{name}-{n}.jpg"
                open(os.path.join(ZIEL, datei), "wb").write(hole(t["bild"]))
                zeilen.append(f"| {datei} | {t['urheber'][:80]} | {t['lizenz']} | {t['seite']} |")
                if n >= JE_BEGRIFF:
                    break
        except Exception as e:  # ein Begriff darf den Rest nicht aufhalten
            print(f"{name}: {e}", file=sys.stderr)
        print(f"{name}: {n} Bilder")
    open(os.path.join(HIER, "KANDIDATEN.md"), "w", encoding="utf-8").write("\n".join(zeilen) + "\n")


if __name__ == "__main__":
    main()
