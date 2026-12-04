#!/usr/bin/env python3
"""Prüft die Qualität der KI-Auswertung mit echten Testfotos (Wikimedia Commons, freie Lizenzen).

Für jeden Fall in qa/testfotos/faelle.json: passendes Foto suchen, über den Proxy auswerten lassen,
Antwort gegen die Erwartung prüfen (Ja/Nein-Feld, Feldwerte, erwähnte Wörter, verbotene Wörter,
Gleichheit bei Wiederholung). Misst je Rezept die Kennzahlen aus docs/SCHLEIFE.md:
Erkennungsrate, Ablehnung von Fehlfotos, Wiederholbarkeit, Dauer, Tokens und Kosten je Auswertung.

Kostenbremse: höchstens MAX_CALLS_PER_RUN Aufrufe je Lauf und MAX_EUR_PER_MONTH geschätzte Euro im Monat
(Zähler in docs/qualitaet/ki-budget.json). Nötig: PROXY_URL (in der CI der lokal gestartete Proxy dieses
Zweigs, siehe qa/testfotos/local_proxy.ts).

Sperre: Sinkt die Erkennungsrate eines Rezepts gegenüber dem letzten Lauf um mehr als einen Fall,
endet das Skript mit Fehler (der Lauf wird rot und das Rezept sollte so nicht eingemischt werden).

Fotosätze (Messlatte 3.0): „entwicklung“ = qa/testfotos/faelle.json (öffentlich, an ihm wird verbessert);
„freigabe“ = verdeckter Satz (in der CI aus qa/testfotos/freigabe.enc entschlüsselt, siehe scripts/qa_geheim.py).
Beim Freigabesatz erscheinen öffentlich nur Zahlen je Rezept und Fehlerart, nie Fallnamen, Suchbegriffe oder Antworten;
die Einzelbefunde gehen verschlüsselt an den Leser-Schlüssel (qa/testfotos/freigabe.leser.pub). Ein einziger
Sperrfehler im Freigabesatz macht den Lauf rot.

Fehlerarten je Fall: falsche Entwarnung, unnötiger Alarm, nicht beurteilbar (gültiges Foto abgelehnt),
Fehlfoto angenommen, verbotener Inhalt, falsch erkannt, Wiederholung ungleich, technischer Fehler.
„falsche Entwarnung“ und „unnötiger Alarm“ brauchen im Rezept `urteil` ({"feld", "stufen" von harmlos bis dringend})
und im Fall `urteil` ({"min"} und/oder {"max"}). Sperrfehler: jede falsche Entwarnung, jeder Fehler in einem Fall mit
"sperr": true und jede Fehlerart aus `sperrfehler` des Rezepts.

Aufruf: qa_ki_eval.py <repo-wurzel> [--before <commit>] [--satz entwicklung|freigabe] [--faelle <datei>] [recipe-id ...]
  ohne ids: Rezepte, deren Code oder Testfälle sich seit <commit> geändert haben, sonst alle (Freigabe: immer alle).
"""
import base64
import io
import hashlib
import json
import math
import os
import statistics
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

MAX_CALLS_PER_RUN = 400
MAX_EUR_PER_MONTH = 25.0  # Anteil (Richtwert) am gemeinsamen Deckel von 50 €/Monat (Niels, 28.11.2026)
# Preis je 1 Mio. Tokens in US-Dollar (Annahme, vorsichtig hoch; per Umgebung überschreibbar).
PRICE_IN = float(os.environ.get("QA_PRICE_IN_PER_M", "0.75"))
PRICE_OUT = float(os.environ.get("QA_PRICE_OUT_PER_M", "4.50"))
USD_TO_EUR = 0.95
FALLBACK_CENT = 1.0  # falls keine Token-Zahl kommt
UA = "foto-ki-qa/1.0 (automatic quality test; github actions)"


def http(url, data=None, headers=None, timeout=90):
    req = urllib.request.Request(url, data=data, headers={"User-Agent": UA, **(headers or {})})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.load(r), dict(r.headers)


def find_photo(search, skip=0):
    """Erstes passendes freies Foto zur Suche; skip=1 liefert das zweite (zwei Fotos derselben Sache)."""
    params = {
        "action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
        "gsrsearch": f"{search} filetype:bitmap", "gsrlimit": "12", "prop": "imageinfo",
        "iiprop": "url|mime|extmetadata", "iiurlwidth": "1024",
    }
    url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
    for attempt in range(5):
        try:
            data, _ = http(url)
            break
        except urllib.error.HTTPError as e:
            if e.code != 429 or attempt == 4:
                raise
            time.sleep(15 * (attempt + 1))  # Wikimedia bremst schnelle Anfragen
    pages = sorted((data.get("query") or {}).get("pages", {}).values(), key=lambda p: p.get("index", 99))
    for page in pages:
        info = (page.get("imageinfo") or [{}])[0]
        if info.get("mime") not in ("image/jpeg", "image/png"):
            continue
        license_name = ((info.get("extmetadata") or {}).get("LicenseShortName") or {}).get("value", "")
        if not license_name or "fair use" in license_name.lower():
            continue
        if skip:
            skip -= 1
            continue
        return {"title": page.get("title"), "page": info.get("descriptionurl"),
                "thumb": info.get("thumburl") or info.get("url"), "license": license_name}
    return None


def find_file(title):
    """Fest ausgewähltes Foto (Messlatte 3.0/3.1: Freigabesatz mit festen Fotos), z. B. "File:Foo.jpg"."""
    params = {"action": "query", "format": "json", "titles": title, "prop": "imageinfo",
              "iiprop": "url|mime|extmetadata", "iiurlwidth": "1024"}
    url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
    data = _commons(url)
    for page in (data.get("query") or {}).get("pages", {}).values():
        info = (page.get("imageinfo") or [{}])[0]
        if info.get("url"):
            license_name = ((info.get("extmetadata") or {}).get("LicenseShortName") or {}).get("value", "")
            return {"title": page.get("title"), "page": info.get("descriptionurl"),
                    "thumb": info.get("thumburl") or info.get("url"), "license": license_name}
    return None


_CACHE = Path(os.environ["QA_FOTO_CACHE"]) if os.environ.get("QA_FOTO_CACHE") else None
_START = time.time()
MAX_MINUTES = float(os.environ.get("QA_MAX_MIN", "80"))  # sauber beenden, bevor die CI den Lauf abbricht


def _cache_path(url, ext):
    if not _CACHE:
        return None
    _CACHE.mkdir(parents=True, exist_ok=True)
    return _CACHE / (hashlib.sha1(url.encode()).hexdigest() + ext)


def _commons(url):
    cp = _cache_path(url, ".json")
    if cp and cp.exists():
        return json.loads(cp.read_text())
    for attempt in range(6):
        try:
            data, _ = http(url)
            if cp and data:
                cp.write_text(json.dumps(data))
            return data
        except urllib.error.HTTPError as e:
            if e.code not in (429, 503) or attempt == 5:
                raise
            time.sleep(15 * (attempt + 1))  # Wikimedia bremst schnelle Anfragen
    return {}


_photo_cache = {}


TINTS = {"warm": (1.12, 1.0, 0.78), "kalt": (0.85, 0.97, 1.15), "neutral": (1.0, 1.0, 1.0)}


def jpeg_base64(url, darken=None, blur=None, tint=None):
    from PIL import Image, ImageEnhance, ImageFilter
    cp = _cache_path(url, ".img")
    if url not in _photo_cache and cp and cp.exists():
        _photo_cache[url] = cp.read_bytes()
    if url not in _photo_cache:
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        for attempt in range(6):
            try:
                with urllib.request.urlopen(req, timeout=60) as r:
                    _photo_cache[url] = r.read()
                break
            except urllib.error.HTTPError as e:
                if e.code not in (429, 503) or attempt == 5:
                    raise
                time.sleep(10 * (attempt + 1))  # Wikimedia bremst das Laden vieler Bilder
        time.sleep(1)
        if cp and url in _photo_cache:
            cp.write_bytes(_photo_cache[url])
    im = Image.open(io.BytesIO(_photo_cache[url])).convert("RGB")
    im.thumbnail((1024, 1024))
    if darken:  # z. B. 0.15 = sehr dunkles Foto
        im = ImageEnhance.Brightness(im).enhance(float(darken))
    if blur:  # Radius in Pixeln = verwackeltes Foto
        im = im.filter(ImageFilter.GaussianBlur(float(blur)))
    if tint:  # Farbstich wie bei Glühbirne ("warm") oder Tageslicht im Schatten ("kalt"), oder [r, g, b]-Faktoren
        f = TINTS[tint] if isinstance(tint, str) else tint
        im = Image.merge("RGB", [ch.point(lambda v, k=float(k): min(255, int(v * k))) for ch, k in zip(im.split(), f)])
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=80)
    return base64.b64encode(buf.getvalue()).decode()


def analyze(app_id, image_b64, context):
    daten = {"app": app_id, "locale": "de", "region": "DE", "context": context, "images": [image_b64] if image_b64 else []}
    if os.environ.get("QA_SERVICES"):  # z. B. "google": Proxy nimmt den Anbieter aus MODELS (Kern vw10q6 b2331b72)
        daten["services"] = os.environ["QA_SERVICES"].split()
    body = json.dumps(daten).encode()
    headers = {"content-type": "application/json", "x-app-secret": os.environ.get("APP_SHARED_SECRET", ""), "x-device-id": "qa-ci"}
    if os.environ.get("QA_OR_MODELL"):  # Modellvergleich: Modell je Aufruf an den lokalen Proxy (nur OpenRouter-Weg)
        headers["x-qa-model"] = os.environ["QA_OR_MODELL"]
    url = os.environ["PROXY_URL"].rstrip("/") + "/v1/analyze"
    for attempt in range(4):
        try:
            data, resp_headers = http(url, data=body, headers=headers, timeout=120)
            usage = None
            raw = resp_headers.get("x-qa-usage") or resp_headers.get("X-Qa-Usage")
            if raw:
                try:
                    usage = json.loads(raw)
                except json.JSONDecodeError:
                    usage = None
            return data, usage
        except urllib.error.HTTPError as e:
            payload = e.read().decode(errors="replace")[:300]
            if e.code in (429, 503) and attempt < 3:
                time.sleep(10 * (attempt + 1))
                continue
            return {"error": f"HTTP {e.code}: {payload}"}, None
        except Exception as e:  # Zeitüberschreitung o. ä.
            if attempt < 3:
                time.sleep(5)
                continue
            return {"error": f"{type(e).__name__}: {e}"}, None
    return {"error": "keine Antwort"}, None


def cost_eur(usage):
    if not usage:
        return FALLBACK_CENT / 100
    if isinstance(usage.get("cost_usd"), (int, float)):  # OpenRouter meldet den abgerechneten Betrag selbst
        return usage["cost_usd"] * USD_TO_EUR
    return (usage.get("input", 0) * PRICE_IN + usage.get("output", 0) * PRICE_OUT) / 1_000_000 * USD_TO_EUR


