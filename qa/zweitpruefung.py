#!/usr/bin/env python3
"""Zweitprüfung durch ein zweites KI-Modell (OpenAI).

Schickt die Bildschirmfotos einer App zusammen mit Soll-Konzept und Messlatte an OpenAI und legt die
Kritik als Bericht nach docs/qualitaet/zweitpruefung/<App>.md. Das zweite Modell prüft nur; gebaut wird
woanders. Jeder Befund muss vor der Umsetzung am Foto gegengeprüft werden (siehe docs/SCHLEIFE.md).

Aufruf: python3 qa/zweitpruefung.py App1 App2 ...   (braucht OPENAI_API_KEY)
Kostenbremse: höchstens MAX_APPS Apps je Lauf, höchstens MAX_FOTOS Fotos je App, Fotos in kleiner Auflösung.
"""
import base64, datetime, glob, json, os, sys, urllib.error, urllib.request

MAX_APPS = 12
MAX_FOTOS = 10
# Standard: gpt-6.2-sol (alle Apps). Für die Fokus-Gruppe und strittige Fälle ZWEIT_MODELL=gpt-6.2-astra setzen.
MODELLE = [os.environ.get("ZWEIT_MODELL", "gpt-6.2-sol"), "gpt-5.4", "gpt-5.4-mini"]
# Grobe Obergrenze für das Kostenprotokoll (US-Dollar je Million Token), bewusst hoch angesetzt.
# Stand Preisseite 2026-11-28: Astra 8/40, Sol 2/10. Unbekannte Modelle rechnen mit dem teuersten Satz.
PREISE = {"gpt-6.2-astra": (8.0, 40.0), "gpt-6.2-sol": (2.0, 10.0), "gpt-5.4": (5.0, 20.0), "gpt-5.4-mini": (5.0, 20.0)}

AUFTRAG = """Du bist ein strenger, unabhängiger Prüfer für iPhone-Apps und bewertest die App "{app}".
Du bekommst: Bildschirmfotos der App, ihr Soll-Konzept oder ihren Steckbrief und die gemeinsame Messlatte.
Antworte auf Deutsch in einfacher Sprache, als Markdown, genau in dieser Gliederung:

## Gesamturteil (2 Sätze, Note 1 bis 10 im Vergleich zu den besten Apps der Nische)
## Die 5 größten Schwächen (je: was, auf welchem Foto zu sehen, warum es Nutzer stört, Vorschlag)
## Was fehlt gegenüber dem Soll-Konzept
## Bezahlseite: ehrlich und klar? (Preis, Zeitraum, Testphase, Schließen, Wiederherstellen)
## Apple-Risiken (mögliche Ablehnungsgründe)
## Was gut ist und bleiben soll (höchstens 3 Punkte)
## Übertragbar auf andere Foto-KI-Apps (höchstens 3 Lehren)

Regeln: Nenne nur, was du auf den Fotos wirklich siehst, und nenne den Dateinamen. Wenn du etwas nicht
beurteilen kannst, schreibe "nicht zu sehen". Keine Höflichkeitsfloskeln."""


def lies(pfad, grenze=6000):
    try:
        with open(pfad, encoding="utf-8") as f:
            return f.read()[:grenze]
    except OSError:
        return ""


def fotos_fuer(app):
    treffer = sorted(glob.glob(f"docs/qualitaet/{app}/*.jpg")) or sorted(glob.glob(f"docs/screenshots/{app}-*.jpg"))
    return treffer[:MAX_FOTOS]


def frage(app, fotos):
    soll = lies(f"Apps/{app}/SOLL.md") or lies(f"Apps/{app}/APP.md")
    text = (AUFTRAG.format(app=app) + "\n\n# Soll-Konzept oder Steckbrief\n" + (soll or "nicht vorhanden")
            + "\n\n# Gemeinsame Messlatte\n" + (lies("docs/MESSLATTE.md", 8000) or "noch nicht vorhanden")
            + "\n\n# Dateinamen der Fotos in dieser Reihenfolge\n" + "\n".join(os.path.basename(f) for f in fotos))
    inhalt = [{"type": "text", "text": text}]
    for f in fotos:
        with open(f, "rb") as h:
            b64 = base64.b64encode(h.read()).decode()
        inhalt.append({"type": "image_url", "image_url": {"url": f"data:image/jpeg;base64,{b64}", "detail": "low"}})
    letzter = None
    for modell in MODELLE:
        body = json.dumps({"model": modell, "messages": [{"role": "user", "content": inhalt}],
                           "max_completion_tokens": 2500}).encode()
        req = urllib.request.Request("https://api.openai.com/v1/chat/completions", data=body, headers={
            "Authorization": "Bearer " + os.environ["OPENAI_API_KEY"], "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=180) as r:
                d = json.load(r)
            return modell, d["choices"][0]["message"]["content"], d.get("usage", {})
        except urllib.error.HTTPError as e:
            letzter = f"{modell}: HTTP {e.code} {e.read()[:300].decode(errors='replace')}"
            print("Fehlversuch", letzter, file=sys.stderr)
    raise SystemExit("Kein Modell erreichbar: " + str(letzter))


def main():
    apps = [a.strip() for a in sys.argv[1:] if a.strip() and not a.startswith("#")][:MAX_APPS]
    heute = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    os.makedirs("docs/qualitaet/zweitpruefung", exist_ok=True)
    summe, n = 0.0, 0
    for app in apps:
        fotos = fotos_fuer(app)
        if not fotos:
            print(f"{app}: keine Bildschirmfotos gefunden, übersprungen")
            continue
        modell, antwort, usage = frage(app, fotos)
        preis_ein, preis_aus = PREISE.get(modell, (8.0, 40.0))
        kosten = usage.get("prompt_tokens", 0) / 1e6 * preis_ein + usage.get("completion_tokens", 0) / 1e6 * preis_aus
        summe += kosten
        n += 1
        with open(f"docs/qualitaet/zweitpruefung/{app}.md", "w", encoding="utf-8") as f:
            f.write(f"# Zweitprüfung {app}\n\nStand: {heute} · Modell: {modell} · Fotos: {len(fotos)} · "
                    f"geschätzte Kosten: {kosten:.3f} $\n\nDiese Befunde stammen von einem zweiten KI-Modell und "
                    f"sind noch nicht gegengeprüft.\n\n{antwort}\n")
        print(f"{app}: fertig ({modell}, ca. {kosten:.3f} $)")
    if n:
        pfad = "docs/qualitaet/kosten.md"
        if not os.path.exists(pfad):
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("# Kostenprotokoll OpenAI-Testläufe (Deckel: 10 € im Monat insgesamt)\n\n"
                        "| Datum | Zweck | Aufrufe | geschätzt |\n| --- | --- | --- | --- |\n")
        with open(pfad, "a", encoding="utf-8") as f:
            f.write(f"| {heute} | Zweitprüfung Bildschirmfotos | {n} | {summe:.2f} $ |\n")


if __name__ == "__main__":
    main()
