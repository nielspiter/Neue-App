#!/usr/bin/env python3
"""Video-Abschrift (Leitbild-Verfahren, ohne Kosten): holt die Untertitel öffentlicher YouTube-Videos (yt-dlp, kein
Video-Download) und macht daraus lesbaren Text mit Zeitmarken. Ergebnis NICHT ins Repo (fremder Text), sondern als
Actions-Artefakt (3 Tage); der lesende Chat schreibt nur eigene Zusammenfassungen in Apps/<App>/LEITBILD.md.
Eingaben: VIDEO_URLS (Links, mit Leerzeichen oder ; getrennt). Ausgabe: abschrift/<video-id>.md
"""
import glob
import os
import re
import subprocess
import sys

urls = [u for u in re.split(r"[;\s]+", os.environ.get("VIDEO_URLS", "")) if u][:10]
if not urls:
    sys.exit("VIDEO_URLS fehlt")
os.makedirs("abschrift", exist_ok=True)
ok = 0
for url in urls:
    m = re.search(r"(?:v=|youtu\.be/|shorts/)([A-Za-z0-9_-]{6,})", url)
    if not m:
        print("kein YouTube-Link:", url)
        continue
    vid = m.group(1)
    r = subprocess.run(["yt-dlp", "--skip-download", "--write-subs", "--write-auto-subs", "--sub-langs", "en.*,de.*",
                        "--sub-format", "vtt", "--no-warnings", "-o", f"roh/{vid}.%(ext)s",
                        "--print", "%(title)s|%(channel)s|%(duration)s", url],
                       capture_output=True, text=True, timeout=180)
    kopf = r.stdout.strip().splitlines()[-1] if r.stdout.strip() else "?"
    dateien = sorted(glob.glob(f"roh/{vid}*.vtt"), key=lambda p: (".orig" in p, "-" in os.path.basename(p)))
    if not dateien:
        print(f"{vid}: keine Untertitel ({r.stderr.strip()[:300]})")
        continue
    zeilen, letzte, marke = [], "", ""
    for z in open(dateien[0], encoding="utf-8", errors="replace"):
        z = z.strip()
        t = re.match(r"(\d\d):(\d\d):(\d\d)\.\d+ -->", z)
        if t:
            marke = f"[{int(t.group(1)) * 60 + int(t.group(2)):02d}:{t.group(3)}]"
            continue
        if not z or z.startswith(("WEBVTT", "Kind:", "Language:", "NOTE")):
            continue
        z = re.sub(r"<[^>]+>", "", z).strip()
        if z and z != letzte:
            zeilen.append(f"{marke} {z}")
            letzte = z
    # Aufeinanderfolgende Zeilen mit gleicher Marke zusammenfassen
    text = "\n".join(zeilen)
    open(f"abschrift/{vid}.md", "w").write(f"# {kopf}\n\nQuelle: {url} · Untertitel: {os.path.basename(dateien[0])}\n\n{text}\n")
    ok += 1
    print(f"{vid}: {len(zeilen)} Zeilen ({kopf})")
print(f"fertig: {ok} von {len(urls)}")
if ok == 0:
    sys.exit(1)
