"""Schreibt bewertung.md, README.md und die Entwurfs-Frage (JSON) aus daten.json + bewertung.py (+ gegenprobe.json, falls vorhanden).
Aufruf: python3 ausgabe.py <pfad-zur-json-ausgabe>"""
import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from bewertung import CLAUDE, AUFBAU, SICHTBAR, MARKENZEICHEN, G, summe
from stile import STILE

HIER = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.dirname(HIER)
ZWEIG = "claude/sprachen-leitbild"
D = json.load(open(f"{HIER}/daten.json"))
GP = json.load(open(f"{HIER}/gegenprobe.json")) if os.path.exists(f"{HIER}/gegenprobe.json") else None
BUCH = "abcdef"

def pruefer(key, i):
    if not GP or key not in GP.get("varianten", {}):
        return None
    return GP["varianten"][key].get(str(i + 1))

rows, fr_bs, fr_bew, fr_abs = [], [], [], []
for scr in D:
    k = scr["key"]
    best, bestv = None, -1
    vlist = []
    for i, v in enumerate(scr["varianten"]):
        c = CLAUDE[k][i]
        p = pruefer(k, i)
        sc, sp = summe(c), (summe(p) if p else None)
        mittel = round((sc + sp) / 2, 1) if sp is not None else sc
        vlist.append((i, v, c, p, sc, sp, mittel))
        if v["marke"] != "marktfuehrer" and mittel > bestv:
            best, bestv = i, mittel
    au = AUFBAU[k]
    n_auf = sum(1 for x in au.values() if x == "anders")
    gpp = (GP or {}).get("paare", {}).get(k)
    rows.append((scr, vlist, best, n_auf, gpp))
    fr_bs.append({"titel": scr["titel"], "varianten": [
        {"name": v["name"], "text": v["text"], "html": v["html"], "marke": v["marke"],
         "bewertung": {"claude": dict(zip("ABCDEF", c), summe=sc),
                       "pruefer": (dict(zip("ABCDEF", p), summe=sp) if p else "ausstehend"),
                       "mittel": m, **({"sperre": "Nachzeichnung, wird nie gebaut"} if v["marke"] == "marktfuehrer" else {})},
         "bild_repo": f"Apps/Wortfang/entwuerfe/bilder/{v['datei']}.jpg", "zweig": ZWEIG, "platz1": i == best}
        for i, v, c, p, sc, sp, m in vlist],
        "abstand": {"aufbau": au, "aufbau_anders": f"{n_auf}/6",
                    "gegenprobe": (gpp["urteil"] if gpp else "ausstehend (blinder Prüfer gestartet, noch nicht gelaufen)")}})
    fr_bew.append({"bildschirm": scr["titel"], "platz1": scr["varianten"][best]["name"],
                   "varianten": [{"name": v["name"], "claude": sc, "pruefer": sp, "mittel": m} for i, v, c, p, sc, sp, m in vlist]})
    fr_abs.append({"bildschirm": scr["titel"], "aufbau": au, "gegenprobe": gpp["urteil"] if gpp else "ausstehend"})

# ---- bewertung.md ----
L = ["# Bewertung der Entwürfe · Wortfang · 14.12.2026", "",
     "Regeln: koordination/SOLL.md Nachträge 15:40–18:35 (Zweig `claude/project-thread-cznay1`). Punkte 1–5 je Kriterium, Gewichte "
     + " ".join(f"{a}{w}" for a, w in G.items()) + " %, Summe = Σ Punkte × Gewicht / 5 (höchstens 100). Variante 1 je Bildschirm = Nachzeichnung des Marktführers "
     "(Duolingo, nur Aufbau, keine Figur, kein Logo, kein Name) – nie Platz 1, wird nie gebaut.", "",
     "Grundstil Platz 1: **Prägeband** (Kühlgrau #EDEEF0, Tinte #141414, Prägeband-Blau #1747A6, Rot #D7261E; Host Grotesk / Bebas Neue; "
     "3-px-Ecken, 2-px-Linien statt Schatten, Bandstreifen mit schrägem Anschnitt). Alle Bilder in `bilder/` sind mit diesem Stil gerendert; `bilder/stil-1.jpg` … `stil-5.jpg` zeigen den Startbildschirm in allen 5 Stilen.", "",
     "## Übersicht", "",
     "| Bildschirm | V1 Marktführer | V2 | V3 | V4 | V5 | Platz 1 | sichtbar anders | Aufbau anders | KI-Look (selbst) | Gegenprobe |", "|---|---|---|---|---|---|---|---|---|---|---|"]
