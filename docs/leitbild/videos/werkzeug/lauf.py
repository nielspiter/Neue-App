#!/usr/bin/env python3
"""Wertet alle Videos aus docs/leitbild/videos/auftraege.md mit Gemini aus.
Aufruf: lauf.py <repo-wurzel> [ordner ...]  (ohne Ordner: alle)."""
import json, re, sys, time, urllib.request, urllib.error, os, concurrent.futures as cf

ROOT = sys.argv[1]
NUR = set(sys.argv[2:])
MODEL = os.environ.get("MODEL", "gemini-3.5-flash")
BASE = os.path.join(ROOT, "docs/leitbild/videos")
LOG = os.path.join(BASE, "kosten.csv")

def bloecke(datei):
    """Liefert (app, ordner, leitbild, auftrag, tabellenzeilen) je Block mit '## '-Kopf.
    Ordner aus '(Ordner X…)' im Kopf, sonst aus 'Ablage: docs/leitbild/videos/X/'."""
    if not os.path.exists(datei):
        return []
    out = []
    for b in re.split(r"\n(?=## )", open(datei).read()):
        if not b.startswith("## "):
            continue
        kopf = b.splitlines()[0][3:]
        m = re.search(r"\(Ordner (\w+)", kopf) or re.search(r"Ablage: `?docs/leitbild/videos/(\w+)/", b)
        if not m:
            continue
        ordner = m.group(1)
        teile = [t.strip() for t in kopf.split("|")]
        app = re.sub(r"\s*\(Ordner.*?\)", "", teile[1] if len(teile) > 1 else teile[0]).strip()
        leitbild = teile[2] if len(teile) > 2 else kopf
        teil = b.split("\n|")[0]
        auftrag = "\n".join(teil.splitlines()[1:]).strip()
        rows = [l for l in b.splitlines() if l.startswith("|") and "youtube.com" in l]
        out.append((app, ordner, leitbild, auftrag, rows))
    return out

NURDATEI = os.environ.get("AUFTRAG_DATEI")  # z. B. meinungen.md: nur diese Liste
alle = bloecke(os.path.join(BASE, NURDATEI or "auftraege.md"))
ursprung = {o: (a, l, t) for a, o, l, t, _ in alle if t}
alle += [(a, o, l, (ursprung.get(o, ("", "", ""))[2] + "\n" + t).strip(), r)
         for a, o, l, t, r in ([] if NURDATEI else bloecke(os.path.join(BASE, "nachsuche.md")))]
jobs = []
for app, ordner, leitbild, auftrag, rows in alle:
    if NUR and ordner not in NUR:
        continue
    for r in rows:
        cells = [c.strip() for c in r.strip("|").split("|")]
        nr = cells[0]
        url = next(c for c in cells if "youtube.com" in c)
        idx = cells.index(url)
        titel = cells[1]
        wozu = cells[idx + 1] if idx + 1 < len(cells) else ""
        vid = re.search(r"(?:v=|shorts/)([\w-]+)", url).group(1)
        jobs.append(dict(app=app, ordner=ordner, leitbild=leitbild, auftrag=auftrag, nr=nr, url=url, titel=titel, wozu=wozu, vid=vid))

FRAGE = """Du wertest ein öffentliches YouTube-Video für eine Produktrecherche aus (App-Entwicklung, eigene App mit eigenem Aussehen; nichts wird kopiert).
App-Projekt: {app}. Leitbild-App(s): {leitbild}.
Video Nr. {nr}: „{titel}“ – wozu es dient: {wozu}.

Auftrag des Projekt-Chats (bitte alle Punkte abarbeiten, die im Video vorkommen):
{auftrag}

Regeln:
- Antworte auf Deutsch, sachlich, in Markdown.
- Nur beschreiben, was im Video wirklich zu sehen oder zu hören ist. Was nicht vorkommt: „nicht im Video“. Nichts erfinden, nichts aus Allgemeinwissen ergänzen. Bei Unsicherheit „(unsicher)“ dazuschreiben.
- Zu jeder Angabe die Zeitmarke (mm:ss).
- Wörtliche Bildschirm-Texte (Reiternamen, Knöpfe, Überschriften) in Anführungszeichen in der Originalsprache, dahinter deutsche Bedeutung.
- Bei Abläufen jeden Schritt nummerieren und die Zahl der Tipps zählen (geschätzt, wenn nicht eindeutig).
- Preise genau mit Währung und Zeitraum, wie gezeigt.

Aufbau der Antwort:
## Steckbrief
Länge, Sprache, Art (Rundgang/Test/Werbung/Vergleich), sichtbares Datum oder App-Fassung, Gerät (iPhone/Android/Web), welche App(s) gezeigt werden.
## Prüfung
Die ersten drei sichtbaren Dinge mit Zeitmarke (damit klar ist, dass das richtige Video ausgewertet wurde).
## Befunde
Je Punkt des Auftrags eine Unterüberschrift mit den Befunden.
## Was für unsere App wichtig ist
3–7 Stichpunkte: Muster, Stärken, Schwächen, Beschwerden, die man beim Nachbauen der Menüführung beachten sollte.
"""