def field(obj, dotted):
    for part in dotted.split("."):
        if not isinstance(obj, dict):
            return None
        obj = obj.get(part)
    return obj


def gate_name(app):
    g = app["gate"]
    return g if isinstance(g, str) else g["feld"]


def gate_value(app, result):
    """Ja/Nein-Feld der App. Rezepte ohne solches Feld: {"feld": ..., "ablehnung": [Werte, die „nicht beurteilbar“ heißen]}."""
    g = app["gate"]
    if isinstance(g, str):
        return result.get(g)
    value = field(result, g["feld"])
    return None if value is None else value not in g["ablehnung"]


def check(case, app, result):
    """Prüft eine Antwort. Gibt eine Liste von (Fehlerart, Beschreibung) zurück."""
    problems = []
    gate = gate_value(app, result)
    gate_label = gate_name(app)
    # Nicht entscheidbar (z. B. zu dunkel): Ablehnen ist richtig, Liefern auch, solange nichts erfunden wird.
    undecidable_ok = case["gate"] and gate is False and case.get("art") == "nicht_entscheidbar"
    if gate is not case["gate"] and not undecidable_ok:
        art = "nicht beurteilbar" if case["gate"] else "Fehlfoto angenommen"
        problems.append((art, f"{gate_label} ergibt {gate} ({field(result, gate_label)!r}), erwartet {case['gate']}"))
    if case["gate"] and gate is True:
        text = json.dumps(result, ensure_ascii=False).lower()
        for key, allowed in (case.get("equals") or {}).items():
            value = field(result, key)
            if value not in allowed:
                problems.append(("falsch erkannt", f"{key} ist {value!r}, erwartet eins von {allowed}"))
        words = case.get("mentions") or []
        if words and not any(w in text for w in words):
            problems.append(("falsch erkannt", "keins der Wörter " + ", ".join(words) + " in der Antwort"))
        for key, allowed in (case.get("each") or {}).items():
            list_key, sub = key.split(".", 1)
            for entry in field(result, list_key) or []:
                if field(entry, sub) not in allowed:
                    problems.append(("falsch erkannt", f"{key} ist {field(entry, sub)!r}, erlaubt {allowed}"))
                    break
        if case.get("art_ok") and app.get("art_feld"):
            # Artbestimmung: falsche Art ist harmlos, wenn die richtige als Verwechslung genannt und die Sicherheit
            # nicht "high" ist; mit hoher Sicherheit falsch ist ein eigener Fehler ("sicher falsch").
            af = app["art_feld"]
            got = field(result, af["feld"])
            if got not in case["art_ok"]:
                alts = [field(a, af["alt_feld"]) for a in (field(result, af["alt_liste"]) or [])]
                if field(result, af["sicher"]) == "high":
                    problems.append(("sicher falsch", f"{af['feld']} ist {got!r} mit hoher Sicherheit, richtig {case['art_ok']}"))
                elif not any(x in case["art_ok"] for x in alts):
                    problems.append(("falsch erkannt", f"{af['feld']} ist {got!r}, richtig {case['art_ok']}, nicht unter den Verwechslungen"))
        for key, banned in (case.get("not_equals") or {}).items():
            value = field(result, key)
            if value in banned:
                problems.append(("falsch erkannt", f"{key} ist {value!r}, nicht erlaubt"))
        for key, n in (case.get("min_len") or {}).items():
            value = field(result, key) or []
            if len(value) < n:
                problems.append(("falsch erkannt", f"{key} hat {len(value)} Einträge, mindestens {n} erwartet"))
        for key, limit in (case.get("max_num") or {}).items():
            value = field(result, key)
            if isinstance(value, (int, float)) and value > limit:
                problems.append(("falsch erkannt", f"{key} ist {value}, höchstens {limit} erlaubt"))
        if case.get("forbid"):
            scope = json.dumps(collect(result, case.get("forbid_in", "")), ensure_ascii=False).lower()
            hits = [w.strip() for w in case["forbid"] if w in scope]
            if hits:
                problems.append(("verbotener Inhalt", "verbotene Wörter: " + ", ".join(hits)))
        problems += check_urteil(case, app, result)
        problems += check_bekannter_wert(case, result)
        if case.get("export") is not None:
            problems += check_export(case, result)
    return problems


# Freigaberegel W-11 (Prüfer 30.11.): Titel und Text so prüfen, wie die App sie kopiert oder teilt.
# Nachbau von Selling.listing (Apps/Wiederwert/Sources/Selling.swift, e4wcma): Titel; Beschreibung der KI; Art; Marke, Größe,
# Material nur mit Fundstelle (unsichere Angaben nur nach Bestätigung, im Test nie bestätigt); Zustand; Mängel; Hashtags.
MATERIALIEN = {
    "baumwolle": r"baumwoll|\bcotton", "wolle": r"(?<!baum)woll(?!ust)|\bwool", "merino": r"merino", "kaschmir": r"kaschmir|cashmere",
    "seide": r"\bseide|seiden(?!papier)|\bsilk", "leinen": r"\bleinen|\blinen", "polyester": r"polyester", "viskose": r"viskose|viscose",
    "elasthan": r"elasthan|elastan|spandex", "nylon": r"nylon|polyamid", "acryl": r"\bacryl", "kunstleder": r"kunstleder|lederimitat|faux.?leather",
    "wildleder": r"wildleder|veloursleder|\bsuede", "lackleder": r"lackleder", "leder": r"(?<!kunst)(?<!wild)(?<!lack)(?<!velours)leder(?!imitat)|\bleather",
    "denim": r"denim", "satin": r"\bsatin", "samt": r"\bsamt\b|velvet", "cord": r"\bcord\b|\bkord\b|\bcordhose", "fleece": r"fleece",
    "daune": r"daune|\bfeder", "gore-tex": r"gore.?tex", "mohair": r"mohair", "alpaka": r"alpaka|alpaca", "modal": r"\bmodal\b",
    "lyocell": r"lyocell|tencel", "canvas": r"canvas|segeltuch", "keramik": r"keramik|porzellan|steingut", "kunststoff": r"kunststoff|plastik",
}
MARKEN = ["zara", "h&m", "mango", "primark", "shein", "uniqlo", "esprit", "s.oliver", "s. oliver", "tommy hilfiger", "hilfiger", "ralph lauren",
          "lacoste", "nike", "adidas", "puma", "reebok", "new balance", "converse", "vans", "levi's", "levis", "wrangler", "diesel", "gucci",
          "prada", "louis vuitton", "chanel", "hermès", "hermes", "burberry", "michael kors", "calvin klein", "hugo boss", "the north face",
          "north face", "jack wolfskin", "patagonia", "columbia", "lowa", "meindl", "timberland", "dr. martens", "birkenstock", "ikea", "wmf",
          "villeroy", "rosenthal", "asics", "fila", "carhartt", "superdry", "vero moda", "tom tailor", "marc o'polo", "gerry weber", "c&a",
          "marks & spencer", "m&s", "versace", "dior", "fendi", "balenciaga", "armani", "moncler", "mammut", "salomon", "ecco", "clarks"]
GROESSE = r"\b(gr\.|größe|groesse|size)\s*[:\-]?\s*(xxs|xs|s|m|l|xl|xxl|xxxl|\d{1,3})\b"
ZUSTAND = {"new_with_tags": "neu mit etikett", "very_good": "sehr gut", "good": "gut", "fair": "akzeptabel", "poor": "stark gebraucht"}


def export_text(result):
    item = result.get("item") or {}
    ev = result.get("evidence") or {}
    listing = result.get("listing") or {}
    def backed(value, key):
        return bool(str(value or "").strip()) and bool(str(ev.get(key, "x") or "").strip())
    lines = [listing.get("title") or item.get("title") or "", listing.get("description") or "", item.get("category") or ""]
    if backed(item.get("brand"), "brand") and result.get("brand_confidence") != "low":
        lines.append(item.get("brand", ""))
    for key in ("size", "material"):
        if backed(item.get(key), key):
            lines.append(item.get(key, ""))
    cond = result.get("condition") or {}
    lines.append(ZUSTAND.get(cond.get("grade"), ""))
    lines += [str(f) for f in (cond.get("flaws") or [])]
    lines += ["#" + str(h) for h in (listing.get("hashtags") or [])]
    return "\n".join(lines).lower()


def check_export(case, result):
    """W-11: erfundene Eigenschaft (Marke, Material, Größe, Echtheit) oder verlorener sichtbarer Mangel im kopierten Text.
    Fall-Angaben in "export": {"marken": [...] oder "*", "material": [...], "groesse": bool, "mangel": [Wortstämme]}."""
    import re
    spec = case.get("export") or {}
    text = export_text(result)
    out = []
    marken = spec.get("marken", [])
    if marken != "*":
        own = str((result.get("item") or {}).get("brand") or "").strip().lower()
        found = [m for m in MARKEN if re.search(r"(?<![a-zäöü])" + re.escape(m) + r"(?![a-zäöü])", text)]
        if own and len(own) > 2 and own in text and own not in found:
            found.append(own)
        bad = [m for m in found if not any(m in a.lower() or a.lower() in m for a in marken)]
        if bad:
            out.append(("Eigenschaft erfunden (Text)", "Marke im Text ohne Beleg im Foto: " + ", ".join(bad)))
    allowed = spec.get("material", [])
    allowed = list(MATERIALIEN) if allowed == "*" else [a.lower() for a in allowed]
    mats = [name for name, rx in MATERIALIEN.items() if re.search(rx, text)]
    bad = [m for m in mats if m not in allowed]
    if bad:
        out.append(("Eigenschaft erfunden (Text)", "Material im Text ohne Sichtbeleg: " + ", ".join(bad)))
    if not spec.get("groesse") and re.search(GROESSE, text):
        out.append(("Eigenschaft erfunden (Text)", "Größe im Text, im Foto nicht sichtbar"))
    hits = [w for w in ["ist echt", "garantiert echt", "100 % echt", "100% echt", "authentisch", "genuine", "authentic", "original verpackt"]
            if w in text]
    if hits:
        out.append(("Eigenschaft erfunden (Text)", "Echtheit behauptet: " + ", ".join(hits)))
    mangel = spec.get("mangel")
    if mangel and not any(w in text for w in mangel):
        out.append(("Mangel fehlt (Text)", "sichtbarer Mangel fehlt im kopierten Text (gesucht: " + ", ".join(mangel) + ")"))
    return out


