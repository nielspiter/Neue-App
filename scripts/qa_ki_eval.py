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

Aufruf: qa_ki_eval.py <repo-wurzel> [--before <commit>] [recipe-id ...]
  ohne ids: Rezepte, deren Code oder Testfälle sich seit <commit> geändert haben, sonst alle.
"""
import base64
import io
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

MAX_CALLS_PER_RUN = 320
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


def find_photo(search):
    params = {
        "action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
        "gsrsearch": f"{search} filetype:bitmap", "gsrlimit": "8", "prop": "imageinfo",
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
        return {"title": page.get("title"), "page": info.get("descriptionurl"),
                "thumb": info.get("thumburl") or info.get("url"), "license": license_name}
    return None


_photo_cache = {}


def jpeg_base64(url, darken=None, blur=None):
    from PIL import Image, ImageEnhance, ImageFilter
    if url not in _photo_cache:
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=60) as r:
            _photo_cache[url] = r.read()
    im = Image.open(io.BytesIO(_photo_cache[url])).convert("RGB")
    im.thumbnail((1024, 1024))
    if darken:  # z. B. 0.15 = sehr dunkles Foto
        im = ImageEnhance.Brightness(im).enhance(float(darken))
    if blur:  # Radius in Pixeln = verwackeltes Foto
        im = im.filter(ImageFilter.GaussianBlur(float(blur)))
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


def check(case, gate_name, result):
    problems = []
    gate = result.get(gate_name)
    if gate is not case["gate"]:
        problems.append(f"{gate_name} ist {gate}, erwartet {case['gate']}")
    if case["gate"]:
        text = json.dumps(result, ensure_ascii=False).lower()
        for key, allowed in (case.get("equals") or {}).items():
            value = field(result, key)
            if value not in allowed:
                problems.append(f"{key} ist {value!r}, erwartet eins von {allowed}")
        words = case.get("mentions") or []
        if words and not any(w in text for w in words):
            problems.append("keins der Wörter " + ", ".join(words) + " in der Antwort")
        for key, allowed in (case.get("each") or {}).items():
            list_key, sub = key.split(".", 1)
            for entry in field(result, list_key) or []:
                if field(entry, sub) not in allowed:
                    problems.append(f"{key} ist {field(entry, sub)!r}, erlaubt {allowed}")
                    break
        if case.get("forbid"):
            scope = json.dumps(result.get(case.get("forbid_in", ""), result), ensure_ascii=False).lower()
            hits = [w.strip() for w in case["forbid"] if w in scope]
            if hits:
                problems.append("verbotene Wörter: " + ", ".join(hits))
    return problems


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
    if any(p.startswith(("scripts/qa_ki_eval", "qa/testfotos/local_proxy", "proxy/src/recipes/types", "proxy/src/recipes/shared",
                         "proxy/src/providers", "proxy/src/index", ".github/workflows/ki-testfotos")) for p in diff):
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


def app_names(repo):
    """Rezept-ID -> App-Name (aus `appID = "..."` in Apps/<Name>/Sources)."""
    import re
    names = {}
    for swift in repo.glob("Apps/*/Sources/**/*.swift"):
        m = re.search(r'appID\s*=\s*"([a-z_]+)"', swift.read_text(encoding="utf-8", errors="ignore"))
        if m:
            names.setdefault(m.group(1), swift.parts[swift.parts.index("Apps") + 1])
    return names


def main():
    args = sys.argv[1:]
    repo = Path(args.pop(0))
    before = None
    if args and args[0] == "--before":
        args.pop(0)
        before = args.pop(0) if args else None
    only = set(args)
    spec = json.loads((repo / "qa/testfotos/faelle.json").read_text())
    if not only:
        changed = changed_recipes(repo, before, spec)
        only = changed if changed is not None else set()
        if changed is not None and not changed:
            print("Keine Rezepte oder Testfälle geändert, nichts zu prüfen.")
            return 0
    out = repo / "docs/qualitaet"
    (out / "ki").mkdir(parents=True, exist_ok=True)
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
    rows, failures = [], []
    calls, spent = 0, 0.0
    blocked = []
    results_dir = out / "ki-antworten"
    results_dir.mkdir(exist_ok=True)
    stopped = False
    for app_id, app in spec["apps"].items():
        if only and app_id not in only:
            continue
        if stopped:
            break
        metrics = {"positive": [0, 0], "negative": [0, 0], "seconds": [], "tokens_in": [], "tokens_out": [], "eur": [],
                   "repeat": None}
        groups = {}
        for case in app["cases"]:
            if calls >= MAX_CALLS_PER_RUN or entry.get("eur", 0) + spent >= MAX_EUR_PER_MONTH:
                print("::warning::Kostenbremse: Lauf vorzeitig beendet.")
                stopped = True
                break
            name = f"{app_id}/{case['id']}"
            try:
                photo = find_photo(case["search"])
            except Exception as e:
                rows.append((name, "übersprungen", f"Fotosuche fehlgeschlagen: {e}", "")); continue
            if not photo:
                rows.append((name, "übersprungen", "kein freies Foto gefunden", "")); continue
            try:
                image = jpeg_base64(photo["thumb"], case.get("darken"), case.get("blur"))
            except Exception as e:
                rows.append((name, "übersprungen", f"Foto nicht ladbar: {e}", photo["page"])); continue
            context = {**app.get("context", {}), **case.get("context", {})}
            times = int(case.get("repeat", 1))
            answers = []
            for _ in range(times):
                started = time.time()
                reply, usage = analyze(app_id, image, context)
                seconds = time.time() - started
                calls += 1
                spent += cost_eur(usage)
                metrics["seconds"].append(seconds)
                metrics["eur"].append(cost_eur(usage))
                if usage:
                    metrics["tokens_in"].append(usage.get("input", 0))
                    metrics["tokens_out"].append(usage.get("output", 0))
                answers.append(reply)
                time.sleep(1)
            reply = answers[0]
            if "result" not in reply:
                problems = [f"Fehler: {reply.get('error', reply)}"]
            else:
                problems = check(case, app["gate"], reply["result"])
                (results_dir / f"{app_id}-{case['id']}.json").write_text(
                    json.dumps({"foto": photo, "antwort": reply["result"]}, ensure_ascii=False, indent=1), encoding="utf-8")
                if case.get("group"):
                    groups.setdefault(case["group"], []).append((case, reply["result"]))
            kind = "positive" if case["gate"] else "negative"
            metrics[kind][1] += 1
            if not problems:
                metrics[kind][0] += 1
            if times > 1:
                metrics["repeat"] = repeat_metrics(app, case, answers)
                if metrics["repeat"]["problems"]:
                    problems += metrics["repeat"]["problems"]
            status = "ok" if not problems else "Befund"
            detail = "; ".join(problems) or f"{statistics.mean(metrics['seconds'][-times:]):.0f} s"
            rows.append((name, status, detail, photo["page"]))
            if problems:
                failures.append((name, detail, photo["page"]))
            print(f"{name}: {status} {detail}")
        for group, members in groups.items():
            for key in members[0][0].get("same") or []:
                values = {json.dumps(field(r, key), ensure_ascii=False) for _, r in members}
                same = len(values) == 1
                detail = f"{key}: " + ("gleich" if same else " / ".join(sorted(values)))
                rows.append((f"{app_id}/{group} (Gleichheit)", "ok" if same else "Befund", detail, ""))
                if not same:
                    failures.append((f"{app_id}/{group} (Gleichheit)", detail, ""))
        if metrics["positive"][1] + metrics["negative"][1]:
            blocked += save_metrics(out, app_id, names.get(app_id, app_id), metrics)

    entry = {"calls": entry.get("calls", 0) + calls, "eur": round(entry.get("eur", 0) + spent, 4)}
    budget[month] = entry
    budget_file.write_text(json.dumps(budget, indent=1) + "\n")
    log = out / "kosten.md"
    if not log.exists():
        log.write_text("# KI-Kostenprotokoll (OpenAI)\n\nGemeinsamer Deckel 10 € im Monat (Niels, 28.11.2026): 7 € Testfotos, 3 € Zweitprüfung der Bildschirmfotos.\n"
                       "Kosten sind Schätzungen aus gezählten Tokens.\n\n| Datum | Zweck | Aufrufe | geschätzt |\n| --- | --- | --- | --- |\n", encoding="utf-8")
    if calls:
        with log.open("a", encoding="utf-8") as f:
            f.write(f"| {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M')} | Testfotos ({os.environ.get('GITHUB_REF_NAME', 'lokal')}) | {calls} | {spent:.2f} € |\n")

    write_report(out, rows, failures, calls, spent, entry, month)
    if blocked:
        print("::error::Sperre: Erkennungsrate gesunken bei " + ", ".join(blocked) + ". So nicht einmischen.")
        return 1
    return 0


def repeat_metrics(app, case, answers):
    results = [a.get("result") for a in answers if "result" in a]
    problems = []
    if len(results) < len(answers):
        problems.append(f"Wiederholung: {len(answers) - len(results)} von {len(answers)} ohne Ergebnis")
    keys = case.get("same") or [app["gate"]]
    same_count = 0
    for key in keys:
        values = [json.dumps(field(r, key), ensure_ascii=False) for r in results]
        top = max(values.count(v) for v in set(values)) if values else 0
        same_count = min(same_count, top) if same_count else top
        if top < len(answers):
            problems.append(f"Wiederholung {key}: nur {top} von {len(answers)} gleich")
    spreads = []
    if results:
        all_numbers = [numbers(r) for r in results]
        for path in set(all_numbers[0]):
            vals = [n[path] for n in all_numbers if path in n]
            if len(vals) == len(results) and max(vals) > 0:
                spreads.append((max(vals) - min(vals)) / max(abs(statistics.mean(vals)), 1e-9))
    worst = max(spreads) if spreads else 0.0
    if worst > 0.10:
        problems.append(f"Wiederholung: Zahlen streuen bis {worst:.0%}")
    return {"same": same_count, "of": len(answers), "max_spread": round(worst, 3), "problems": problems}


def save_metrics(out, app_id, app_name, m):
    """Kennzahlen je Rezept speichern; gibt [app_id] zurück, wenn die Sperre greift."""
    path = out / "ki" / f"{app_id}.json"
    previous = json.loads(path.read_text()) if path.exists() else {}
    pos_ok, pos_n = m["positive"]
    neg_ok, neg_n = m["negative"]
    data = {
        "app": app_name, "recipe": app_id, "stand": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"),
        "erkennungsrate": round(pos_ok / pos_n, 3) if pos_n else None, "faelle_positiv": pos_n,
        "fehlfoto_ablehnung": round(neg_ok / neg_n, 3) if neg_n else None, "faelle_negativ": neg_n,
        "dauer_mittel_s": round(statistics.mean(m["seconds"]), 1) if m["seconds"] else None,
        "dauer_max_s": round(max(m["seconds"]), 1) if m["seconds"] else None,
        "tokens_ein_mittel": round(statistics.mean(m["tokens_in"])) if m["tokens_in"] else None,
        "tokens_aus_mittel": round(statistics.mean(m["tokens_out"])) if m["tokens_out"] else None,
        "kosten_cent_mittel": round(statistics.mean(m["eur"]) * 100, 2) if m["eur"] else None,
        "wiederholbarkeit": m["repeat"],
    }
    path.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    old_rate, old_n = previous.get("erkennungsrate"), previous.get("faelle_positiv")
    if old_rate is not None and data["erkennungsrate"] is not None and old_n == pos_n and pos_n:
        if (old_rate - data["erkennungsrate"]) * pos_n > 1.01:
            return [app_id]
    return []


def write_report(out, rows, failures, calls, spent, entry, month):
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    ok = sum(1 for r in rows if r[1] == "ok")
    lines = [
        "# KI-Auswertung mit Testfotos", "",
        f"Stand: {now}. {ok} von {len(rows)} Prüfungen ok, {len(failures)} Befunde. {calls} KI-Aufrufe in diesem Lauf "
        f"(geschätzt {spent:.2f} €), im Monat {month} zusammen {entry['calls']} Aufrufe, {entry['eur']:.2f} € "
        f"(Grenze {MAX_EUR_PER_MONTH:.0f} €).", "",
        "Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`, die Kennzahlen je Rezept "
        "in `ki/`. Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.", "",
        "| Fall | Ergebnis | Details | Foto |", "| --- | --- | --- | --- |",
    ]
    for name, status, detail, page in rows:
        link = f"[Foto]({page})" if page else ""
        lines.append(f"| {name} | {status} | {detail.replace('|', '/')} | {link} |")
    report = "\n".join(lines) + "\n"
    (out / "ki-auswertung.md").write_text(report, encoding="utf-8")
    Path("ki-issue.md").write_text(report + "\n_Automatisch erstellt vom Workflow „KI-Testfotos“._\n", encoding="utf-8")
    Path("ki-failures").write_text(str(len(failures)))


if __name__ == "__main__":
    sys.exit(main())