BACKEND = os.environ.get("BACKEND", "auto")  # auto = erst vertex (Cloud-Guthaben), sonst studio (AI-Studio-Vorauszahlung); siehe _waehle_backend()
def _waehle_backend():
    """Probiert vertex, dann studio mit einer Mini-Anfrage; nimmt den ersten, der antwortet."""
    global BACKEND
    if BACKEND != "auto":
        return
    for b in ("vertex", "studio"):
        BACKEND = b
        try:
            gemini_anfrage("Antworte nur: OK", timeout=60)
            print("Backend:", b, flush=True)
            return
        except Exception as e:
            print("Backend", b, "geht nicht:", str(e)[:120], flush=True)
    raise SystemExit("Kein Gemini-Zugang (vertex und studio abgelehnt) – nichts gestartet.")

def gemini_anfrage(text, video=None, timeout=900):
    """Gibt (antworttext, tokens_ein, tokens_aus) zurück; wirft urllib.error.HTTPError weiter."""
    if BACKEND == "vertex":
        parts = [{"text": text}] + ([{"fileData": {"mimeType": "video/*", "fileUri": video}}] if video else [])
        body = {"contents": [{"role": "user", "parts": parts}]}  # Inhaber 14.12.: volle Qualität, KEIN gekürztes „Nachdenken“ (thinkingLevel nicht senken)
        req = urllib.request.Request(f"https://aiplatform.googleapis.com/v1/publishers/google/models/{MODEL}:generateContent",
            data=json.dumps(body).encode(), headers={"Content-Type": "application/json", "x-goog-api-key": "proxy-injected"})
        with urllib.request.urlopen(req, timeout=timeout) as r:
            d = json.load(r)
        txt = "".join(p.get("text", "") for p in d["candidates"][0]["content"]["parts"] if not p.get("thought"))
        u = d.get("usageMetadata", {})
        return txt, u.get("promptTokenCount", 0), u.get("candidatesTokenCount", 0) + u.get("thoughtsTokenCount", 0)
    return _studio(text, video, timeout)

