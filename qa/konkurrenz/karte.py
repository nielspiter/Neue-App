#!/usr/bin/env python3
"""Konkurrenz-Karte: Funktions- und Menükarte einer fremden App aus öffentlichen Quellen, mit günstigen Modellen.

Ablauf je App (Auftrag: konkurrenz/auftrag.json):
  1. Sammeln ohne KI: Store-Eintrag (iTunes lookup), Hilfe-Seiten (begrenzter Rundgang innerhalb eines Präfixes).
  2. Text-Karte: günstiges Textmodell liest Store + Hilfe-Seiten.
  3. Video-Karte: Gemini sieht YouTube-Rundgänge direkt (über OpenRouter, Anbieter Google AI Studio).
  4. Zusammenführen zu einer Karte im festen Format: konkurrenz/<app>/karte.md
  5. Wahlweise: Karte nur „aus dem Gedächtnis“ (Test) und Abgleich mit einer Referenzliste.
Kostengrenze: max_usd je Lauf (harte Grenze, gezählt aus usage.cost von OpenRouter). Rohtexte der Quellen werden
nicht ins Repo gelegt (fremde Texte), nur unsere Karten und Zahlen.
"""
import html
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.error
import urllib.request
from collections import deque
from datetime import datetime, timezone

WURZEL = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUFTRAG = os.path.join(WURZEL, "konkurrenz", "auftrag.json")
UA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
KOSTEN = []


def hole(url, timeout=30):
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "de,en;q=0.8"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", "replace")


def text_aus_html(h):
    h = re.sub(r"(?is)<(script|style|noscript|svg|nav|footer|header)[^>]*>.*?</\1>", " ", h)
    h = re.sub(r"(?i)<br\s*/?>|</(p|li|h[1-6]|div|tr)>", "\n", h)
    t = html.unescape(re.sub(r"<[^>]+>", " ", h))
    t = re.sub(r"[ \t\r\f\v]+", " ", t)
    return re.sub(r"\n\s*\n+", "\n", t).strip()


def rundgang(start, praefix, max_seiten, nur_artikel=None):
    """Breitensuche ab start, nur Links mit praefix. Gibt [(url, titel, text)] der Artikel zurück."""
    gesehen, schlange, artikel, abrufe = {start}, deque([start]), [], 0
    while schlange and len(artikel) < max_seiten and abrufe < max_seiten * 3:
        url = schlange.popleft()
        try:
            h = hole(url)
        except Exception as e:  # noqa: BLE001
            print(f"  übersprungen {url}: {e}")
            continue
        abrufe += 1
        titel = re.search(r"(?is)<title>(.*?)</title>", h)
        if not nur_artikel or nur_artikel in url:
            artikel.append((url, html.unescape(titel.group(1)).strip() if titel else url, text_aus_html(h)[:4000]))
        for link in re.findall(r'href="([^"#]+)"', h):
            voll = urllib.parse.urljoin(url, html.unescape(link)).split("?")[0]
            if voll.startswith(praefix) and voll not in gesehen:
                gesehen.add(voll)
                schlange.append(voll)
        time.sleep(0.3)
    return artikel


def store(app):
    sid, land = app.get("store_id"), app.get("land", "us")
    if not sid:
        return ""
    try:
        d = json.loads(hole(f"https://itunes.apple.com/lookup?id={sid}&country={land}"))["results"][0]
    except Exception as e:  # noqa: BLE001
        return f"(Store-Eintrag nicht abrufbar: {e})"
    felder = ["trackName", "sellerName", "price", "averageUserRating", "userRatingCount", "version",
              "currentVersionReleaseDate", "primaryGenreName", "releaseNotes", "description"]
    return "\n".join(f"{k}: {d.get(k)}" for k in felder)


def ki(modell, inhalt, max_tokens=12000):
    if sum(KOSTEN) >= GRENZE:
        raise RuntimeError(f"Kostengrenze {GRENZE} $ erreicht")
    daten = {"model": modell, "messages": [{"role": "user", "content": inhalt}], "max_tokens": max_tokens,
             "usage": {"include": True}, "temperature": 0.2}
    if "google/" in modell:
        daten["provider"] = {"order": ["google-ai-studio"], "allow_fallbacks": False}
    else:
        daten["reasoning"] = {"enabled": False}  # Nachdenken frisst sonst die Ausgabe-Grenze
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(daten).encode(),
                                 headers={"Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"],
                                          "Content-Type": "application/json"})
    t0 = time.time()
    try:
        with urllib.request.urlopen(req, timeout=900) as r:
            d = json.loads(r.read())
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code}: {e.read().decode('utf-8', 'replace')[:400]}") from None
    if d.get("error"):
        raise RuntimeError(str(d["error"])[:500])
    u = d.get("usage") or {}
    KOSTEN.append(float(u.get("cost") or 0))
    antwort = (d["choices"][0]["message"].get("content") or "").strip()
    print(f"  {modell}: {u.get('prompt_tokens')} ein / {u.get('completion_tokens')} aus, {u.get('cost')} $, "
          f"{time.time() - t0:.0f} s")
    return antwort, u


