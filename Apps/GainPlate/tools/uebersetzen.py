#!/usr/bin/env python3
"""GP-0357: Übersetzt die App-Texte von GainPlate (Kalorama) in weitere Sprachen (Inhaber 14.12.2026, SOLL.md 04:30/04:40).

Quelle: Resources/en.lproj (Englisch) mit Resources/de.lproj als Bedeutungshilfe. Ziel: Resources/<sprache>.lproj/
Localizable.strings und InfoPlist.strings. Schon übersetzte Schlüssel bleiben (Fortsetzen nach Abbruch); nur fehlende
werden angefragt. Jede Antwort wird geprüft: gleiche Platzhalter wie im Englischen, kein leerer Text. Was nach drei
Versuchen nicht passt, bleibt englisch und steht im Bericht (docs/uebersetzung/<sprache>.md).

Aufruf (in der CI, Schlüssel nur dort): OPENAI_API_KEY=… python3 Apps/GainPlate/tools/uebersetzen.py fr es it pt nl pl
"""
import concurrent.futures, json, os, re, sys, time, urllib.error, urllib.request

APP = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RES = os.path.join(APP, "Resources")
MODELL = os.environ.get("UEBERSETZ_MODELL", "gpt-6.2-sol")
PREIS = (2.0, 10.0)  # $ je 1 Mio. Tokens (ein, aus), wie qa/gegenlesen.py
PAKET = 120
NAMEN = {"fr": "French (France)", "es": "Spanish (Spain)", "it": "Italian (Italy)", "pt": "European Portuguese (Portugal)",
         "nl": "Dutch (Netherlands)", "pl": "Polish (Poland)", "de": "German", "en": "British English"}