def _studio(text, video, timeout):
    content = text if not video else [{"type": "text", "text": text}, {"type": "image_url", "image_url": {"url": video}}]
    body = {"model": MODEL, "messages": [{"role": "user", "content": content}]}
    req = urllib.request.Request("https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
        data=json.dumps(body).encode(), headers={"Content-Type": "application/json", "Authorization": "Bearer proxy-injected"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        d = json.load(r)
    u = d.get("usage", {})
    return d["choices"][0]["message"]["content"], u.get("prompt_tokens", 0), u.get("completion_tokens", 0)

def kosten_usd():
    try:
        import csv
        r = list(csv.DictReader(open(LOG)))
        return sum(int(x["tokens_ein"]) * 2.0e-6 + int(x["tokens_aus"]) * 12.0e-6 for x in r)
    except Exception:
        return 0.0


def hinweis_guthaben(grund):
    """Schreibt (einmal) einen Hinweis an den Inhaber auf die Projektseite (Steuerung überträgt ihn)."""
    pfad = os.path.join(ROOT, "koordination/projektseite/fragen/videos-gemini-guthaben.json")
    try:
        if os.path.exists(pfad) and json.load(open(pfad)).get("status") == "offen":
            return
        os.makedirs(os.path.dirname(pfad), exist_ok=True)
        json.dump({
            "id": "videos-gemini-guthaben", "projekt": "videos", "art": "hinweis",
            "frage": "Das Gemini-Guthaben für die Video-Auswertung ist aufgebraucht" + (" (Kostenbremse: 10 € Reserve erreicht)" if grund == "bremse" else "") + ". Möchten Sie nachladen?",
            "warum": "Ohne Guthaben stehen die Video-Auswertungen aller Apps still (Variante C: 45 Marktführer + 15 Nr. 2 + 15 Nr. 3). Stand und Kosten: docs/leitbild/videos/UEBERGABE.md und kosten.csv.",
            "optionen": ["Nachgeladen", "Nicht nachladen – mit dem Vorhandenen fertig machen", "Ich brauche Hilfe"],
            "empfehlung": 0,
            "anleitung": [
                "Am Mac in Chrome einen neuen Tab öffnen (Cmd + T), oben aistudio.google.com/projects eintippen, Enter.",
                "Mit dem Google-Konto anmelden, mit dem Sie bisher bezahlt haben.",
                "In der Zeile des Projekts, zu dem der API-Schlüssel gehört (Seite aistudio.google.com/apikey zeigt Schlüssel und Projektnamen), auf die Abrechnung („Billing“) klicken.",
                "Guthaben hinzufügen („Add credits“), Betrag eingeben, bestätigen. Kontrolle: das neue Guthaben steht auf derselben Seite.",
                "Hier „Nachgeladen“ wählen; der Videos-Chat macht beim nächsten Wecken automatisch weiter."
            ],
            "prio": 1, "status": "offen", "quelle": "docs/leitbild/videos/werkzeug/lauf.py (automatischer Hinweis)",
            "erstellt": time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}, open(pfad, "w"), ensure_ascii=False, indent=1)
    except Exception:
        pass

CAP = float(os.environ.get("CAP_USD", "0") or 0)  # Kostenbremse (Schätzung nach kosten.csv); 0 = aus
ZIEL = int(os.environ.get("ZIEL", "0") or 0)       # höchstens so viele ausgewertete Videos je Ordner; 0 = alle

def call(job):
    out = os.path.join(BASE, job["ordner"], f"video-{int(job['nr']):02d}-{job['vid']}.md")
    if os.path.exists(out):
        return job, "schon da", 0, 0
    if CAP and kosten_usd() >= CAP:
        hinweis_guthaben("bremse")
        return job, "Kostenbremse", 0, 0
    if ZIEL and len([f for f in os.listdir(os.path.join(BASE, job["ordner"])) if f.startswith("video-")] if os.path.isdir(os.path.join(BASE, job["ordner"])) else []) >= ZIEL:
        return job, "Ziel erreicht", 0, 0
    prompt = FRAGE.format(**job)
    last = ""
    for versuch in range(5):
        try:
            txt, pin, pout = gemini_anfrage(prompt, job["url"])
            os.makedirs(os.path.dirname(out), exist_ok=True)
            with open(out, "w") as f:
                f.write(f"# {job['app']} · Video {job['nr']}: {job['titel']}\n\n")
                f.write(f"Link: {job['url']} · Zweck: {job['wozu']} · ausgewertet {time.strftime('%Y-%m-%d %H:%M UTC', time.gmtime())} "
                        f"mit {MODEL} (Google, Video direkt über den Link) · Tokens {pin} ein / {pout} aus.\n"
                        f"Hinweis: Maschinelle Auswertung; Zeitmarken und wörtliche Texte vor Übernahme ins Soll stichprobenartig prüfen. Keine Bilder, Logos oder Texte des Leitbilds übernehmen.\n\n")
                f.write(txt.strip() + "\n")
            with open(LOG, "a") as f:
                f.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())},{job['ordner']},{job['nr']},{job['vid']},{MODEL},{pin},{pout}\n")
            return job, "ok", pin, pout
        except urllib.error.HTTPError as e:
            last = f"HTTP {e.code}: {e.read().decode()[:300]}"
            if e.code == 402:
                hinweis_guthaben("leer")
                break
            if e.code in (429, 500, 502, 503, 504):
                time.sleep(30 * (versuch + 1)); continue
            break
        except Exception as e:
            last = repr(e); time.sleep(20); continue
    with open(os.path.join(BASE, "fehler.log"), "a") as f:
        f.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} {job['ordner']} {job['nr']} {job['url']} {last}\n")
    return job, "FEHLER " + last[:200], 0, 0

if not os.path.exists(LOG):
    open(LOG, "w").write("zeit,ordner,nr,video,modell,tokens_ein,tokens_aus\n")
print(f"{len(jobs)} Videos", flush=True)
# Reihenfolge: Ordner mit den wenigsten fertigen Videos zuerst, rundenweise je ein Video je Ordner
def fertig(o):
    d = os.path.join(BASE, o)
    return len([f for f in os.listdir(d) if f.startswith("video-")]) if os.path.isdir(d) else 0
gruppen = {}
for j in jobs:
    gruppen.setdefault(j["ordner"], []).append(j)
reihen = sorted(gruppen.values(), key=lambda g: fertig(g[0]["ordner"]))
jobs = [g[i] for i in range(max([len(g) for g in reihen] or [0])) for g in reihen if i < len(g)]
_waehle_backend()
with cf.ThreadPoolExecutor(int(os.environ.get("PAR", "6"))) as ex:
    for job, st, pin, pout in ex.map(call, jobs):
        print(job["ordner"], job["nr"], job["vid"], st, pin, pout, flush=True)