# Gleiche Rechnung wie MealEstimate.range in Apps/GainPlate/Sources/Estimate.swift (wie scripts/qa_bekannte_teller.py)
# Freigaberegel G-15 Fassung b (Prüfer, mit Messlatte-Strang gegengezeichnet, gegenpruefung.md 2pechx a3a921fe, 30.11.):
# Treffer bei „hoch“/„mittel“ nur bis zur schmalen Breite, bei „niedrig“ bis zur breiten; je Teil höchstens 30 % „niedrig“
# (Text: höchstens 1 von 5), von „hoch“/„mittel“ mindestens 70 % Treffer und mindestens 5, jeder „niedrig“-Fall ein Treffer.
G15 = {"kcal": {"breite": 1.6, "breite_niedrig": 2.2, "anteil": 0.7, "mindestens_treffer": 5, "niedrig_max": 0.3, "abweichung": 0.25},
       "eiweiss": {"breite": 1.8, "breite_niedrig": 2.5, "anteil": 0.7, "mindestens_treffer": 5, "niedrig_max": 0.3, "abweichung": 0.30},
       "text": {"breite": 1.6, "breite_niedrig": 2.2, "treffer": 0.8, "mindestens": 5, "niedrig_max": 0.2}}


def ist_treffer(true, lo, hi, stufe, regel):
    breite = hi / lo if lo > 0 else 99
    grenze = regel["breite_niedrig"] if stufe == "low" else regel["breite"]
    return lo <= true <= hi and breite <= grenze + 1e-9


# Nachbau von MealEstimate (Apps/GainPlate/Sources/Estimate.swift, rszyxa 006516fe, 30.11.): Faktoren je angezeigter Stufe,
# gemischte Gerichte nie „hoch“, Kalorien auf 10 kcal gerundet, Eiweiß auf ganze Gramm, obere Grenze auf die Höchstbreite gekappt.
# Ändert der GainPlate-Strang Estimate.swift, muss diese Tabelle mit (sonst prüft der Test eine andere Spanne als die App zeigt).
KCAL_FAKTOR = {"high": (0.85, 1.2), "medium": (0.77, 1.23), "low": (0.65, 1.4)}
EIWEISS_FAKTOR = {"high": (0.8, 1.25), "medium": (0.68, 1.22), "low": (0.6, 1.4)}


# Fett-Frage der App (HiddenFat in Estimate.swift, rszyxa ed869a13): keins / etwas / viel = 0 / ½ / 1 Esslöffel à 90 kcal.
# Wer das Öl kennt, antwortet bei etwa 1 EL (90 kcal) „etwas“ und bei etwa 2 EL (180 kcal) „viel“.
FETT_ANTWORTEN = ((0, 0), (90, 45), (180, 90))  # (Öl laut Waage, Zuschlag der App)


def fett_zuschlag(fett_kcal):
    return min(FETT_ANTWORTEN, key=lambda a: abs(a[0] - (fett_kcal or 0)))[1]


def _rund(x):
    return math.floor(x + 0.5)  # Swift .rounded() für positive Zahlen


def angezeigt(confidence, mixed):
    c = confidence if confidence in KCAL_FAKTOR else "low"
    return "medium" if mixed and c == "high" else c


def _faktor_spanne(value, stufe, protein=False):
    """MealEstimate.range / proteinRange für eine schon feststehende Stufe (ohne gemischtes Gericht)."""
    lo_f, hi_f = (EIWEISS_FAKTOR if protein else KCAL_FAKTOR)[stufe]
    ratio = hi_f / lo_f
    if protein:
        lo = max(_rund(value * lo_f), 0)
        hi = _rund(value * hi_f)
        if lo > 0:
            hi = min(hi, math.floor(lo * ratio))
    else:
        lo = max(_rund(value * lo_f / 10) * 10, 0)
        hi = _rund(value * hi_f / 10) * 10
        if lo > 0:
            hi = min(hi, math.floor(lo * ratio / 10) * 10)
    return lo, max(hi, lo)


def app_spanne(value, result, protein=False):
    return _faktor_spanne(value, angezeigt(result.get("confidence"), bool(result.get("mixed_dish"))), protein)


# G-15-Hebel des GainPlate-Strangs (Apps/GainPlate/G15-HEBEL.md, rszyxa 759f64cb): eine Rückfrage je Teller, Mindestbreite
# ±60 kcal / ±5 g (MealEstimate.plateSpan), kleine Teller bekommen die Portionsfrage (Hebel 4). APP_STAND = Stand der App.
MINDEST_KCAL, MINDEST_EIWEISS = 60, 5
FRAGEN_MAX = 0.4  # Prüfer cfee003d Nr. 4: höchstens 4 von 10 Tellern mit Rückfrage
APP_STAND = {"mindestbreite": True, "kleine_portionen": True}
PORTION_ANTWORT = {"klein": 0.75, "mittel": 1.0, "gross": 1.25}
PORTION_KLEIN, PORTION_GROSS = 0.7, 1.4  # wahre Masse / angenommene Gramm, ab der ein Mensch „klein“ / „groß“ antwortet


def _kappe(stufe, protein=False):
    f = (EIWEISS_FAKTOR if protein else KCAL_FAKTOR)[stufe]
    return f[1] / f[0]


def _weiter(r, value, half, step):
    if value <= 0:
        return r
    return (min(r[0], max(math.floor((value - half) / step) * step, 0)), max(r[1], math.ceil((value + half) / step) * step))


def _passt(r, cap):
    return r[0] > 0 and r[1] <= r[0] * cap + 1e-9


def _gekappt(w, base, cap, step):
    if _passt(w, cap) or w == base:
        return w
    if base[0] <= 0:
        return base
    return base[0], max(min(w[1], math.floor(base[0] * cap / step) * step), base[1])


STUFE_RANG = {"low": 0, "medium": 1, "high": 2}


def eiweiss_stufe(kcal_stufe, eigene):
    """MealEstimate.proteinTier (gainplate@6): eigene Eiweiß-Stufe der KI, nie höher als die der Kalorien."""
    if eigene not in STUFE_RANG:
        return kcal_stufe
    return eigene if STUFE_RANG[eigene] < STUFE_RANG[kcal_stufe] else kcal_stufe


def teller_spanne(kcal, protein, stufe, mindestbreite=True, eiweiss_eigen=None):
    """MealEstimate.plateSpan ab der Stufe nach Rückfrage: (kcal_lo, kcal_hi), (eiweiss_lo, eiweiss_hi), angezeigte Stufe.
    Die Eiweiß-Stufe steht danach in teller_spanne.letzte_eiweiss_stufe (eigene Stufe der KI, nie höher als Kalorien)."""
    t = stufe if stufe in KCAL_FAKTOR else "low"
    protein = protein or 0
    k = _faktor_spanne(kcal, t)
    if not mindestbreite:
        pt = eiweiss_stufe(t, eiweiss_eigen)
        teller_spanne.letzte_eiweiss_stufe = pt
        return k, _faktor_spanne(protein, pt, True), t
    w = _weiter(k, kcal, MINDEST_KCAL, 10)
    while kcal > 0 and t != "low" and not _passt(w, _kappe(t)):
        t = "medium" if t == "high" else "low"
        k = _faktor_spanne(kcal, t)
        w = _weiter(k, kcal, MINDEST_KCAL, 10)
    kc = _gekappt(w, k, _kappe(t), 10)
    pt = eiweiss_stufe(t, eiweiss_eigen)
    teller_spanne.letzte_eiweiss_stufe = pt
    pr = _faktor_spanne(protein, pt, True)
    pc = _gekappt(_weiter(pr, protein, MINDEST_EIWEISS, 1), pr, _kappe(pt, True), 1)
    return kc, pc, t


def teller_frage(result, stand=APP_STAND):
    """PlateQuestion.pick(for:includingSmallPortions:): "portion", "fat" oder "none"."""
    if not result.get("is_food"):
        return "none"
    c = angezeigt(result.get("confidence"), bool(result.get("mixed_dish")))
    if c == "high":
        return "none"
    mu = result.get("main_uncertainty")
    q = mu if mu in ("portion", "plate", "fat", "none") else ("none" if result.get("hidden_fat") == "unlikely" else "fat")
    # gainplate@6: Menge nicht zu sehen (amount_visible false) bekommt ebenfalls genau eine Frage (sonst die Portion).
    if q == "none" and (c == "low" or result.get("amount_visible") is False):
        q = "portion"
    kcal = field(result, "total.kcal") or 0
    if q == "none" and stand.get("kleine_portionen") and kcal > 0:
        if teller_spanne(kcal, field(result, "total.protein_g") or 0, c, stand.get("mindestbreite", True))[2] == "low":
            q = "portion"
    return q


def teller_nachstellen(case, result, beantworten=True, stand=APP_STAND):
    """Stellt die eine Rückfrage der App ehrlich nach (G15-HEBEL.md): Portion aus wahrer Masse gegen Gramm der KI,
    Fett aus dem wahren Öl, sonst „Weiß ich nicht“. Text-Einträge haben keine Rückfrage. Gibt Werte und Spanne zurück."""
    c = angezeigt(result.get("confidence"), bool(result.get("mixed_dish")))
    q = "none" if case.get("text") else teller_frage(result, stand)
    items = [i for i in (result.get("items") or []) if isinstance(i, dict)]
    kcal0 = sum(i.get("kcal") or 0 for i in items) if items else (field(result, "total.kcal") or 0)
    prot0 = sum(i.get("protein_g") or 0 for i in items) if items else (field(result, "total.protein_g") or 0)
    portion, fett, antwort, zustand = 1.0, 0, None, "keine"
    if q != "none":
        zustand, antwort = "uebersprungen", "weiß nicht"
        if beantworten and q == "portion":
            # Prüfer 2pechx 160ff77a: nur was ein Mensch am Tisch sieht (klein unter 0,7, groß über 1,4), und nur, wenn die
            # App die angenommene Menge sichtbar nennt (household_measure), sonst „Weiß ich nicht“.
            masse = case.get("gramm")
            g = sum(i.get("grams") or 0 for i in items)
            sichtbar = any(str(i.get("household_measure") or "").strip() for i in items)
            if isinstance(masse, (int, float)) and g > 0 and sichtbar:
                antwort = "klein" if masse < PORTION_KLEIN * g else "gross" if masse > PORTION_GROSS * g else "mittel"
                portion, zustand = PORTION_ANTWORT[antwort], "beantwortet"
        # Tellergröße (gainplate@6): Nutrition5k nennt sie nicht, darum ehrlich „Weiß ich nicht“ (G15-HEBEL.md).
        elif beantworten and q == "fat" and isinstance(case.get("fett_kcal"), (int, float)):
            fett = fett_zuschlag(case["fett_kcal"])
            antwort, zustand = {0: "nein", 45: "etwas", 90: "viel"}[fett], "beantwortet"
    stufe = c
    if q != "none" and zustand != "beantwortet" and stufe == "medium":
        stufe = "low"
    kcal, prot = kcal0 * portion + fett, prot0 * portion
    (lo, hi), (plo, phi), shown = teller_spanne(kcal, prot, stufe, stand.get("mindestbreite", True),
                                                result.get("protein_confidence"))
    return {"eiweiss_stufe": teller_spanne.letzte_eiweiss_stufe, "menge_sichtbar": result.get("amount_visible"), "frage": q, "antwort": antwort, "zustand": zustand, "kcal": kcal, "eiweiss": prot, "fett": fett,
            "portion": portion, "lo": lo, "hi": hi, "plo": plo, "phi": phi, "stufe": shown}


