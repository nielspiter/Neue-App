#!/usr/bin/env python3
"""Baut docs/leitbild/videos/nachsuche.md aus links/<Ordner>.tsv (Titel<TAB>URL<TAB>Wozu).
Hängt neue Links an bestehende Blöcke an; Nummern laufen je Ordner hinter den höchsten vorhandenen weiter."""
import glob, os, re, sys
ROOT, LINKS = sys.argv[1], sys.argv[2]
B = os.path.join(ROOT, "docs/leitbild/videos")
NS = os.path.join(B, "nachsuche.md")
STANDARD = ("Je Video beschreiben (Soll-Nachtrag 19:30, Hauptabläufe Bild für Bild): Menüleiste (Zahl, Namen, Reihenfolge der Reiter), "
            "Startseite von oben nach unten, Einstieg/Fragebogen Seite für Seite, Hauptaufgabe Schritt für Schritt mit Zahl der Tipps, "
            "Ergebnis/Fortschritt/Verlauf, Einstellungen/Profil, Bezahlseite (wann, Stufen, Preise, Testzeit, Gratis-Grenze), Konto/Anmeldung, "
            "Stärken und Beschwerden. Keine Bilder übernehmen.")
spec = {l.split("\t")[0]: l.rstrip("\n").split("\t") for l in open(os.path.join(LINKS, "SPEC.txt"))}
NAMEN = {"Depotlupe": "Börse", "Pendelplan": "Getrennte Eltern", "Monatsrest": "Haushaltsbuch", "Verabredet": "Partnersuche",
         "Wortfang": "Sprachen lernen", "Preiswacht": "Preisalarme", "Heimtunnel": "VPN", "Zeilenweise": "Übersetzer",
         "Hausrunde": "Laufen & Rad", "Schaltpult": "TV-Fernbedienung", "Vorfahrt": "Führerschein-Theorie", "Startbahn": "Flug-Tracker",
         "Mitklage": "Sammelklagen", "Fangbuch": "Fangbuch", "Wandklar": "Wandklar (Schimmel)", "GainPlate": "GainPlate (Kalorien)",
         "Wiederwert": "Wiederwert (Gebrauchtes verkaufen)", "Nachgefragt": "KI-Chat"}
alt = open(os.path.join(B, "auftraege.md")).read()
ns = open(NS).read() if os.path.exists(NS) else ("# Nachsuche des Videos-Chats\n\nLinks aus echter Websuche (youtube.com), gesucht vom Chat "
      "„1 App-Programmierung › Hilfsmittel: Videos“ für das Ziel ≥ 15 Videos je App (SOLL.md Nachtrag 19:30). Gleiches Format wie auftraege.md;\n"
      "der Auftragstext des Projekt-Chats aus auftraege.md gilt zusätzlich. Ablage je Ordner wie dort.\n")
bekannt = set(re.findall(r"(?:v=|shorts/)([\w-]{11})", (ns if os.environ.get("VORGABE") else alt + ns)))

def max_nr(ordner):
    n = 0
    for text in (alt, ns):
        for b in re.split(r"\n(?=## )", text):
            if f"(Ordner {ordner}" in b.splitlines()[0] or f"docs/leitbild/videos/{ordner}/" in b:
                for z in re.findall(r"^\| *(\d+) *\|", b, re.M):
                    n = max(n, int(z))
    n = max([n] + [int(m) for f in glob.glob(f"{B}/{ordner}/video-*.md") for m in re.findall(r"video-(\d+)-", f)])
    return n

zus = 0
for f in sorted(glob.glob(os.path.join(LINKS, "*.tsv"))):
    o = os.path.basename(f)[:-4]
    neu = []
    for l in open(f):
        p = l.rstrip("\n").split("\t")
        if len(p) < 2: continue
        m = re.search(r"(?:v=|shorts/|youtu\.be/)([\w-]{11})", p[1])
        if not m or m.group(1) in bekannt: continue
        bekannt.add(m.group(1))
        neu.append((p[0].replace("|", "/"), f"https://www.youtube.com/watch?v={m.group(1)}", (p[2] if len(p) > 2 else "").replace("|", "/")))
    if not neu: continue
    n = max_nr(o)
    zeilen = "\n".join(f"| {n+i+1} | {t} | {u} | {w} |" for i, (t, u, w) in enumerate(neu))
    kopf = f"## 2026-12-14 | {NAMEN.get(o, o)} (Ordner {o}) | Leitbild {spec.get(o, ['', '', '', ''])[3]}"
    if f"(Ordner {o})" in ns:
        i = ns.index(f"(Ordner {o})"); j = ns.find("\n## ", i); j = len(ns) if j < 0 else j
        ns = ns[:i] + ns[i:j].rstrip("\n") + "\n" + zeilen + "\n\n" + ns[j:].lstrip("\n")
    else:
        ns = ns.rstrip("\n") + f"\n\n{kopf}\n\n{STANDARD}\nAblage: `docs/leitbild/videos/{o}/`.\n\n| Nr. | Titel | Link | Wozu |\n|---|---|---|---|\n{zeilen}\n"
    zus += len(neu)
    print(o, len(neu))
open(NS, "w").write(ns)
print("neu gesamt", zus)