FORMAT = """Antworte auf Deutsch, in kurzen, einfachen Sätzen, als Markdown in GENAU diesem Format:

## 1. Steckbrief
(Hersteller, Plattformen, Preise und Probezeit, Bewertungen – nur was belegt ist)

## 2. Menükarte
(Baum: Hauptreiter der unteren Leiste bzw. Hauptbereiche, darunter je die Unterseiten und wichtigen Knöpfe.
 Einrückung mit „-“. Unbekanntes als „(unbekannt)“ markieren, nicht raten.)

## 3. Funktionen
| Nr | Bereich | Funktion (eigene Worte) | Wo in der App | Beleg | sicher? |
|---|---|---|---|---|---|
(Bereiche: Einstieg/Fragebogen, Bezahlseite, Startseite, Erfassen, Ergebnis/Bearbeiten, Verlauf/Statistik,
 Ziele/Plan, Einstellungen, Teilen/Export, Geräte/Verbindungen, Sonstiges. Beleg = Quellen-Kürzel.
 sicher? = ja / unsicher. Jede einzelne Funktion eine Zeile. So vollständig wie möglich.)

## 4. Bezahlschranke
(Was ist gratis, was nur im Abo, wann erscheint die Bezahlseite)

## 5. Was die Quellen NICHT zeigen
(konkrete Lücken: Unterseiten, Einstellungen, leere Zustände, Fehlerfälle, Abläufe)

## 6. Kurze Filmliste
(Höchstens 8 Punkte: was ein Mensch mit eigenem Konto noch abfilmen sollte, je mit „Weg in der App“ und Grund)

Regeln: Nichts erfinden. Was nicht in den Quellen steht, gehört nicht in Abschnitt 3. Keine langen Zitate.
"""


def karte_text(app, quellen, modell):
    """In Paketen: je Paket nur Funktionszeilen (sonst kürzt das Modell), danach eine Karte mit allen Zeilen."""
    pakete, rest = [], quellen
    while rest:
        schnitt = rest.rfind("\n## Q", 0, 30000) if len(rest) > 30000 else len(rest)
        schnitt = schnitt if schnitt > 0 else min(len(rest), 30000)
        pakete.append(rest[:schnitt])
        rest = rest[schnitt:]
    zeilen = []
    for i, p in enumerate(pakete, 1):
        a, _ = ki(modell, f"Liste JEDE einzelne Funktion, Einstellung, Option und jeden Bildschirm der App „{app['name']}“, "
                          f"die in diesen Quellen vorkommen, als Tabellenzeilen | Bereich | Funktion (eigene Worte) | Wo in "
                          f"der App | Beleg |. Lieber zu fein als zu grob: jede Option eine eigene Zeile. Nichts erfinden. "
                          f"Deutsch. Nur die Tabelle.\n\n# QUELLEN (Paket {i}/{len(pakete)})\n\n{p}", 12000)
        zeilen.append(a)
    roh = "\n".join(zeilen)
    return ki(modell, f"Erstelle eine Funktions- und Menükarte der App „{app['name']}“. Grundlage sind diese Funktionszeilen "
                      f"aus Hilfe-Seiten und Store. Übernimm in Abschnitt 3 ALLE Zeilen, nur echte Doppelungen zusammenlegen. "
                      f"\n\n{FORMAT}\n\n# FUNKTIONSZEILEN\n\n{roh}\n\n# STORE\n\n{quellen[:6000]}", max_tokens=30000)


def karte_video(app, vid, modell):
    inhalt = [{"type": "text", "text": f"Dieses YouTube-Video zeigt die App „{app['name']}“. Sieh es vollständig an. "
                                       f"Beschreibe JEDEN gezeigten Bildschirm (Name, Weg dorthin, sichtbare Elemente, "
                                       f"Knöpfe, Reiter) und jeden gezeigten Ablauf. Beleg-Kürzel: V-{vid} mit Minute.\n\n"
                                       + FORMAT + "\n## 7. Bildschirmliste\n(JEDER im Video sichtbare, "
                                       "unterscheidbare Bildschirm genau einmal, nummeriert: Nr | Name | Weg dorthin | "
                                       "Minute. Auch Auswahlblätter und Dialoge. Am Ende: Gesamtzahl.)"},
              {"type": "video_url", "video_url": {"url": f"https://www.youtube.com/watch?v={vid}"}}]
    return ki(modell, inhalt, max_tokens=16000)