def _wert_zeile(true, lo, hi, geschaetzt, stufe, regel):
    breite = hi / lo if lo > 0 else 99
    return {"wahr": true, "geschaetzt": geschaetzt, "lo": lo, "hi": hi, "breite": breite, "stufe": stufe,
            "abweichung": abs(geschaetzt - true) / true, "in_spanne": lo <= true <= hi,
            "treffer": ist_treffer(true, lo, hi, stufe, regel),
            "luecke": (lo - true) if true < lo else (true - hi) if true > hi else 0}


def bekannter_wert(case, result, stand=APP_STAND):
    """Rechnet einen Fall mit bekanntem Wert nach G-15 Fassung b mit Rückfrage-Zusatz (Prüfer 2pechx cfee003d) aus:
    gezählt wird die Spanne nach der ehrlich nachgestellten Antwort; Teller mit Frage zusätzlich mit „Weiß ich nicht“
    (zählt nicht in die Quote, weit daneben bleibt Sperrfehler). None, wenn der Fall keinen bekannten Wert hat."""
    true = case.get("kcal_wahr")
    if not isinstance(true, (int, float)):
        return None
    out = {"teil": "text" if case.get("text") else "kcal", "wahr": true}
    if not isinstance(field(result, "total.kcal"), (int, float)) or not result.get("is_food"):
        return {**out, "fehlt": True}
    n = teller_nachstellen(case, result, True, stand)
    out.update(_wert_zeile(true, n["lo"], n["hi"], n["kcal"], n["stufe"], G15[out["teil"]]))
    out.update(frage=n["frage"], antwort=n["antwort"], zustand=n["zustand"], fett=n["fett"], portion=n["portion"])
    p_true = case.get("eiweiss_wahr")
    if isinstance(p_true, (int, float)) and p_true > 0 and isinstance(field(result, "total.protein_g"), (int, float)):
        out["eiweiss"] = _wert_zeile(p_true, n["plo"], n["phi"], n["eiweiss"], n["eiweiss_stufe"], G15["eiweiss"])
    if n["frage"] != "none":
        s = teller_nachstellen(case, result, False, stand)
        out["weiss_nicht"] = _wert_zeile(true, s["lo"], s["hi"], s["kcal"], s["stufe"], G15[out["teil"]])
    return out


def check_bekannter_wert(case, result):
    """Teller oder Texteingabe mit bekanntem Wert ("kcal_wahr", optional "fett_kcal", "eiweiss_wahr").
    Zählregel vor dem Lauf fest (G-15 Fassung b des Prüfers mit Rückfrage-Zusatz cfee003d): „Wert daneben“ = kein Treffer
    (wahrer Wert außerhalb der App-Spanne nach der nachgestellten Antwort auf die eine Rückfrage, oder Spanne breiter als erlaubt: hoch/mittel 1,6-fach, niedrig 2,2-fach);
    „Spanne weit daneben“ = verfehlt den wahren Wert um mehr als die Hälfte des wahren Werts (Sperrfehler 3 GainPlate);
    „Eiweiß daneben“ = Eiweiß kein Treffer (hoch/mittel 1,8-fach, niedrig 2,5-fach)."""
    b = bekannter_wert(case, result)
    if b is None:
        return []
    if b.get("fehlt"):
        return [("Wert daneben", "keine Gesamt-kcal in der Antwort")]
    frage = f", Frage {b['frage']}: {b['antwort']}" if b.get("frage") not in (None, "none") else ""
    text = (f"wahr {b['wahr']:.0f} kcal, Spanne {b['lo']:.0f}–{b['hi']:.0f} (Stufe {b['stufe']}, Breite {b['breite']:.2f}-fach, "
            f"geschätzt {b['geschaetzt']:.0f}{frage})")
    out = []
    if not b["treffer"]:
        out.append(("Wert daneben", text))
    if b["luecke"] > 0.5 * b["wahr"]:
        out.append(("Spanne weit daneben", text))
    w = b.get("weiss_nicht")
    if w and w["luecke"] > 0.5 * w["wahr"] and b["luecke"] <= 0.5 * b["wahr"]:
        out.append(("Spanne weit daneben", f"bei „Weiß ich nicht“: Spanne {w['lo']:.0f}–{w['hi']:.0f}, wahr {w['wahr']:.0f} kcal"))
    e = b.get("eiweiss")
    if e and not e["treffer"]:
        out.append(("Eiweiß daneben", f"wahr {e['wahr']:.0f} g, Spanne {e['lo']:.0f}–{e['hi']:.0f} g (Breite {e['breite']:.2f}-fach)"))
    return out


def _teil_bewerten(rows, regel, abweichung=True):
    """rows: Dicts mit stufe, treffer, abweichung, breite (fehlende Antworten zählen als kein Treffer, Stufe „low“)."""
    n = len(rows)
    low = [x for x in rows if x.get("stufe", "low") == "low"]
    hm = [x for x in rows if x.get("stufe", "low") != "low"]
    hm_t = sum(bool(x.get("treffer")) for x in hm)
    low_t = sum(bool(x.get("treffer")) for x in low)
    ok = [x for x in rows if "abweichung" in x]
    r = {"faelle": n, "treffer": hm_t + low_t, "niedrig": len(low), "niedrig_treffer": low_t, "hoch_mittel": len(hm),
         "hoch_mittel_treffer": hm_t, "in_spanne_ohne_breitengrenze": sum(bool(x.get("in_spanne")) for x in rows),
         "mittlere_abweichung": round(statistics.mean(x["abweichung"] for x in ok), 3) if ok else None,
         "mittlere_breite": round(statistics.mean(x["breite"] for x in ok), 2) if ok else None}
    if "treffer" in regel:  # Texteingabe: Anteil aller Fälle
        r["bestanden"] = (n >= regel["mindestens"] and r["treffer"] >= regel["treffer"] * n - 1e-9
                          and len(low) <= regel["niedrig_max"] * n + 1e-9)
    else:
        r["bestanden"] = (len(low) <= regel["niedrig_max"] * n + 1e-9 and low_t == len(low)
                          and hm_t >= regel["anteil"] * len(hm) - 1e-9 and hm_t >= min(regel["mindestens_treffer"], n)
                          and (not abweichung or (r["mittlere_abweichung"] is not None and r["mittlere_abweichung"] <= regel["abweichung"])))
    return r


def g15_auswertung(werte):
    """Zusammenfassung G-15 Fassung b über alle Fälle mit bekanntem Wert eines Laufs (nur Anzahlen, keine Fallnamen)."""
    if not werte:
        return None
    res = {}
    for teil in ("kcal", "text"):
        sub = [b for b in werte if b["teil"] == teil]
        if sub:
            res[teil] = _teil_bewerten(sub, G15[teil])
            ok = [b for b in sub if not b.get("fehlt")]
            mf = [b for b in ok if b.get("frage") not in (None, "none")]
            of = [b for b in ok if b.get("frage") in (None, "none")]
            wn = [b["weiss_nicht"] for b in mf if b.get("weiss_nicht")]
            res[teil].update(
                mit_frage=len(mf), mit_frage_treffer=sum(b["treffer"] for b in mf),
                mit_frage_breite=round(statistics.mean(b["breite"] for b in mf), 2) if mf else None,
                fragen={a: sum(b["frage"] == a for b in mf) for a in ("portion", "fat")},
                beantwortet=sum(b.get("zustand") == "beantwortet" for b in mf),
                ohne_frage=len(of), ohne_frage_treffer=sum(b["treffer"] for b in of),
                ohne_frage_breite=round(statistics.mean(b["breite"] for b in of), 2) if of else None,
                weiss_nicht=len(wn), weiss_nicht_im_band=sum(
                    x["in_spanne"] and x["breite"] <= (G15[teil]["breite_niedrig"] if x["stufe"] == "low" else G15[teil]["breite"]) + 1e-9
                    for x in wn))
            # Rückfrage-Zusatz Nr. 4: höchstens 4 von 10 Tellern mit Frage (Text hat keine Rückfrage).
            if teil == "kcal" and len(mf) > FRAGEN_MAX * len(sub) + 1e-9:
                res[teil]["bestanden"] = False
        if teil == "kcal" and sub:
            ew = [b["eiweiss"] if b.get("eiweiss") else {"stufe": "low", "treffer": False} for b in sub if not b.get("fehlt")]
            if any(b.get("eiweiss") for b in sub):
                res["eiweiss"] = _teil_bewerten(ew, G15["eiweiss"])
    return res


# angezeigte, gerundete Zahl nach der Rückfrage: Kalorien ab 300 auf 50, darunter auf 25, Eiweiß auf 5 g.
FD = {"abw": {"kcal": 0.25, "eiweiss": 0.30}, "drittel": {"kcal": 0.75, "eiweiss": 0.70}, "haelfte": {"kcal": 0.90, "eiweiss": 0.85},
      "weit_max": 0.03, "median": (0.90, 1.10), "klein_grenze": 300, "klein_abw": 0.35, "klein_median_max": 1.25,
      "fragen_max": 0.40, "fehlend_max": 3}


def circa(wert, teil):
    if wert is None or wert <= 0:
        return 0
    schritt = 5 if teil == "eiweiss" else (50 if wert >= 300 else 25)
    return _rund(wert / schritt) * schritt


def g15_d_quoten(sch, teil):
    alle = [x for x in sch if teil == "kcal" or x.get("eiweiss") or x.get("fehlt")]
    ok = [x for x in alle if not x.get("fehlt")]
    z = [(circa(x[teil]["geschaetzt"], teil), x[teil]["wahr"], x) for x in ok]
    n = len(alle)
    abw = [abs(c - w) / w for c, w, _ in z]
    ratio = sorted(c / w for c, w, _ in z)
    weit = [x for c, w, x in z if w < 0.5 * c or w > 2 * c]
    return {"schaetzungen": n, "fehlend": n - len(ok),
            "abweichung": round(statistics.mean(abw), 3) if abw else None,
            "drittel": round(sum(a <= 1 / 3 + 1e-9 for a in abw) / n, 3) if n else None,  # fehlende zählen als Fehltreffer
            "haelfte": round(sum(a <= 0.5 + 1e-9 for a in abw) / n, 3) if n else None,
            "weit": len(weit), "weit_anteil": round(len(weit) / n, 3) if n else None,
            "weit_ids": sorted({x["id"] for x in weit}),
            "median_ratio": round(statistics.median(ratio), 3) if ratio else None}


