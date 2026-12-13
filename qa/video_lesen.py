#!/usr/bin/env python3
"""Video lesen: Ein öffentliches YouTube-Video über eine fremde App wird von Gemini (über OpenRouter, Anbieter
Google AI Studio, das YouTube-Links direkt annimmt) angesehen und Bildschirm für Bildschirm beschrieben.
Zweck: Leitbild-Verfahren (docs/LEITBILD_VERFAHREN.md), Menüführung des Branchenführers verstehen, ohne zu kopieren.

Dauerfreigabe des Inhabers 13.12.2026: im Hintergrund, ohne Rückfrage, vorhandenes Guthaben, feste Obergrenze je Video.

Eingaben (Umgebung): VIDEO_URL (youtube.com/watch?v=… oder youtu.be/…), VIDEO_APP (z. B. Kartenwert),
VIDEO_NAME (kurzer Dateiname), VIDEO_MAX_USD (Obergrenze, Standard 0.60), VIDEO_MODELL (optional), OPENROUTER_API_KEY.
Ausgabe: docs/leitbild/videos/<App>/<Name>.md und eine Zeile in docs/leitbild/videos/kosten.md.
"""
import datetime
import json
import os
import re
import sys
import urllib.error
import urllib.request

API = "https://openrouter.ai/api/v1"
SCHLUESSEL = os.environ.get("OPENROUTER_API_KEY", "")
# Vorsichtige Annahmen für die Kostengrenze vor dem Aufruf: echte Videolänge (yt-dlp, ohne Herunterladen; sonst 20 Minuten),
# ca. 300 Token je Sekunde (Bild + Ton, Angabe von Google), Antwort höchstens 12.000 Token.
MAX_SEKUNDEN, TOKEN_JE_SEKUNDE, MAX_AUSGABE = 1200, 300, 12000


def videolaenge(url):
    import subprocess
    try:
        r = subprocess.run(["yt-dlp", "--skip-download", "--no-warnings", "--print", "duration", url],
                           capture_output=True, text=True, timeout=120)
        return int(float(r.stdout.strip().splitlines()[-1]))
    except (OSError, ValueError, IndexError, subprocess.SubprocessError):
        return None

AUFTRAG = """Du siehst ein öffentliches YouTube-Video über eine iPhone-App (Vorführung, Test oder Anleitung).
Ziel: Wir bauen eine eigene App mit eigenem Aussehen und wollen nur verstehen, wie der Marktführer aufgebaut ist.
Schreibe auf Deutsch, sachlich, in eigenen Worten. Übernimm keine längeren Texte aus der App, nur kurze Beschriftungen
von Knöpfen und Reitern (in Anführungszeichen). Trenne immer: GESEHEN (im Bild) und GESAGT (nur im Ton erwähnt).
Wenn du etwas nicht sicher erkennst, schreibe „unsicher“. Erfinde nichts.

Gliederung (Markdown):
1. Kopf: App-Name laut Video, Videolänge, Art des Videos, welche Teile der App überhaupt gezeigt werden.
2. Menüleiste: Reiter von links nach rechts mit Beschriftung und Symbol (beschrieben), mit Zeitangabe [mm:ss].
3. Bildschirme in der Reihenfolge des Videos: je Bildschirm Zeitangabe, Name, Inhalt von oben nach unten
   (Elemente, Karten, Listen, Knöpfe), wohin jeder gezeigte Knopf führt.
4. Kernabläufe Schritt für Schritt (z. B. erstes Öffnen/Fragebogen, Hauptaufgabe der App, Ergebnis ansehen,
   Speichern/Sammlung, Teilen): je Schritt Zeitangabe und Zahl der Fingertipps bis zum Ergebnis.
5. Bezahlseite: wann sie erscheint, was frei ist und was nicht, Preise und Probezeit nur wenn sichtbar oder gesagt.
6. Was der Sprecher lobt und was er bemängelt (kurz, mit Zeitangabe).
7. Drei Dinge, die für eine eigene, bessere App am wichtigsten wären (nur aus dem Video abgeleitet).
"""


def holen(pfad):
    req = urllib.request.Request(API + pfad, headers={"Authorization": "Bearer " + SCHLUESSEL})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.loads(r.read())


def guthaben():
    """Restguthaben, wenn der Schlüssel es verraten darf (sonst None); nur zur Beobachtung."""
    for pfad in ("/credits", "/key"):
        try:
            d = holen(pfad).get("data") or {}
        except (OSError, ValueError, urllib.error.HTTPError):
            continue
        if "total_credits" in d:
            return round(float(d["total_credits"]) - float(d.get("total_usage") or 0), 2)
        if d.get("limit_remaining") is not None:
            return round(float(d["limit_remaining"]), 2)
    return None