EINTRAG = re.compile(r'"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
PLATZ = re.compile(r"%(?:\d+\$)?[-+ #0]*\d*(?:\.\d+)?(?:ll|l|h)?[@dDuUxXoOfeEgGcCsSaAi%]")


def entschluesseln(s):
    return re.sub(r'\\(.)', lambda m: {"n": "\n", "t": "\t", '"': '"', "\\": "\\"}.get(m.group(1), "\\" + m.group(1)), s)


def verschluesseln(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t")


def lesen(pfad):
    if not os.path.exists(pfad):
        return {}
    with open(pfad, encoding="utf-8") as f:
        return {k: entschluesseln(v) for k, v in EINTRAG.findall(f.read())}


def platzhalter(s):
    return sorted(PLATZ.findall(s))


def schreiben(quelle_pfad, ziel_pfad, werte, sprache):
    """Gleiche Reihenfolge und Kommentare wie die englische Datei, nur die Werte ersetzt."""
    with open(quelle_pfad, encoding="utf-8") as f:
        text = f.read()

    def ersetzen(m):
        k = m.group(1)
        v = werte.get(k)
        return m.group(0) if v is None else f'"{k}" = "{verschluesseln(v)}";'

    neu = EINTRAG.sub(ersetzen, text)
    os.makedirs(os.path.dirname(ziel_pfad), exist_ok=True)
    with open(ziel_pfad, "w", encoding="utf-8") as f:
        f.write(f"/* {NAMEN.get(sprache, sprache)} – maschinell übersetzt aus en.lproj (tools/uebersetzen.py, {MODELL}), gegengelesen siehe docs/uebersetzung */\n")
        f.write(neu)


AUFTRAG = """You translate the user interface of an iPhone calorie and nutrition diary app called "Kalorama" into {ziel}.
Each item has the English text ("en", the source) and the German original ("de", for meaning only).
Rules:
- Natural, short, friendly app language as a native speaker would expect in a top App Store app; informal "you" form
  (tu / tú / tu / tu / je / ty) like the German "du".
- Keep every format placeholder exactly (%@, %d, %1$@, %2$d, %%, %.1f …): same set, you may reorder positional ones (%1$@).
- Keep the brand names Kalorama, Apple Health, Apple Watch, iPhone, Face ID, Siri, Open Food Facts, USDA unchanged.
- Keep units and symbols (kcal, kJ, kg, lb, g, cm, in, %, ·, –, →, emoji) and line breaks.
- Nutrition terms as used in {ziel} food labels (protein, carbohydrates, fat, fibre, sugar, salt).
- Do not add explanations. Translate every item, even single words.
Answer ONLY with a JSON object mapping each id to the translated text.

Items:
{daten}"""


def frage(text):
    daten = {"model": MODELL, "messages": [{"role": "user", "content": text}],
             "response_format": {"type": "json_object"}, "max_completion_tokens": 32000}
    letzter = None
    for versuch in range(4):
        req = urllib.request.Request("https://api.openai.com/v1/chat/completions", data=json.dumps(daten).encode(),
                                     headers={"Authorization": "Bearer " + os.environ["OPENAI_API_KEY"],
                                              "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=600) as r:
                d = json.loads(r.read())
            return json.loads(d["choices"][0]["message"]["content"]), d.get("usage") or {}
        except urllib.error.HTTPError as e:
            letzter = f"HTTP {e.code} {e.read()[:300].decode(errors='replace')}"
        except (OSError, ValueError, KeyError) as e:
            letzter = f"Fehler {e}"
        print("Fehlversuch", letzter, file=sys.stderr)
        time.sleep(5 * (versuch + 1))
    raise RuntimeError(letzter)


def paket_uebersetzen(sprache, schluessel, en, de):
    """Übersetzt ein Paket; gibt (fertig, offen, usage) zurück. Ids statt Schlüssel, damit das Modell nichts umbenennt."""
    ids = {f"t{i}": k for i, k in enumerate(schluessel)}
    eintraege = {i: {"en": en[k], "de": de.get(k, "")} for i, k in ids.items()}
    antwort, usage = frage(AUFTRAG.format(ziel=NAMEN[sprache], daten=json.dumps(eintraege, ensure_ascii=False, indent=0)))
    fertig, offen = {}, []
    for i, k in ids.items():
        v = antwort.get(i)
        if isinstance(v, str) and v.strip() and platzhalter(v) == platzhalter(en[k]):
            fertig[k] = v
        else:
            offen.append(k)
    return fertig, offen, usage


def datei_uebersetzen(sprache, datei, bericht):
    en = lesen(os.path.join(RES, "en.lproj", datei))
    de = lesen(os.path.join(RES, "de.lproj", datei))
    ziel = os.path.join(RES, f"{sprache}.lproj", datei)
    vorhanden = {k: v for k, v in lesen(ziel).items() if k in en and platzhalter(v) == platzhalter(en[k])}
    # Nur Werte, die sich vom Englischen unterscheiden, gelten als übersetzt (Rest sind Rückfälle früherer Läufe),
    # außer Text ohne Buchstaben (Zahlen, Zeichen) oder reinen Markennamen.
    fertig = {k: v for k, v in vorhanden.items() if v != en[k] or not re.search(r"[A-Za-z]{3}", en[k])}
    fehlend = [k for k in en if k not in fertig]
    ein = aus = 0
    for runde in range(3):
        if not fehlend:
            break
        pakete = [fehlend[i:i + PAKET] for i in range(0, len(fehlend), PAKET)]
        offen = []
        with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
            for f, o, u in pool.map(lambda p: _sicher(sprache, p, en, de), pakete):
                fertig.update(f)
                offen += o
                ein += u.get("prompt_tokens", 0)
                aus += u.get("completion_tokens", 0)
        print(f"{sprache} {datei} Runde {runde + 1}: {len(fertig)}/{len(en)} fertig, {len(offen)} offen", flush=True)
        fehlend = offen
        schreiben(os.path.join(RES, "en.lproj", datei), ziel, fertig, sprache)
    werte = dict(en)
    werte.update(fertig)
    schreiben(os.path.join(RES, "en.lproj", datei), ziel, werte, sprache)
    bericht.append((datei, len(en), len(fehlend), fehlend[:40], ein, aus))
    return ein, aus


def _sicher(sprache, paket, en, de):
    try:
        return paket_uebersetzen(sprache, paket, en, de)
    except RuntimeError as e:
        print(f"Paket ausgefallen ({sprache}): {e}", file=sys.stderr)
        return {}, list(paket), {}


def main():
    sprachen = [s for s in sys.argv[1:] if s in NAMEN and s not in ("de", "en")]
    if not sprachen:
        sys.exit("Sprachen angeben, z. B.: fr es it pt nl pl")
    os.makedirs(os.path.join(APP, "docs", "uebersetzung"), exist_ok=True)
    gesamt = 0.0
    for sprache in sprachen:
        bericht = []
        ein = aus = 0
        for datei in ("InfoPlist.strings", "Localizable.strings"):
            e, a = datei_uebersetzen(sprache, datei, bericht)
            ein += e
            aus += a
        kosten = ein / 1e6 * PREIS[0] + aus / 1e6 * PREIS[1]
        gesamt += kosten
        with open(os.path.join(APP, "docs", "uebersetzung", f"{sprache}.md"), "w", encoding="utf-8") as f:
            f.write(f"# Übersetzung {NAMEN[sprache]} ({sprache})\n\nStand: {time.strftime('%Y-%m-%d %H:%M UTC', time.gmtime())} · "
                    f"Modell: {MODELL} · Tokens {ein} ein / {aus} aus · ca. {kosten:.2f} $\n\n")
            for datei, n, rest, beispiele, _, _ in bericht:
                f.write(f"- {datei}: {n - rest}/{n} übersetzt, {rest} englisch geblieben\n")
                for k in beispiele:
                    f.write(f"  - `{k}`\n")
            f.write("\nGegenlesen durch ein zweites Modell: siehe gegenlesen.md (eigener Schritt).\n")
        print(f"{sprache}: ca. {kosten:.2f} $", flush=True)
    print(f"Gesamt ca. {gesamt:.2f} $")


if __name__ == "__main__":
    main()