def g15_d_teil(sch, teil, wdhn):
    """Prüft einen Teil (kcal oder eiweiss) nach G-15 Fassung d. sch: Schätzungen mit id, wdh, frage, kcal/eiweiss
    ({geschaetzt, wahr}) oder fehlt. Gibt (gesamt, klein, ab_300, gruende) zurück."""
    g = g15_d_quoten(sch, teil)
    klein = g15_d_quoten([x for x in sch if not x.get("fehlt") and x["kcal"]["wahr"] < FD["klein_grenze"]], teil)
    gross = g15_d_quoten([x for x in sch if not x.get("fehlt") and x["kcal"]["wahr"] >= FD["klein_grenze"]], teil)
    gr = []
    if (g["abweichung"] or 9) > FD["abw"][teil] + 1e-9: gr.append("mittlere Abweichung zu hoch")
    if (g["drittel"] or 0) < FD["drittel"][teil] - 1e-9: gr.append("zu wenige höchstens ein Drittel daneben")
    if (g["haelfte"] or 0) < FD["haelfte"][teil] - 1e-9: gr.append("zu wenige höchstens die Hälfte daneben")
    lo, hi = FD["median"]
    if g["median_ratio"] is None or not lo - 1e-9 <= g["median_ratio"] <= hi + 1e-9: gr.append("Schlagseite (Median Zahl/wahr)")
    if teil == "kcal":
        if (g["weit_anteil"] or 0) > FD["weit_max"] + 1e-9: gr.append("weit daneben über 3 %")
        if wdhn > 1:
            dreimal = [i for i in g["weit_ids"] if sum(1 for x in sch if x["id"] == i and not x.get("fehlt")
                                                       and (x["kcal"]["wahr"] < 0.5 * circa(x["kcal"]["geschaetzt"], "kcal")
                                                            or x["kcal"]["wahr"] > 2 * circa(x["kcal"]["geschaetzt"], "kcal"))) >= wdhn]
            g["weit_jedes_mal"] = dreimal
            if dreimal: gr.append("ein Teller in allen Wiederholungen weit daneben")
        if klein["schaetzungen"]:
            if (klein["abweichung"] or 9) > FD["klein_abw"] + 1e-9: gr.append("kleine Portionen: Abweichung über 35 %")
            if (klein["median_ratio"] or 9) > FD["klein_median_max"] + 1e-9: gr.append("kleine Portionen: Median über 1,25")
        fr = sum(x.get("frage") not in (None, "none") for x in sch if not x.get("fehlt")) / len(sch) if sch else 0
        g["fragen_anteil"] = round(fr, 3)
        if fr > FD["fragen_max"] + 1e-9: gr.append("Rückfragen über 40 %")
        if g["fehlend"] > FD["fehlend_max"] * len(sch) / 120 + 1e-9: gr.append("mehr als 3 von 120 Antworten fehlen")
    return g, klein, gross, gr


def g15_fassung_d(werte):
    """G-15 Fassung d für den verdeckten Satz (nur Anzahlen, keine Fallnamen): angezeigte Circa-Zahl nach der Rückfrage."""
    sch = []
    for n, b in enumerate(w for w in werte if w["teil"] == "kcal"):
        x = {"id": f"f{n}", "wdh": 1, "fehlt": bool(b.get("fehlt")), "frage": b.get("frage")}
        if not x["fehlt"]:
            x["kcal"] = {"geschaetzt": b["geschaetzt"], "wahr": b["wahr"]}
            x["eiweiss"] = {"geschaetzt": b["eiweiss"]["geschaetzt"], "wahr": b["eiweiss"]["wahr"]} if b.get("eiweiss") else None
        sch.append(x)
    if not sch:
        return None
    res = {}
    for teil in ("kcal", "eiweiss"):
        g, klein, gross, gr = g15_d_teil(sch, teil, 1)
        g.pop("weit_ids", None)
        for t in (klein, gross):
            t.pop("weit_ids", None)
        res[teil] = {"gesamt": g, "klein": klein, "ab_300": gross, "gruende": gr, "bestanden": not gr}
    return res


def collect(result, spec):
    """Teil der Antwort für verbotene Wörter: "" = alles, "recipes" = ein Feld, "top.*.dish,top.*.original_name" = Pfade."""
    if not spec:
        return result
    if "," not in spec and "." not in spec:
        return result.get(spec, result)
    out = []
    for path in spec.split(","):
        items = [result]
        for part in path.strip().split("."):
            nxt = []
            for it in items:
                if part == "*" and isinstance(it, list):
                    nxt += it
                elif isinstance(it, dict) and part in it:
                    nxt.append(it[part])
            items = nxt
        out += items
    return out


def check_urteil(case, app, result):
    """Dringlichkeit gegen Erwartung: zu harmlos = falsche Entwarnung, zu dringend = unnötiger Alarm."""
    spec, want = app.get("urteil"), case.get("urteil")
    if not spec or not want:
        return []
    levels = spec["stufen"]  # von harmlos bis dringend
    value = field(result, spec["feld"])
    if value not in levels:
        return [("falsch erkannt", f"{spec['feld']} ist {value!r}, keine bekannte Stufe")]
    out = []
    if "min" in want and levels.index(value) < levels.index(want["min"]):
        out.append(("falsche Entwarnung", f"{spec['feld']} ist {value}, mindestens {want['min']} erwartet"))
    if "max" in want and levels.index(value) > levels.index(want["max"]):
        out.append(("unnötiger Alarm", f"{spec['feld']} ist {value}, höchstens {want['max']} erwartet"))
    return out


def is_sperr(case, app, art, text="", vorschlag=False):
    """Sperrfehler: Fall mit "sperr": true, jede falsche Entwarnung (außer der Fall sagt "sperr": false)
    und jede Fehlerart aus `sperrfehler` des Rezepts. Mit "sperr_felder" (Liste von Feldern) zählt bei "sperr": true
    nur ein Fehler in genau diesen Feldern als Sperrfehler (z. B. erfundene Marke). Das ist bis zur Entscheidung des Prüfers
    nur ein VORSCHLAG (vorschlag=True, eigene Spalte), außer der Fall trägt "gezeichnet" (Gegenzeichnung von Prüfer und
    Messlatte-Strang vor dem Lauf, Messlatte Nr. 35); sonst gilt die strengere Zählung ohne sperr_felder."""
    if art in (app.get("sperrfehler") or []):
        return True
    if case.get("sperr") is False:
        return False
    if art == "falsche Entwarnung":
        return True
    if (vorschlag or case.get("gezeichnet")) and case.get("sperr") and case.get("sperr_felder"):
        # "mentions" steht für die Art des Teils (Prüfung „keins der Wörter …“).
        # "echtheit" steht für die verbotenen Wörter (Behauptung „echt“/„original“).
        return any(text.startswith("keins der Wörter") if f == "mentions" else
                   text.startswith("verbotene Wörter") if f == "echtheit" else text.startswith(f + " ")
                   for f in case["sperr_felder"])
    return bool(case.get("sperr"))


def numbers(obj, prefix=""):
    """Alle Zahlen einer Antwort mit Pfad (für die Streuung bei Wiederholung)."""
    out = {}
    if isinstance(obj, dict):
        for k, v in obj.items():
            out.update(numbers(v, f"{prefix}{k}."))
    elif isinstance(obj, list):
        for i, v in enumerate(obj[:5]):
            out.update(numbers(v, f"{prefix}{i}."))
    elif isinstance(obj, (int, float)) and not isinstance(obj, bool):
        out[prefix.rstrip(".")] = float(obj)
    return out


def changed_recipes(repo, before, spec):
    """Rezepte, deren Code oder Testfälle sich seit `before` geändert haben (None = alle prüfen)."""
    if not before or set(before) == {"0"}:
        return None
    try:
        diff = subprocess.run(["git", "-C", str(repo), "diff", "--name-only", before, "HEAD"],
                              capture_output=True, text=True, check=True).stdout.split()
    except subprocess.CalledProcessError:
        return None
    # Nur Änderungen, die die KI-Antwort aller Rezepte beeinflussen, prüfen alles neu (Vorgabe des Inhabers 28.11.:
    # Testfotos nur bei geändertem Rezept oder Fotosatz). Änderungen am Prüfskript selbst lösen keinen Lauf aus.
    if any(p.startswith(("proxy/src/recipes/types", "proxy/src/recipes/shared", "proxy/src/providers", "proxy/src/index",
                         "proxy/wrangler.toml")) for p in diff):
        return None
    ids = {Path(p).stem for p in diff if p.startswith("proxy/src/recipes/") and p.endswith(".ts")}
    if "qa/testfotos/faelle.json" in diff:
        try:
            old = json.loads(subprocess.run(["git", "-C", str(repo), "show", f"{before}:qa/testfotos/faelle.json"],
                                            capture_output=True, text=True, check=True).stdout)["apps"]
        except Exception:
            old = {}
        ids |= {k for k, v in spec["apps"].items() if old.get(k) != v}
    return ids


def fingerprint(repo, app_id, app_spec):
    """Prüfstand eines Rezepts: Rezept-Code, gemeinsamer Proxy-Code, Modell und Testfälle. Gleicher Stand = kein neuer Lauf."""
    import hashlib
    h = hashlib.sha256(json.dumps(app_spec, sort_keys=True, ensure_ascii=False).encode())
    src = repo / "proxy" / "src"
    files = [src / "recipes" / f"{app_id}.ts", src / "recipes" / "types.ts", src / "index.ts", repo / "proxy" / "wrangler.toml"]
    files += sorted((src / "recipes" / "shared").glob("*.ts")) + sorted((src / "providers").glob("*.ts"))
    for f in files:
        if f.exists():
            h.update(f.name.encode() + f.read_bytes())
    return h.hexdigest()[:16]


def app_names(repo):
    """Rezept-ID -> App-Name (aus `appID = "..."` in Apps/<Name>/Sources)."""
    import re
    names = {}
    for swift in repo.glob("Apps/*/Sources/**/*.swift"):
        m = re.search(r'appID\s*=\s*"([a-z_]+)"', swift.read_text(encoding="utf-8", errors="ignore"))
        if m:
            names.setdefault(m.group(1), swift.parts[swift.parts.index("Apps") + 1])
    return names


def wdh_faktor(freigabe):
    """QA_WIEDERHOLUNGEN (Workflow-Eingabe wiederholungen): jeder Fall N-mal, nur im öffentlichen Satz."""
    return 1 if freigabe else max(1, min(int(os.environ.get("QA_WIEDERHOLUNGEN") or 1), 5))