def gedaechtnis(app, modell):
    return ki(modell, f"Erstelle aus deinem Wissen (ohne Quellen) eine Funktions- und Menükarte der App "
                      f"„{app['name']}“. Beleg-Kürzel: „Gedächtnis“.\n\n{FORMAT}")


def zusammen(app, teile, modell):
    return ki(modell, f"Führe diese Teilkarten der App „{app['name']}“ zu EINER Karte zusammen. Doppelte Zeilen "
                      f"zusammenlegen, Belege behalten, Widersprüche als unsicher markieren.\n\n{FORMAT}\n\n"
                      + "\n\n".join(f"# TEILKARTE {n}\n\n{t}" for n, t in teile), max_tokens=16000)


def abgleich(karte, referenz, modell):
    zeilen = [z for z in referenz.splitlines() if re.match(r"^\d+\. ", z)]
    mitte = len(zeilen) // 2
    gesamt, werte_alle = {"j": 0, "t": 0, "n": 0}, 0
    for teil in (zeilen[:mitte], zeilen[mitte:]):
        z, n = abgleich_teil(karte, "\n".join(teil), modell)
        for k in gesamt:
            gesamt[k] += z[k]
        werte_alle += n
    return gesamt, werte_alle


def abgleich_teil(karte, referenz, modell):
    frage = ("Unten stehen eine REFERENZLISTE nummerierter Funktionen und eine KARTE. Prüfe für JEDE Nummer der "
             "Referenz, ob die Karte diese Funktion enthält: j (ja, klar enthalten), t (teilweise/ungenau), n (nein). "
             "Antworte NUR mit JSON: {\"1\":\"j\",\"2\":\"n\",...} für alle Nummern.\n\n# REFERENZ\n"
             f"{referenz}\n\n# KARTE\n{karte}")
    antwort, _ = ki(modell, frage, max_tokens=6000)
    m = re.search(r"\{.*\}", antwort, re.S)
    werte = json.loads(m.group(0)) if m else {}
    z = {k: sum(1 for v in werte.values() if v == k) for k in "jtn"}
    return z, len(werte)


def nische(n, tm, vm):
    """Übersicht einer Nische: Web-Suche (OpenRouter-Websuche) + Übersichts-Videos, Ergebnis eine Konkurrenten-Liste."""
    teile = []
    for q in n.get("suche", []):
        daten_modell = tm + ":online"
        a, _ = ki(daten_modell, f"Suche im Web nach: „{q}“. Lies Übersichts- und Vergleichsseiten (Bestenlisten, "
                                f"Tests). Liste JEDE dort genannte App mit: Name, Plattformen, Preis, wofür gelobt, was "
                                f"kritisiert, Quelle (Link). Deutsch, Markdown-Tabelle, nichts erfinden.", 6000)
        teile.append((f"Suche „{q}“", a))
    for vid in n.get("youtube", []):
        inhalt = [{"type": "text", "text": "Dieses Video vergleicht mehrere Apps. Liste JEDE gezeigte oder genannte App "
                                           "mit Name, Minute, gezeigte Stärken/Schwächen, Preis falls genannt, und ob "
                                           "Bildschirme der App gezeigt werden. Deutsch, Markdown-Tabelle."},
                  {"type": "video_url", "video_url": {"url": f"https://www.youtube.com/watch?v={vid}"}}]
        a, _ = ki(vm, inhalt, 8000)
        teile.append((f"Video {vid}", a))
    gesamt, _ = ki(tm, f"Führe diese Funde zur Nische „{n['name']}“ zu EINER Konkurrenten-Tabelle zusammen: | App | "
                       f"wie oft genannt | Plattformen | Preis | Stärken | Schwächen | Quellen |, sortiert nach Häufigkeit. "
                       f"Darunter: die 3–5 Apps, die als Vorlage am meisten lohnen, mit einem Satz Begründung. Deutsch, "
                       f"nichts erfinden.\n\n" + "\n\n".join(f"# {t}\n{x}" for t, x in teile), 8000)
    ordner = os.path.join(WURZEL, "konkurrenz", "nischen")
    os.makedirs(ordner, exist_ok=True)
    datei = re.sub(r"[^a-z0-9]+", "-", n["name"].lower()).strip("-")
    open(os.path.join(ordner, f"{datei}.md"), "w").write(f"# Nische: {n['name']}\n\n{gesamt}\n\n---\n\n## Rohfunde\n\n"
                                                        + "\n\n".join(f"### {t}\n\n{x}" for t, x in teile) + "\n")
    return datei