def modell_waehlen():
    wunsch = os.environ.get("VIDEO_MODELL", "").strip()
    daten = holen("/models")["data"]
    alle = {m["id"]: m for m in daten}
    if wunsch:
        if wunsch not in alle:
            sys.exit(f"Modell {wunsch} gibt es bei OpenRouter nicht")
        return alle[wunsch]
    kand = []
    for m in daten:
        i = m["id"]
        mod = (m.get("architecture") or {}).get("input_modalities") or []
        if not i.startswith("google/gemini") or "video" not in mod or "flash" not in i:
            continue
        if re.search(r"lite|image|tts|live|audio|exp|omni|preview|:", i):
            continue
        kand.append(m)
    if not kand:
        sys.exit("Kein Gemini-Flash-Modell mit Video-Eingabe bei OpenRouter gefunden")
    for m in sorted(kand, key=lambda m: float(m["pricing"]["prompt"])):
        print(f"  Kandidat {m['id']}: {float(m['pricing']['prompt']) * 1e6:.2f} $/Mio ein")
    kand.sort(key=lambda m: m.get("created") or 0, reverse=True)  # das neueste
    return kand[0]


def main():
    url = os.environ.get("VIDEO_URL", "").strip()
    app = re.sub(r"[^A-Za-z0-9äöüÄÖÜß-]", "", os.environ.get("VIDEO_APP", ""))
    name = re.sub(r"[^a-z0-9-]", "", os.environ.get("VIDEO_NAME", "").lower())
    grenze = float(os.environ.get("VIDEO_MAX_USD") or 0.60)
    if not re.match(r"^https://(www\.)?(youtube\.com/(watch\?v=|shorts/)|youtu\.be/)[A-Za-z0-9_-]{6,}", url):
        sys.exit("VIDEO_URL ist kein YouTube-Link")
    if not app or not name or not SCHLUESSEL:
        sys.exit("VIDEO_APP, VIDEO_NAME oder Schlüssel fehlt")

    m = modell_waehlen()
    pin = float(m["pricing"]["prompt"])
    pout = float(m["pricing"]["completion"])
    sek = videolaenge(url) or MAX_SEKUNDEN
    schlimmstenfalls = sek * TOKEN_JE_SEKUNDE * pin + MAX_AUSGABE * pout
    print(f"Videolänge {sek} s")
    print(f"Modell {m['id']}: Eingabe {pin * 1e6:.2f} $/Mio, Ausgabe {pout * 1e6:.2f} $/Mio, "
          f"schlimmstenfalls {schlimmstenfalls:.3f} $ (Grenze {grenze} $)")
    if schlimmstenfalls > grenze:
        sys.exit("Abbruch: Das Video könnte die Grenze überschreiten (kürzeres Video wählen)")
    vorher = guthaben()

    daten = {
        "model": m["id"],
        "messages": [{"role": "user", "content": [
            {"type": "text", "text": AUFTRAG},
            {"type": "video_url", "video_url": {"url": url}},
        ]}],
        "max_tokens": MAX_AUSGABE,
        "provider": {"only": ["google-ai-studio"], "allow_fallbacks": False},
        "usage": {"include": True},
    }
    req = urllib.request.Request(API + "/chat/completions", data=json.dumps(daten).encode(),
                                 headers={"Authorization": "Bearer " + SCHLUESSEL, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=900) as r:
            d = json.loads(r.read())
    except urllib.error.HTTPError as e:
        sys.exit(f"HTTP {e.code}: {e.read()[:500].decode(errors='replace')}")
    if d.get("error"):
        sys.exit(f"Fehler: {str(d['error'])[:500]}")
    antwort = ((d.get("choices") or [{}])[0].get("message") or {}).get("content") or ""
    if not antwort.strip():
        sys.exit("Leere Antwort")
    u = d.get("usage") or {}
    kosten = u.get("cost")
    if kosten is None:
        kosten = (u.get("prompt_tokens", 0) * pin + u.get("completion_tokens", 0) * pout)
    nachher = guthaben()

    jetzt = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    ziel = f"docs/leitbild/videos/{app}"
    os.makedirs(ziel, exist_ok=True)
    kopf = (f"# Video gelesen: {app} / {name}\n\nStand: {jetzt} · Quelle: {url} · Modell: {m['id']} (über OpenRouter, "
            f"Google AI Studio) · Token: {u.get('prompt_tokens')} ein / {u.get('completion_tokens')} aus · "
            f"Kosten: {float(kosten):.3f} $\n\nBeschreibung eines KI-Modells, noch nicht gegengeprüft. Nur als Hinweis "
            f"für `Apps/{app}/LEITBILD.md`; vor Übernahme mit App-Store-Bildern oder Hilfeseiten abgleichen. "
            f"Nichts davon wörtlich in die App übernehmen.\n\n---\n\n")
    open(f"{ziel}/{name}.md", "w").write(kopf + antwort.strip() + "\n")
    zeile = (f"| {jetzt} | {app} | {name} | {m['id']} | {u.get('prompt_tokens')} | {u.get('completion_tokens')} | "
             f"{float(kosten):.3f} $ | {'' if nachher is None else f'{nachher:.2f} $'} |\n")
    kp = "docs/leitbild/videos/kosten.md"
    if not os.path.exists(kp):
        open(kp, "w").write("# Kosten „Video lesen“\n\nEine Zeile je Video. Restguthaben nur, wenn der Schlüssel es "
                            "anzeigt.\n\n| Zeit | App | Video | Modell | Token ein | Token aus | Kosten | "
                            "Restguthaben |\n|---|---|---|---|---|---|---|---|\n")
    open(kp, "a").write(zeile)
    print(f"Fertig: {ziel}/{name}.md, Kosten {float(kosten):.3f} $, Guthaben vorher {vorher}, nachher {nachher}")


if __name__ == "__main__":
    main()