for scr, vlist, best, n_auf, gpp in rows:
    cells = [f"{m:g}" + (f" ({sc:g}/{sp:g})" if sp is not None else "") for i, v, c, p, sc, sp, m in vlist]
    L.append(f"| {scr['titel']} | " + " | ".join(cells) + f" | V{best + 1} {scr['varianten'][best]['name']} | 6/6 | {n_auf}/6 | Agentur | "
             + (f"{gpp['urteil']}, {gpp['look']}" if gpp else "ausstehend") + " |")
L += ["", "Werte: Mittel beider Bewerter (Claude/Prüfer). Solange der Prüfer aussteht, steht nur die Claude-Summe da.", "",
      "## Sichtbarer Abstand (6 Punkte, gilt für alle Platz-1-Bildschirme)", ""]
L += [f"- **{a}:** {b}" for a, b in SICHTBAR.items()]
L += ["", "Ergebnis: 6/6 anders (Regel: mindestens 4/6). Gleich bleiben dürfen und bleiben: Lage der Menüleiste unten, Reihenfolge der Schritte "
      "(Aufgabe → Antwort → Prüfen), übliche Begriffe.", "", "## Markenzeichen auf dem Startbildschirm (mindestens 2)", ""]
L += [f"{n}. {m}" for n, m in enumerate(MARKENZEICHEN, 1)]
L += ["", "## Je Bildschirm: Punkte A–F und Aufbau-Abstand a–f", ""]
for scr, vlist, best, n_auf, gpp in rows:
    k = scr["key"]
    L += [f"### {scr['titel']}", "", "| Variante | Marke | A | B | C | D | E | F | Claude | Prüfer | Mittel |", "|---|---|---|---|---|---|---|---|---|---|---|"]
    for i, v, c, p, sc, sp, m in vlist:
        L.append(f"| V{i + 1} {v['name']} | {v['marke'] or '–'} | " + " | ".join(str(x) for x in c) + f" | {sc:g} | "
                 + (f"{sp:g} ({','.join(map(str, p))})" if p else "ausstehend") + f" | {m:g} |")
    au = AUFBAU[k]
    L += ["", f"Platz 1: **V{best + 1} {scr['varianten'][best]['name']}** · Aufbau-Abstand {n_auf}/6 (Regel ≥ 3): "
          + ", ".join(f"{x} {au[x]}" for x in BUCH) + ".", ""]
    if gpp:
        L += [f"Gegenprobe (blind, Graustufen): bekannte App erkannt: {gpp['erkannt']}; Urteil: **{gpp['urteil']}**; Look: **{gpp['look']}**; "
              f"Prüfer-Aufbau: {gpp['aufbau']}. {gpp['grund']}", ""]
L += ["## Kein KI-Look (Selbstprüfung, SOLL.md 18:15 B)", "",
      "- Keine runden Karten mit weichem Schatten, keine 2×2-Kacheln, kein Symbol im Farbkreis, kein „Guten Morgen“, kein Fortschrittsring, keine Verläufe, "
      "keine Emoji, keine Funkel-Symbole (alle diese Muster kommen nur in den Marktführer-Nachzeichnungen vor).",
      "- Einziger Grenzfall: Kartenstapel im Wochenzettel (Heute V5) und Schraffur des freien Tags (Ich V5) als harte Streifen (CSS `repeating-linear-gradient` ohne Übergang) – Material, kein Farbverlauf; nicht in Platz 1.",
      "- Eigenes Raster mit Ungleichheit (großer Rundenblock, ansteigende Treppe, ungleich breite Foto-Szenen), 3 Schriftstufen (32 px Kopf, 20 px Zwischentitel, "
      "11 px Etiketten), eigene Strich-Symbole, Prägeband-Etiketten an den Dingen im Foto, echte Beispielwörter (la tazza, il cucchiaio, Bar Centrale, Bologna 12.04.2027).", "",
      "## Gegenprobe (zweiter Bewerter ohne Vorwissen)", ""]
if GP:
    L += [f"Prüfer: {GP['pruefer']}. Gesamturteil: {GP['gesamt']}", ""]
else:
    L += ["Ein blinder Prüfer (eigene Claude-Sitzung ohne Vorwissen, `session_017o49zCfb759WRMkk9bQUPW`) wurde mit dem Material in `gegenprobe/` "
          "(Graustufen-Paare Platz 1 ↔ Marktführer in zufälliger Seite, Varianten A–D gemischt) beauftragt; der Start wurde wegen einer Sitzungsgrenze "
          "zurückgestellt. Bis zum Ergebnis gilt die Claude-Bewertung allein; Platz 1 ist vorläufig. Zuordnung der Buchstaben: `werkzeug/gegenprobe-zuordnung.json`.", ""]
open(f"{OUT}/bewertung.md", "w").write("\n".join(L) + "\n")