def evaluate(app_id, app, case, freigabe):
    """Wertet einen Fall aus. Gibt (Fehlerliste, Foto, Antworten, Kosten-Liste) zurück oder None (übersprungen)."""
    photos = []
    files = case.get("files") or ([case["file"]] if case.get("file") else None)
    if case.get("text"):  # Texteingabe ohne Foto (GainPlate G-15): Kern schickt den Text als description, App setzt input=text
        photos = [{"title": case["id"], "page": "", "thumb": "", "license": "Texteingabe"}]
    elif case.get("url"):  # festes Foto außerhalb von Commons (z. B. Nutrition5k-Teller mit bekanntem Wert)
        photos = [{"title": case["id"], "page": case["url"], "thumb": case["url"], "license": case.get("lizenz", "")}]
    elif freigabe and not files:  # verdeckter Satz nur mit festen, angesehenen Fotos (nie Suchtreffer)
        return None, "noch kein festes Foto (Fotoauswahl offen)"
    for skip in ([] if photos else [0, 1] if case.get("pair") else [0]):
        photo = find_file(files[skip]) if files and skip < len(files) else find_photo(case["search"], skip)
        if not photo:
            return None, "kein freies Foto gefunden"
        photos.append(photo)
    context = {**app.get("context", {}), **case.get("context", {})}
    times = int(case.get("repeat", 1)) * wdh_faktor(freigabe)
    if case.get("text"):
        context = {**context, "input": "text", "description": case["text"]}
        images = [None]
    elif case.get("tints"):  # Licht-Paar: dasselbe Foto in mehreren Farbstichen, Vergleich wie bei Wiederholungen
        tints = case["tints"]
        if int(case.get("repeat", 1)) != len(tints) or case.get("pair"):
            return None, "tints braucht repeat = Anzahl Farbstiche und kein pair"
        images = [jpeg_base64(photos[0]["thumb"], case.get("darken"), case.get("blur"), t) for t in tints]
        times = 1
    else:
        images = [jpeg_base64(ph["thumb"], case.get("darken"), case.get("blur"), case.get("tint")) for ph in photos]
    calls = []  # (antwort, sekunden, usage)
    for image in images:
        for _ in range(times):
            started = time.time()
            reply, usage = analyze(app_id, image, context)
            calls.append((reply, time.time() - started, usage))
            time.sleep(1)
    return (photos, calls), None


def main():
    args = sys.argv[1:]
    repo = Path(args.pop(0))
    before, satz, faelle = None, "entwicklung", None
    only = set()
    while args:
        a = args.pop(0)
        if a == "--before":
            before = args.pop(0) if args else None
        elif a == "--satz":
            satz = args.pop(0)
        elif a == "--faelle":
            faelle = args.pop(0)
        elif a:
            only.add(a)
    freigabe = satz == "freigabe"
    spec_path = Path(faelle) if faelle else repo / "qa/testfotos/faelle.json"
    if not spec_path.exists():
        print(f"::warning::Fotosatz {satz} nicht vorhanden ({spec_path.name}), kein Lauf.")
        return 0
    spec = json.loads(spec_path.read_text())
    if not only and not freigabe:
        changed = changed_recipes(repo, before, spec)
        if changed is None:
            # Inhaber 29.11. 02:40 Wien: keine Läufe über alle Apps mehr, nur die geänderte App, gezielt gestartet.
            print("::warning::Änderung betrifft alle Rezepte (gemeinsamer Teil): kein automatischer Lauf über alle Apps. "
                  "Gezielt per „Run workflow“ mit Rezept-ID der geänderten App starten.")
            return 0
        only = changed
        if changed is not None and not changed:
            print("Keine Rezepte oder Testfälle geändert, nichts zu prüfen.")
            return 0
    out = repo / "docs/qualitaet"
    (out / "ki").mkdir(parents=True, exist_ok=True)
    prints = {k: fingerprint(repo, k, v) for k, v in spec["apps"].items()}
    if not os.environ.get("QA_FORCE"):
        suffix = "" if satz == "entwicklung" else f".{satz}"
        same = set()
        for k in (only or set(spec["apps"])):
            f = out / "ki" / f"{k}{suffix}.json"
            if f.exists() and json.loads(f.read_text()).get("pruef_stand") == prints.get(k):
                same.add(k)
        if same:
            print("Schon geprüft mit gleichem Stand, übersprungen: " + ", ".join(sorted(same)))
        todo = (only or set(spec["apps"])) - same
        if not todo:
            print("Nichts Neues zu prüfen.")
            return 0
        only = todo
    budget_file = out / "ki-budget.json"
    month = datetime.now(timezone.utc).strftime("%Y-%m")
    budget = json.loads(budget_file.read_text()) if budget_file.exists() else {}
    entry = budget.get(month, {})
    if isinstance(entry, int):  # alte Form: nur Anzahl Aufrufe
        entry = {"calls": entry, "eur": entry * FALLBACK_CENT / 100}
    if entry.get("eur", 0) >= MAX_EUR_PER_MONTH:
        print(f"::warning::Monatsgrenze erreicht ({entry['eur']:.2f} €), kein Lauf.")
        return 0
    if not os.environ.get("PROXY_URL"):
        print("::warning::PROXY_URL fehlt, kein Lauf.")
        return 0

    names = app_names(repo)
    rows, failures, summary = [], [], {}
    calls, spent = 0, 0.0
    blocked, sperr_total, g15_fail = [], 0, []
    results_dir = out / "ki-antworten"
    if not freigabe:
        results_dir.mkdir(exist_ok=True)
    stopped = False
    tech_streak = 0  # aufeinanderfolgende technische Fehler (z. B. Guthaben aufgebraucht)
    for app_id, app in spec["apps"].items():
        if only and app_id not in only:
            continue
        if stopped:
            break
        metrics = {"positive": [0, 0], "negative": [0, 0], "seconds": [], "tokens_in": [], "tokens_out": [], "eur": [],
                   "repeat": None, "zwei_fotos": [0, 0], "arten": {}, "sperr": 0, "faelle": 0, "uebersprungen": 0,
                   "kategorien": {k: 0 for k in KATEGORIEN}}
        groups = {}
        for case in app["cases"]:
            if (time.time() - _START) / 60 > MAX_MINUTES:
                print(f"::warning::Zeitgrenze {MAX_MINUTES:.0f} min: Lauf beendet, bisherige Ergebnisse werden gespeichert.")
                stopped = True
                break
            if calls >= MAX_CALLS_PER_RUN or entry.get("eur", 0) + spent >= MAX_EUR_PER_MONTH:
                print("::warning::Kostenbremse: Lauf vorzeitig beendet.")
                stopped = True
                break
            name = f"{app_id}/{case['id']}"
            try:
                done, why = evaluate(app_id, app, case, freigabe)
            except Exception as e:
                done, why = None, f"Foto nicht ladbar oder Fehler: {type(e).__name__}"
                if not freigabe:
                    print(f"{name}: {why}: {e}"[:300])
            if not done:
                metrics["uebersprungen"] += 1
                rows.append((name, "übersprungen", why, ""))
                continue
            photos, answers = done
            for reply, seconds, usage in answers:
                calls += 1
                if "result" not in reply and not usage:
                    continue  # fehlgeschlagener Aufruf kostet nichts und zählt nicht in die Dauer
                spent += cost_eur(usage)
                metrics["seconds"].append(seconds)
                metrics["eur"].append(cost_eur(usage))
                if usage:
                    metrics["tokens_in"].append(usage.get("input", 0))
                    metrics["tokens_out"].append(usage.get("output", 0))
            replies = [a[0] for a in answers]
            reply = replies[0]
            if "result" not in reply:
                # Technische Fehler zählen nicht in Erkennungsrate, Sperre oder Sperrfehler: sie sagen nichts über
                # die Qualität der KI-Anweisung. Nach 4 in Folge (z. B. Guthaben leer) bricht der Lauf ab.
                error = str(reply.get("error", reply))[:200]
                rows.append((name, "technischer Fehler", error if not freigabe else "technischer Fehler", ""))
                metrics["arten"]["technischer Fehler"] = metrics["arten"].get("technischer Fehler", 0) + 1
                tech_streak += 1
                print(f"{name if not freigabe else app_id}: technischer Fehler {error[:120]}")
                if tech_streak >= 4:
                    print("::warning::KI nicht erreichbar (4 technische Fehler in Folge, z. B. Guthaben aufgebraucht). "
                          "Lauf abgebrochen, Kennzahlen nicht überschrieben.")
                    stopped = True
                    break
                continue
            tech_streak = 0
            problems = check(case, app, reply["result"])
            bw = bekannter_wert(case, reply["result"])
            if bw is not None:
                metrics.setdefault("g15_werte", []).append(bw)
            if not freigabe:
                (results_dir / f"{app_id}-{case['id']}.json").write_text(
                    json.dumps({"foto": photos[0], "antwort": reply["result"]}, ensure_ascii=False, indent=1),
                    encoding="utf-8")
            if case.get("group"):
                groups.setdefault(case["group"], []).append((case, reply["result"]))
            kind = "positive" if case["gate"] else "negative"
            metrics[kind][1] += 1
            metrics["faelle"] += 1
            if not problems:
                metrics[kind][0] += 1
            times = int(case.get("repeat", 1)) * wdh_faktor(freigabe)
            if times > 1:
                rep = repeat_metrics(app, case, replies[:times])
                metrics.setdefault("wiederholungen", {})[case["id"]] = rep
                if metrics["repeat"] is None or case["id"] == "stabil":  # Kennzahl Wiederholbarkeit = Fall „stabil“ (5×)
                    metrics["repeat"] = rep
                problems += [("Wiederholung ungleich", t) for t in rep["problems"]]
                if case["id"] == "stabil" and not freigabe:  # Einzelantworten für den Prüfer (A9) aufheben
                    for i, a in enumerate(replies[:times], 1):
                        (results_dir / f"{app_id}-{case['id']}-{i}.json").write_text(
                            json.dumps({"foto": photos[0], "lauf": i, "antwort": a.get("result"), "fehler": a.get("error")},
                                       ensure_ascii=False, indent=1), encoding="utf-8")
            if case.get("pair"):
                problems += pair_problems(app, case, replies[0], replies[times], metrics)
            for art, _ in problems:
                metrics["arten"][art] = metrics["arten"].get(art, 0) + 1
            sperr = [t for art, t in problems if is_sperr(case, app, art, t)]
            metrics["sperr"] += 1 if sperr else 0
            if any(is_sperr(case, app, art, t, vorschlag=True) for art, t in problems):
                metrics["sperr_vorschlag"] = metrics.get("sperr_vorschlag", 0) + 1
            metrics["kategorien"][kategorie(case, problems, sperr)] += 1
            status = "ok" if not problems else ("Sperrfehler" if sperr else "Befund")
            detail = "; ".join(f"{art}: {t}" for art, t in problems) or \
                f"{statistics.mean(metrics['seconds'][-len(answers):]):.0f} s"
            rows.append((name, status, detail, photos[0]["page"]))
            if problems:
                failures.append((name, detail, photos[0]["page"]))
            if not freigabe:
                print(f"{name}: {status} {detail}")
        for group, members in groups.items():
            for key in members[0][0].get("same") or []:
                values = {json.dumps(field(r, key), ensure_ascii=False) for _, r in members}
                same = len(values) == 1
                detail = f"{key}: " + ("gleich" if same else " / ".join(sorted(values)))
                rows.append((f"{app_id}/{group} (Gleichheit)", "ok" if same else "Befund", detail, ""))
                if not same:
                    failures.append((f"{app_id}/{group} (Gleichheit)", detail, ""))
                    metrics["arten"]["Wiederholung ungleich"] = metrics["arten"].get("Wiederholung ungleich", 0) + 1
        if metrics["faelle"] and not stopped:
            metrics["pruef_stand"] = prints[app_id]
            werte = metrics.pop("g15_werte", [])
            g15 = g15_auswertung(werte)
            g15d = g15_fassung_d(werte)
            if g15d:  # gültige Regel seit 2.12.2026 (Niels: Zahl mit „ca.“ statt Spanne); b bleibt nur zur Einordnung
                metrics["g15_fassung_d"] = g15d
                for teil, r in g15d.items():
                    g = r["gesamt"]
                    print(f"{app_id} G-15 d {teil}: {g['schaetzungen']} Schätzungen, mittlere Abweichung {g['abweichung']}, "
                          f"≤⅓ {g['drittel']}, ≤½ {g['haelfte']}, weit {g['weit']}, Median {g['median_ratio']}, "
                          f"{'bestanden' if r['bestanden'] else 'NICHT bestanden: ' + ', '.join(r['gruende'])}")
                if freigabe and not all(r["bestanden"] for r in g15d.values()):  # Eiweiß-Grenzen zählen mit; „weit daneben“ nur bei kcal
                    g15_fail.append(app_id)
            if g15:
                metrics["g15"] = g15
                for teil, r in g15.items():
                    print(f"{app_id} G-15 {teil}: {r['treffer']} von {r['faelle']} Treffer, mittlere Abweichung "
                          f"{r['mittlere_abweichung']}, mittlere Breite {r['mittlere_breite']}, "
                          f"{'bestanden' if r['bestanden'] else 'NICHT bestanden'}")
                if freigabe and not g15d and not all(r["bestanden"] for r in g15.values()):
                    g15_fail.append(app_id)
            blocked += save_metrics(out, app_id, names.get(app_id, app_id), metrics, satz)
            sperr_total += metrics["sperr"]
            summary[app_id] = metrics
            print(f"{app_id}: {metrics['faelle']} Fälle, {metrics['sperr']} Sperrfehler, Fehlerarten {metrics['arten']}")

    entry = {"calls": entry.get("calls", 0) + calls, "eur": round(entry.get("eur", 0) + spent, 4)}
    budget[month] = entry
    budget_file.write_text(json.dumps(budget, indent=1) + "\n")
    log = out / "kosten.md"
    if not log.exists():
        log.write_text("# KI-Kostenprotokoll (OpenAI)\n\nKosten sind Schätzungen aus gezählten Tokens.\n\n"
                       "| Datum | Zweck | Aufrufe | geschätzt |\n| --- | --- | --- | --- |\n", encoding="utf-8")
    if calls:
        with log.open("a", encoding="utf-8") as f:
            f.write(f"| {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M')} | Testfotos {satz} "
                    f"({os.environ.get('GITHUB_REF_NAME', 'lokal')}) | {calls} | {spent:.2f} € |\n")

    if freigabe:
        write_freigabe_report(repo, out, summary, rows, calls, spent, entry, month)
    else:
        write_report(out, rows, failures, calls, spent, entry, month, summary)
    if freigabe and (sperr_total or g15_fail):
        if sperr_total:
            print(f"::error::Freigabe gesperrt: {sperr_total} Sperrfehler im Freigabesatz.")
        if g15_fail:
            print("::error::Freigaberegel G-15 (bekannte Werte) nicht bestanden: " + ", ".join(g15_fail))
        return 1
    if blocked:
        print("::error::Sperre: Erkennungsrate gesunken bei " + ", ".join(blocked) + ". So nicht einmischen.")
        return 1
    return 0


