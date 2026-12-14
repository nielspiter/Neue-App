#!/usr/bin/env python3
"""Fasst je Ordner alle video-*.md zu ZUSAMMENFASSUNG.md zusammen (nur Text an Gemini).
Aufruf: zusammen.py <repo-wurzel> [ordner ...]"""
import json, os, sys, glob, time, urllib.request, urllib.error, re
ROOT = sys.argv[1]; BASE = os.path.join(ROOT, "docs/leitbild/videos")
MODEL = os.environ.get("MODEL", "gemini-3.5-flash")
ordner = sys.argv[2:] or sorted(d for d in os.listdir(BASE) if os.path.isdir(os.path.join(BASE, d)))
auftr = open(os.path.join(BASE, "auftraege.md")).read()
FRAGE = """Unten stehen maschinelle Auswertungen mehrerer YouTube-Videos zur Leitbild-App eines App-Projekts.
Fasse sie zu EINER Leitbild-Beschreibung zusammen, auf Deutsch, Markdown, sachlich. Nur was in den Auswertungen steht; Widersprüche zwischen
Videos benennen (mit Video-Nr. und Zeitmarke); ältere gegen neuere Fassung abwägen (neuere gilt). Keine Erfindungen.

Auftrag des Projekt-Chats:
{auftrag}

Aufbau:
## Kurzurteil (3 Sätze)
## Menüleiste (Tabelle: Position, Name original, deutsch, Inhalt; Quelle Video-Nr.)
## Startseite (von oben nach unten)
## Kernabläufe (je Ablauf nummerierte Schritte, Zahl der Tipps, Quelle)
## Weitere Bildschirme (je Punkt des Auftrags)
## Einstieg und Bezahlseite (wann, Stufen, Preise mit Währung, Testzeit, Gratis-Grenze; Quelle)
## Stärken und Beschwerden laut Videos
## Empfehlungen für unsere App (5–10 Punkte, eigene Gestaltung, nichts kopieren)
## Lücken (was kein Video zeigt)

Auswertungen:
{texte}
"""
BACKEND = os.environ.get("BACKEND", "vertex")  # vertex = Google Cloud (Rechnungskonto), studio = AI Studio (Vorauszahlung)
def gemini_anfrage(text, video=None, timeout=900):
    """Gibt (antworttext, tokens_ein, tokens_aus) zurück; wirft urllib.error.HTTPError weiter."""
    if BACKEND == "vertex":
        parts = [{"text": text}] + ([{"fileData": {"mimeType": "video/*", "fileUri": video}}] if video else [])
        body = {"contents": [{"role": "user", "parts": parts}]}
        req = urllib.request.Request(f"https://aiplatform.googleapis.com/v1/publishers/google/models/{MODEL}:generateContent",
            data=json.dumps(body).encode(), headers={"Content-Type": "application/json", "x-goog-api-key": "proxy-injected"})
        with urllib.request.urlopen(req, timeout=timeout) as r:
            d = json.load(r)
        txt = "".join(p.get("text", "") for p in d["candidates"][0]["content"]["parts"] if not p.get("thought"))
        u = d.get("usageMetadata", {})
        return txt, u.get("promptTokenCount", 0), u.get("candidatesTokenCount", 0) + u.get("thoughtsTokenCount", 0)
    content = text if not video else [{"type": "text", "text": text}, {"type": "image_url", "image_url": {"url": video}}]
    body = {"model": MODEL, "messages": [{"role": "user", "content": content}]}
    req = urllib.request.Request("https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
        data=json.dumps(body).encode(), headers={"Content-Type": "application/json", "Authorization": "Bearer proxy-injected"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        d = json.load(r)
    u = d.get("usage", {})
    return d["choices"][0]["message"]["content"], u.get("prompt_tokens", 0), u.get("completion_tokens", 0)

for o in ordner:
    files = sorted(glob.glob(os.path.join(BASE, o, "video-*.md")))
    if not files: continue
    m = re.search(r"## 2026\S* \| (.+?) \(Ordner " + o + r"[^)]*\) \| .+?\n(.*?)\n\|", auftr, re.S)
    auftrag = m.group(2).strip() if m else ""
    if not auftrag:
        for b in re.split(r"\n(?=## )", auftr):
            if f"docs/leitbild/videos/{o}/" in b:
                auftrag = b.split("\n|")[0]; break
    texte = "\n\n---\n\n".join(open(f).read() for f in files)
    frage = FRAGE.format(auftrag=auftrag, texte=texte)
    for v in range(4):
        try:
            antwort, pin, pout = gemini_anfrage(frage)
            with open(os.path.join(BASE, o, "ZUSAMMENFASSUNG.md"), "w") as f:
                f.write(f"# Leitbild aus Videos: {o}\n\nGrundlage: {len(files)} Video-Auswertungen in diesem Ordner (video-NN-*.md). "
                        f"Zusammengefasst {time.strftime('%Y-%m-%d %H:%M UTC', time.gmtime())} mit {MODEL}. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.\n\n")
                f.write(antwort.strip() + "\n")
            with open(os.path.join(BASE, "kosten.csv"), "a") as f:
                f.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())},{o},Z,zusammenfassung,{MODEL},{pin},{pout}\n")
            print(o, "ok", pin, pout, flush=True); break
        except urllib.error.HTTPError as e:
            print(o, "HTTP", e.code, e.read().decode()[:200], flush=True); time.sleep(30 * (v + 1))
        except Exception as e:
            print(o, repr(e), flush=True); time.sleep(20)
