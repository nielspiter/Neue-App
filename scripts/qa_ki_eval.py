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
    body = json.dumps({"app": app_id, "locale": "de", "region": "DE", "context": context, "images": [image_b64]}).encode()
    headers = {"content-type": "application/json", "x-app-secret": os.environ.get("APP_SHARED_SECRET", ""), "x-device-id": "qa-ci"}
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
    return problems


# Gleiche Rechnung wie MealEstimate.range in Apps/GainPlate/Sources/Estimate.swift (wie scripts/qa_bekannte_teller.py)
KCAL_SPREAD = {"high": 0.15, "medium": 0.25, "low": 0.35}


def check_bekannter_wert(case, result):
    """Teller mit bekanntem Wert ("kcal_wahr", optional "fett_kcal"): Zählregel vor dem ersten Lauf festgelegt
    (Test-Strang 30.11.). Verglichen wird die Spanne, die die App nach der passenden Antwort auf die Fett-Frage zeigt
    (0, 90 oder 180 kcal, wie jemand antwortet, der das Öl kennt). Wahrer Wert außerhalb der Spanne = „Wert daneben“
    (zählt gegen „7 von 10 in der Spanne“). Verfehlt die Spanne den wahren Wert um mehr als die Hälfte des wahren Werts,
    ist das zusätzlich „Spanne weit daneben“ (Sperrfehler 3 im Soll GainPlate)."""
    true = case.get("kcal_wahr")
    if not isinstance(true, (int, float)):
        return []
    kcal = field(result, "total.kcal")
    if not isinstance(kcal, (int, float)):
        return [("Wert daneben", "keine Gesamt-kcal in der Antwort")]
    fett = min((0, 90, 180), key=lambda a: abs(a - case.get("fett_kcal", 0)))
    s = KCAL_SPREAD.get(result.get("confidence"), 0.35)
    mixed = bool(result.get("mixed_dish"))
    lo, hi = (kcal + fett) * (1 - s), (kcal + fett) * (1 + s + (0.3 if mixed else 0))
    if lo <= true <= hi:
        return []
    gap = (lo - true) if true < lo else (true - hi)
    text = f"wahr {true:.0f} kcal, Spanne {lo:.0f}–{hi:.0f} (geschätzt {kcal:.0f} + Fett {fett})"
    out = [("Wert daneben", text)]
    if gap > 0.5 * true:
        out.append(("Spanne weit daneben", text))
    return out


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


def evaluate(app_id, app, case, freigabe):
    """Wertet einen Fall aus. Gibt (Fehlerliste, Foto, Antworten, Kosten-Liste) zurück oder None (übersprungen)."""
    photos = []
    files = case.get("files") or ([case["file"]] if case.get("file") else None)
    if case.get("url"):  # festes Foto außerhalb von Commons (z. B. Nutrition5k-Teller mit bekanntem Wert)
        photos = [{"title": case["id"], "page": case["url"], "thumb": case["url"], "license": case.get("lizenz", "")}]
    elif freigabe and not files:  # verdeckter Satz nur mit festen, angesehenen Fotos (nie Suchtreffer)
        return None, "noch kein festes Foto (Fotoauswahl offen)"
    for skip in ([] if photos else [0, 1] if case.get("pair") else [0]):
        photo = find_file(files[skip]) if files and skip < len(files) else find_photo(case["search"], skip)
        if not photo:
            return None, "kein freies Foto gefunden"
        photos.append(photo)
    context = {**app.get("context", {}), **case.get("context", {})}
    times = int(case.get("repeat", 1))
    if case.get("tints"):  # Licht-Paar: dasselbe Foto in mehreren Farbstichen, Vergleich wie bei Wiederholungen
        tints = case["tints"]
        if times != len(tints) or case.get("pair"):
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
    blocked, sperr_total = [], 0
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
            times = int(case.get("repeat", 1))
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
    if freigabe and sperr_total:
        print(f"::error::Freigabe gesperrt: {sperr_total} Sperrfehler im Freigabesatz.")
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
         "falsch erkannt", "sicher falsch", "Wiederholung ungleich", "Wert daneben", "Spanne weit daneben", "technischer Fehler"]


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
         if any("sperr_vorschlag" in m or m["sperr"] for m in summary.values()) else []) + arten_table(summary, app_names(repo))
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
