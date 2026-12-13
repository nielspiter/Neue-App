#!/usr/bin/env python3
"""Video suchen (Leitbild-Verfahren): sucht öffentliche YouTube-Videos zu einer fremden App und legt eine Liste mit
Titel, Kanal, Länge, Aufrufen und Link ab. Nur Suche, kein Herunterladen. Läuft bei GitHub (Werkzeug „Video lesen“).
Eingaben: VIDEO_SUCHE (Suchbegriffe, mehrere mit „;“ getrennt), VIDEO_APP. Ausgabe: docs/leitbild/videos/<App>/suche.md
"""
import datetime
import json
import os
import re
import subprocess
import sys

app = re.sub(r"[^A-Za-z0-9äöüÄÖÜß-]", "", os.environ.get("VIDEO_APP", ""))
suchen = [s.strip() for s in os.environ.get("VIDEO_SUCHE", "").split(";") if s.strip()][:6]
if not app or not suchen:
    sys.exit("VIDEO_APP oder VIDEO_SUCHE fehlt")
jetzt = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
zeilen = [f"\n## Suche {jetzt}\n"]
for s in suchen:
    s = re.sub(r"[^\w äöüÄÖÜß.,:+&'-]", "", s)[:80]
    zeilen.append(f"\n### „{s}“\n\n| Titel | Kanal | Länge | Aufrufe | Link |\n|---|---|---|---|---|")
    r = subprocess.run(["yt-dlp", "--flat-playlist", "--dump-json", "--no-warnings", f"ytsearch12:{s}"],
                       capture_output=True, text=True, timeout=180)
    if r.returncode != 0 and not r.stdout:
        zeilen.append(f"| Suche gescheitert: {r.stderr.strip()[:200]} | | | | |")
        continue
    for roh in r.stdout.splitlines():
        try:
            v = json.loads(roh)
        except ValueError:
            continue
        dauer = v.get("duration")
        laenge = f"{int(dauer) // 60}:{int(dauer) % 60:02d}" if dauer else "?"
        titel = (v.get("title") or "").replace("|", "/")[:90]
        kanal = (v.get("channel") or v.get("uploader") or "").replace("|", "/")[:40]
        zeilen.append(f"| {titel} | {kanal} | {laenge} | {v.get('view_count') or '?'} | "
                      f"https://www.youtube.com/watch?v={v.get('id')} |")
ziel = f"docs/leitbild/videos/{app}"
os.makedirs(ziel, exist_ok=True)
pfad = f"{ziel}/suche.md"
if not os.path.exists(pfad):
    open(pfad, "w").write(f"# Videosuche {app}\n\nTreffer der YouTube-Suche (nur Liste, nichts heruntergeladen).\n")
open(pfad, "a").write("\n".join(zeilen) + "\n")
print("\n".join(zeilen))