def main():
    global GRENZE
    auftrag = json.load(open(AUFTRAG))
    GRENZE = float(auftrag.get("max_usd", 1.0))
    tm, vm = auftrag["text_modell"], auftrag["video_modell"]
    bericht = [f"# Lauf {datetime.now(timezone.utc):%Y-%m-%d %H:%M} UTC", f"Textmodell `{tm}`, Videomodell `{vm}`, "
               f"Grenze {GRENZE} $", ""]
    for n in auftrag.get("nischen", []):
        try:
            bericht.append(f"- Nische {n['name']}: konkurrenz/nischen/{nische(n, tm, vm)}.md")
        except Exception as e:  # noqa: BLE001
            bericht.append(f"- Nische {n['name']} gescheitert: {str(e)[:200]}")
    for app in auftrag["apps"]:
        name = app["name"]
        ordner = os.path.join(WURZEL, "konkurrenz", re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-"))
        os.makedirs(ordner, exist_ok=True)
        print(f"== {name}")
        teile, zeilen = [], []
        st = store(app)
        seiten = []
        for s in app.get("seiten", []):
            seiten += rundgang(s["start"], s["praefix"], s.get("max", 40), s.get("nur_artikel"))
        for u in app.get("einzelseiten", []):
            try:
                seiten.append((u, u, text_aus_html(hole(u))[:6000]))
            except Exception as e:  # noqa: BLE001
                print(f"  übersprungen {u}: {e}")
        quellen = f"## Q-Store\n{st}\n\n" + "\n\n".join(f"## Q{i} {t} ({u})\n{x}" for i, (u, t, x) in
                                                       enumerate(seiten, 1))
        quellen = quellen[:int(auftrag.get("max_zeichen", 260000))]
        zeilen.append(f"## {name}\n\nGesammelt: Store-Eintrag, {len(seiten)} Seiten, {len(quellen)} Zeichen, "
                      f"{len(app.get('youtube', []))} Videos.\n")
        karten = {}
        try:
            k, u = karte_text(app, quellen, tm)
            karten["text"] = k
            teile.append(("Text (Store + Hilfe-Seiten)", k))
        except Exception as e:  # noqa: BLE001
            zeilen.append(f"- Text-Karte gescheitert: {e}")
        for vid in app.get("youtube", []):
            try:
                k, u = karte_video(app, vid, vm)
                karten[f"video-{vid}"] = k
                teile.append((f"Video {vid}", k))
            except Exception as e:  # noqa: BLE001
                zeilen.append(f"- Video {vid} gescheitert: {e}")
        if app.get("gedaechtnis_test"):
            try:
                karten["gedaechtnis"], _ = gedaechtnis(app, tm)
            except Exception as e:  # noqa: BLE001
                zeilen.append(f"- Gedächtnis-Karte gescheitert: {e}")
        if len(teile) > 1:
            try:
                karten["gesamt"], _ = zusammen(app, teile, tm)
            except Exception as e:  # noqa: BLE001
                zeilen.append(f"- Zusammenführen gescheitert: {e}")
        elif teile:
            karten["gesamt"] = teile[0][1]
        for n, k in karten.items():
            open(os.path.join(ordner, f"karte-{n}.md"), "w").write(f"# {name}: Karte ({n})\n\n{k}\n")
        if app.get("referenz"):
            ref = open(os.path.join(WURZEL, app["referenz"])).read()
            zeilen.append("| Karte | ja | teilweise | nein | geprüft |\n|---|---|---|---|---|")
            for n, k in karten.items():
                try:
                    z, ges = abgleich(k, ref, tm)
                    zeilen.append(f"| {n} | {z['j']} | {z['t']} | {z['n']} | {ges} |")
                except Exception as e:  # noqa: BLE001
                    zeilen.append(f"| {n} | Abgleich gescheitert: {str(e)[:80]} | | | |")
        bericht += zeilen
    bericht.append(f"\n**Kosten dieses Laufs: {sum(KOSTEN):.3f} $** ({len(KOSTEN)} Aufrufe)")
    open(os.path.join(WURZEL, "konkurrenz", "bericht.md"), "a").write("\n".join(bericht) + "\n\n")
    print("\n".join(bericht))


if __name__ == "__main__":
    sys.exit(main())