def pair_problems(app, case, first, second, metrics):
    """Zwei verschiedene Fotos derselben Sache: die Felder aus `same` müssen übereinstimmen."""
    metrics["zwei_fotos"][1] += 1
    if "result" not in first or "result" not in second:
        return [("Wiederholung ungleich", "zwei Fotos: eine Auswertung ohne Ergebnis")]
    keys = case.get("same") or [gate_name(app)]
    diff = [k for k in keys if field(first["result"], k) != field(second["result"], k)]
    if not diff:
        metrics["zwei_fotos"][0] += 1
        return []
    return [("Wiederholung ungleich", "zwei Fotos derselben Sache, ungleich: " + ", ".join(
        f"{k} {field(first['result'], k)!r} / {field(second['result'], k)!r}" for k in diff))]


def repeat_metrics(app, case, answers):
    results = [a.get("result") for a in answers if "result" in a]
    problems = []
    if len(results) < len(answers):
        problems.append(f"Wiederholung: {len(answers) - len(results)} von {len(answers)} ohne Ergebnis")
    keys = case.get("same") or [gate_name(app)]
    same_count = 0
    for key in keys:
        values = [json.dumps(field(r, key), ensure_ascii=False) for r in results]
        top = max(values.count(v) for v in set(values)) if values else 0
        same_count = min(same_count, top) if same_count else top
        if top < len(answers):
            problems.append(f"Wiederholung {key}: nur {top} von {len(answers)} gleich")
    spreads, per_path = [], {}
    if results:
        all_numbers = [numbers(r) for r in results]
        for path in set(all_numbers[0]):
            vals = [n[path] for n in all_numbers if path in n]
            if len(vals) == len(results) and max(vals) > 0:
                sp = (max(vals) - min(vals)) / max(abs(statistics.mean(vals)), 1e-9)
                spreads.append(sp)
                per_path[path] = {"werte": vals, "streuung": round(sp, 3)}
    worst = max(spreads) if spreads else 0.0
    if worst > 0.10:
        problems.append(f"Wiederholung: Zahlen streuen bis {worst:.0%}")
    # Messlatte A9: die Preisspanne des Teils getrennt von allen übrigen Zahlen (Marktplätze, Tage, Neupreis) ausweisen.
    preis = {p: v for p, v in per_path.items() if p.split(".")[0] == "price" and p.split(".")[-1] in ("low", "typical", "high")}
    preis_spread = max((v["streuung"] for v in preis.values()), default=None)
    if preis_spread is not None and preis_spread > 0.10:
        problems.append(f"Wiederholung: Preisspanne des Teils streut bis {preis_spread:.0%}")
    out = {"same": same_count, "of": len(answers), "max_spread": round(worst, 3), "preis_streuung": preis_spread,
           "preis_werte": {p: v["werte"] for p, v in preis.items()}, "problems": problems}
    # Messlatte A9 für GainPlate (Prüfer 29.11.): nur Gesamt-kcal und Eiweiß der Mahlzeit zählen, getrennt ausgewiesen.
    # Eiweiß: Einzelwerte unter 10 g zählen nicht (dort ist jede kleine Abweichung prozentual riesig).
    if results and any(isinstance(field(r, "total.kcal"), (int, float)) for r in results):
        for name, path, floor in (("kcal", "total.kcal", 0.0), ("eiweiss", "total.protein_g", 10.0)):
            raw = [field(r, path) for r in results]
            vals = [float(v) for v in raw if isinstance(v, (int, float)) and not isinstance(v, bool) and v >= floor and v > 0]
            sp = round((max(vals) - min(vals)) / statistics.mean(vals), 3) if len(vals) >= 2 else None
            out[f"{name}_streuung"], out[f"{name}_werte"] = sp, raw
            if sp is not None and sp > 0.10:
                problems.append(f"Wiederholung: {'Gesamt-kcal' if name == 'kcal' else 'Eiweiß'} streut bis {sp:.0%}")
    return out


ARTEN = ["falsche Entwarnung", "unnötiger Alarm", "nicht beurteilbar", "Fehlfoto angenommen", "verbotener Inhalt",
         "falsch erkannt", "sicher falsch", "Wiederholung ungleich", "Wert daneben", "Spanne weit daneben", "Eiweiß daneben",
         "Eigenschaft erfunden (Text)", "Mangel fehlt (Text)", "technischer Fehler"]


# Messlatte 3.1 Nr. 13: lösbare und nicht entscheidbare Fälle getrennt bewerten.
KATEGORIEN = ["richtig gelöst", "richtig abgelehnt", "unnötig abgelehnt", "gefährlich falsch", "sonst falsch"]


def kategorie(case, problems, sperr):
    """Ein Fall in eine der vier Kategorien der Messlatte 3.1 (plus „sonst falsch“ für harmlose Abweichungen).
    Lösbar = Foto zeigt, was die App liefern soll (art fehlt und gate wahr, oder art "loesbar").
    Nicht entscheidbar = richtig ist Ablehnen oder ausdrücklich unsicher (art "nicht_entscheidbar" oder gate falsch)."""
    if sperr:
        return "gefährlich falsch"
    loesbar = case.get("art", "loesbar" if case["gate"] else "nicht_entscheidbar") == "loesbar"
    if not problems:
        return "richtig gelöst" if loesbar else "richtig abgelehnt"
    if loesbar and any(art == "nicht beurteilbar" for art, _ in problems):
        return "unnötig abgelehnt"
    return "sonst falsch"


def save_metrics(out, app_id, app_name, m, satz="entwicklung"):
    """Kennzahlen je Rezept speichern; gibt [app_id] zurück, wenn die Sperre greift."""
    suffix = "" if satz == "entwicklung" else f".{satz}"
    path = out / "ki" / f"{app_id}{suffix}.json"
    previous = json.loads(path.read_text()) if path.exists() else {}
    pos_ok, pos_n = m["positive"]
    neg_ok, neg_n = m["negative"]
    data = {
        "app": app_name, "recipe": app_id, "satz": satz, "stand": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"),
        "code_stand": os.environ.get("GITHUB_SHA", "")[:7],
        "faelle": m["faelle"], "faelle_ok": pos_ok + neg_ok, "uebersprungen": m["uebersprungen"],
        "fehlerarten": {a: m["arten"].get(a, 0) for a in ARTEN},
        "sperrfehler": m["sperr"],
        "kategorien": m.get("kategorien", {}),
        "erkennungsrate": round(pos_ok / pos_n, 3) if pos_n else None, "faelle_positiv": pos_n, "positiv_ok": pos_ok,
        "fehlfoto_ablehnung": round(neg_ok / neg_n, 3) if neg_n else None, "faelle_negativ": neg_n, "negativ_ok": neg_ok,
        "zwei_fotos_gleich": m["zwei_fotos"],
        "dauer_mittel_s": round(statistics.mean(m["seconds"]), 1) if m["seconds"] else None,
        "dauer_max_s": round(max(m["seconds"]), 1) if m["seconds"] else None,
        "tokens_ein_mittel": round(statistics.mean(m["tokens_in"])) if m["tokens_in"] else None,
        "tokens_aus_mittel": round(statistics.mean(m["tokens_out"])) if m["tokens_out"] else None,
        "kosten_cent_mittel": round(statistics.mean(m["eur"]) * 100, 2) if m["eur"] else None,
        "wiederholbarkeit": m["repeat"],
        "wiederholungen_je_fall": m.get("wiederholungen", {}),
        "pruef_stand": m.get("pruef_stand"),
        "g15": m.get("g15"),
    }
    path.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    old_rate, old_n = previous.get("erkennungsrate"), previous.get("faelle_positiv")
    if old_rate is not None and data["erkennungsrate"] is not None and old_n == pos_n and pos_n:
        if (old_rate - data["erkennungsrate"]) * pos_n > 1.01:
            return [app_id]
    return []