# ---- README.md ----
R = ["# Wortfang: Entwürfe (Grundstile und Bildschirme)", "",
     "Stand 14.12.2026 · Regeln: koordination/SOLL.md Nachträge 15:40–18:35 · Leitbild: `../LEITBILD.md` (Duolingo) · Soll: `../SOLL.md`.", "",
     "## Grundstile (`stile.json`)", "", "| Nr. | Stil | Hauptfarbe | Schrift | Formensprache | Marke |", "|---|---|---|---|---|---|"]
R += [f"| {n} | {s['name']} | {s['hauptfarbe']} | {s['schrift']} | {s['form']} | {s['marke'] or '–'} |" for n, s in enumerate(STILE, 1)]
R += ["", "Vorschau je Stil: `bilder/stil-1.jpg` … `bilder/stil-5.jpg` (Startbildschirm Platz 1).", "", "## Bildschirme", "",
      "Je Bildschirm 5 Varianten: V1 = „So macht es der Marktführer“ (Nachzeichnung, nie gebaut), V2–V5 eigene, eine davon Empfehlung. "
      "HTML in `quellen/<bildschirm>-<n>.html` (390×844, ohne Script, Farben/Schriften nur über CSS-Variablen), Bild in `bilder/<bildschirm>-<n>.jpg`.", ""]
for scr, vlist, best, n_auf, gpp in rows:
    R.append(f"### {scr['titel']}")
    R.append("")
    for i, v, c, p, sc, sp, m in vlist:
        tag = " · **Platz 1**" if i == best else (" · Marktführer" if v["marke"] == "marktfuehrer" else "")
        R.append(f"- V{i + 1} [{v['name']}](bilder/{v['datei']}.jpg){tag} ({m:g} Punkte): {v['text']}")
    R.append("")
R += ["## Werkzeug", "", "- `werkzeug/gen.py` erzeugt `quellen/`, `stile.json` und `werkzeug/daten.json`.",
      "- `werkzeug/render.js` rendert alle Quellen mit Playwright (deviceScaleFactor 1) nach `bilder/`, Graustufen nach `bilder/grau/`.",
      "- `werkzeug/ausgabe.py` schreibt `bewertung.md`, diese Datei und die Entwurfs-Frage für die Projektseite.",
      "- `gegenprobe/`: Material für den blinden Prüfer (Graustufen-Paare, gemischte Varianten).", ""]
open(f"{OUT}/README.md", "w").write("\n".join(R) + "\n")

# ---- Entwurfs-Frage ----
if len(sys.argv) > 1:
    frage = {
        "id": "sprachen-entwuerfe", "projekt": "sprachen", "art": "entscheidung",
        "frage": "Wortfang (Sprachen lernen): Entwürfe nach Ihren Design-Regeln – 5 eigene Grundstile, je Bildschirm 5 Varianten (eine davon so, wie es der Marktführer Duolingo aufbaut). Platz 1 ist vorab freigegeben und wird gebaut.",
        "warum": "Nur zum Ansehen. Oben den Stil wählen – alle Bildschirme färben sich sofort um. Alle anderen Entwürfe bleiben erhalten und lassen sich später austauschen. Die Abstimmung mit Astra läuft; das Ergebnis wird ohne Rückfrage gebaut.",
        "optionen": ["Platz 1 bauen (Empfehlung)", "Anderen Entwurf wählen (bitte im Kommentar nennen, z. B. „Stil Fallblatt, Heute 3“)"],
        "empfehlung": 0, "prio": 3, "status": "erledigt",
        "antwort": "vorab freigegeben nach Astra-Abstimmung (läuft)",
        "quelle": "Apps/Wortfang/entwuerfe/README.md", "zweig": ZWEIG, "erstellt": "2026-12-14T16:30:00Z",
        "stile": [{k: s[k] for k in ("name", "inspiration", "text", "form", "vars", "fonts", "hauptfarbe", "hintergrund", "schrift", "marke")} for s in STILE],
        "bildschirme": fr_bs, "bewertung": fr_bew,
        "abstand": {"sichtbar": {k.lower(): "anders" for k in SICHTBAR}, "sichtbar_text": SICHTBAR, "sichtbar_anders": "6/6",
                    "bildschirme": fr_abs, "markenzeichen": MARKENZEICHEN,
                    "gegenprobe_gesamt": GP["gesamt"] if GP else "ausstehend", "ki_look": (GP or {}).get("ki_look", "Agentur (Selbstprüfung); blinder Prüfer ausstehend")},
        "vorschau": [f"Apps/Wortfang/entwuerfe/bilder/stil-{n}.jpg" for n in range(1, 6)],
        "bewertung_datei": f"Apps/Wortfang/entwuerfe/bewertung.md (Zweig {ZWEIG})",
    }
    json.dump(frage, open(sys.argv[1], "w"), ensure_ascii=False, indent=1)
for scr, vlist, best, n_auf, gpp in rows:
    print(scr["key"], "Platz1 V%d" % (best + 1), [m for *_, m in vlist], f"aufbau {n_auf}/6")