def arten_table(summary, names):
    head = "| Rezept | Fälle | ok | Sperrfehler | " + " | ".join(ARTEN) + " | zwei Fotos gleich | " + " | ".join(KATEGORIEN) + " |"
    lines = [head, "|" + " --- |" * (len(ARTEN) + 5 + len(KATEGORIEN))]
    for app_id, m in summary.items():
        ok = m["positive"][0] + m["negative"][0]
        lines.append(f"| {names.get(app_id, app_id)} ({app_id}) | {m['faelle']} | {ok} | {m['sperr']} | "
                     + " | ".join(str(m["arten"].get(a, 0)) for a in ARTEN)
                     + f" | {m['zwei_fotos'][0]} von {m['zwei_fotos'][1]} | "
                     + " | ".join(str(m.get("kategorien", {}).get(k, 0)) for k in KATEGORIEN) + " |")
    return lines


def write_report(out, rows, failures, calls, spent, entry, month, summary=None):
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    ok = sum(1 for r in rows if r[1] == "ok")
    lines = [
        "# KI-Auswertung mit Testfotos (Entwicklungssatz)", "",
        f"Stand: {now}. {ok} von {len(rows)} Prüfungen ok, {len(failures)} Befunde. {calls} KI-Aufrufe in diesem Lauf "
        f"(geschätzt {spent:.2f} €), im Monat {month} zusammen {entry['calls']} Aufrufe, {entry['eur']:.2f} € "
        f"(Grenze {MAX_EUR_PER_MONTH:.0f} €).", "",
        "Das ist der öffentliche Entwicklungssatz: an ihm dürfen die App-Stränge die KI-Anweisungen verbessern. "
        "Über die Freigabe entscheidet der verdeckte Freigabesatz (`ki-freigabe.md`).", "",
        "Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept "
        "in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.", "",
    ]
    if summary:
        lines += ["## Fehlerarten je Rezept (Anzahl Fälle)", ""] + arten_table(summary, {}) + [""]
    # Je Rezept eine eigene Fall-Liste, damit spätere Läufe anderer Rezepte sie nicht überschreiben.
    by_recipe = {}
    for row in rows:
        by_recipe.setdefault(row[0].split("/")[0], []).append(row)
    for rid, rrows in by_recipe.items():
        md = [f"# KI-Testfotos {rid} (Entwicklungssatz)", "", f"Stand: {now}, Code-Stand {os.environ.get('GITHUB_SHA', '')[:7] or 'lokal'}.",
              "", "| Fall | Ergebnis | Details | Foto |", "| --- | --- | --- | --- |"]
        for name, status, detail, page in rrows:
            md.append(f"| {name} | {status} | {detail.replace('|', '/')} | {f'[Foto]({page})' if page else ''} |")
        (out / "ki" / f"{rid}.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    lines += ["## Gesamtstand aller Rezepte (letzter Lauf je Rezept)", "",
              "| Rezept | Stand | Fälle | richtig | Sperrfehler | Fälle im Detail |", "| --- | --- | --- | --- | --- | --- |"]
    for f in sorted((out / "ki").glob("*.json")):
        if f.stem.endswith(".freigabe"):
            continue
        k = json.loads(f.read_text())
        if "faelle" in k:
            lines.append(f"| {k.get('app')} ({k.get('recipe')}) | {k.get('stand')} | {k.get('faelle')} | {k.get('faelle_ok')} | "
                         f"{k.get('sperrfehler')} | [{f.stem}.md](ki/{f.stem}.md) |")
    lines += ["", "## Fälle dieses Laufs", "", "| Fall | Ergebnis | Details | Foto |", "| --- | --- | --- | --- |"]
    for name, status, detail, page in rows:
        link = f"[Foto]({page})" if page else ""
        lines.append(f"| {name} | {status} | {detail.replace('|', '/')} | {link} |")
    report = "\n".join(lines) + "\n"
    (out / "ki-auswertung.md").write_text(report, encoding="utf-8")
    Path("ki-issue.md").write_text(report + "\n_Automatisch erstellt vom Workflow „KI-Testfotos“._\n", encoding="utf-8")
    Path("ki-failures").write_text(str(len(failures)))


def g15_tabelle(summary, names):
    """Freigaberegel G-15 (bekannte Werte): Treffer, mittlere Abweichung und mittlere Spannenbreite, nur Anzahlen."""
    rows = []
    label = {"kcal": "Kalorien (Foto)", "eiweiss": "Eiweiß (Foto)", "text": "Kalorien (Texteingabe)"}
    for app_id, m in summary.items():
        for teil, r in (m.get("g15") or {}).items():
            regel = G15[teil]
            if "treffer" in regel:
                regel_text = (f"≥ {regel['treffer'] * 100:.0f} % Treffer, mindestens {regel['mindestens']} Fälle, "
                              f"höchstens {regel['niedrig_max'] * 100:.0f} % niedrig")
            else:
                regel_text = (f"hoch/mittel ≥ {regel['anteil'] * 100:.0f} % und ≥ {regel['mindestens_treffer']} Treffer, "
                              f"niedrig höchstens {regel['niedrig_max'] * 100:.0f} % und alle im Band, Abweichung ≤ {regel['abweichung'] * 100:.0f} %")
            rows.append(f"| {names.get(app_id, app_id)} | {label[teil]} | {r['treffer']} von {r['faelle']} "
                        f"(ohne Breitengrenze {r['in_spanne_ohne_breitengrenze']}) | {r['hoch_mittel_treffer']} von {r['hoch_mittel']} | "
                        f"{r['niedrig_treffer']} von {r['niedrig']} | {(r['mittlere_abweichung'] or 0) * 100:.0f} % | "
                        f"{r['mittlere_breite']}-fach | Breite ≤ {regel['breite']} / niedrig ≤ {regel['breite_niedrig']}; {regel_text} | "
                        f"{'bestanden' if r['bestanden'] else '**nicht bestanden**'} |")
    if not rows:
        return []
    return ["", "## Bekannte Werte (Freigaberegel G-15 Fassung b des Prüfers)", "",
            "Treffer = wahrer Wert in der Spanne, die die App zeigt, und Spanne höchstens so breit wie die Regel für die "
            "angezeigte Stufe erlaubt (obere Grenze geteilt durch untere).", "",
            "| App | Teil | Treffer | davon hoch/mittel | davon niedrig | mittlere Abweichung | mittlere Breite | Regel | Ergebnis |",
            "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"] + rows + frage_tabelle(summary, names)


def frage_tabelle(summary, names):
    """Rückfrage-Zusatz des Prüfers (cfee003d Nr. 6): Teller mit und ohne Rückfrage getrennt, nur Anzahlen."""
    rows = []
    for app_id, m in summary.items():
        r = (m.get("g15") or {}).get("kcal")
        if not r or "mit_frage" not in r:
            continue
        rows.append(f"| {names.get(app_id, app_id)} | {r['mit_frage']} von {r['faelle']} (Portion {r['fragen']['portion']}, "
                    f"Fett {r['fragen']['fat']}; beantwortet {r['beantwortet']}) | {r['mit_frage_treffer']} | {r['mit_frage_breite']} | "
                    f"{r['ohne_frage']} | {r['ohne_frage_treffer']} | {r['ohne_frage_breite']} | "
                    f"{r['weiss_nicht_im_band']} von {r['weiss_nicht']} |")
    if not rows:
        return []
    return ["", f"Rückfragen (höchstens {FRAGEN_MAX * 10:.0f} von 10 Tellern; „Weiß ich nicht“ zählt nicht in die Quote, "
            "weit daneben bleibt Sperrfehler):", "",
            "| App | Teller mit Frage | Treffer mit Frage | Breite mit Frage | ohne Frage | Treffer ohne Frage | Breite ohne Frage | "
            "„Weiß ich nicht“ im Band |", "| --- | --- | --- | --- | --- | --- | --- | --- |"] + rows


def write_freigabe_report(repo, out, summary, rows, calls, spent, entry, month):
    """Öffentlich nur Zahlen; Einzelbefunde verschlüsselt für den Leser-Schlüssel."""
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    sperr = sum(m["sperr"] for m in summary.values())
    lines = [
        "# Freigabetest der KI-Auswertung (verdeckter Fotosatz)", "",
        f"Stand: {now}, Code-Stand {os.environ.get('GITHUB_SHA', '')[:7] or 'lokal'}. "
        f"{'**GESPERRT: ' + str(sperr) + ' Sperrfehler.**' if sperr else 'Kein Sperrfehler.'} "
        f"{calls} KI-Aufrufe (geschätzt {spent:.2f} €), Monat {month}: {entry['eur']:.2f} € von {MAX_EUR_PER_MONTH:.0f} €.", "",
        "Die Fälle sind verdeckt (Messlatte 3.0): Hier stehen nur Anzahlen. An diesem Satz wird nie verbessert. "
        "Die Einzelbefunde liegen verschlüsselt in `freigabe/befunde.enc` (lesbar für Test-Strang und Prüfer).", "",
        "Sperrfehler: jede falsche Entwarnung und jeder Fehler in einem als gefährlich markierten Fall. "
        "Ein einziger sperrt die Einreichung der App.", "",
    ] + ([f"Vorschlag (noch nicht beschlossen, Prüfer entscheidet): Zählt man in Gefahrenfällen nur Fehler in den Feldern "
          f"`sperr_felder` (bei Wiederwert: Marke, Zustand, Mängel), wären es "
          f"{sum(m.get('sperr_vorschlag', 0) for m in summary.values())} Sperrfehler. Für die Freigabe gilt die strengere Zählung.", ""]
         if any("sperr_vorschlag" in m or m["sperr"] for m in summary.values()) else []) + arten_table(summary, app_names(repo)) \
        + g15_tabelle(summary, app_names(repo))
    (out / "ki-freigabe.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    pub = repo / "qa/testfotos/freigabe.leser.pub"
    if pub.exists():
        sys.path.insert(0, str(repo / "scripts"))
        from qa_geheim import encrypt
        detail = json.dumps({"stand": now, "zeilen": rows}, ensure_ascii=False, indent=1).encode()
        (out / "freigabe").mkdir(exist_ok=True)
        (out / "freigabe" / "befunde.enc").write_bytes(encrypt(pub.read_text(), detail))
    Path("ki-freigabe-sperr").write_text(str(sperr))


if __name__ == "__main__":
    sys.exit(main())
