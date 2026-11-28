#!/usr/bin/env python3
"""Prüft die Qualität der KI-Auswertung mit echten Testfotos (Wikimedia Commons, freie Lizenzen).

Für jeden Fall in qa/testfotos/faelle.json: passendes Foto suchen, über den Proxy auswerten lassen,
Antwort gegen die Erwartung prüfen (Ja/Nein-Feld, Feldwerte, erwähnte Wörter, verbotene Wörter).
Kostenbremse: höchstens MAX_CALLS_PER_RUN Aufrufe je Lauf und MAX_CALLS_PER_MONTH im Monat
(Zähler in docs/qualitaet/ki-budget.json). Nötig: PROXY_URL (in der CI der lokal gestartete Proxy dieses Zweigs, siehe qa/testfotos/local_proxy.ts).
Aufruf: qa_ki_eval.py <repo-wurzel> [recipe-id ...]   (ohne ids: alle)
"""
import base64
import io
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

MAX_CALLS_PER_RUN = 60
MAX_CALLS_PER_MONTH = 700  # Anteil am gemeinsamen Deckel von 10 €/Monat: 7 € (bei höchstens 1 Cent je Aufruf)
CENT_PER_CALL = 1.0  # vorsichtige Schätzung je Foto-Auswertung
UA = "foto-ki-qa/1.0 (automatic quality test; github actions)"


def http_json(url, data=None, headers=None, timeout=90):
    req = urllib.request.Request(url, data=data, headers={"User-Agent": UA, **(headers or {})})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.load(r)


def find_photo(search, skip=()):
    params = {
        "action": "query", "format": "json", "generator": "search", "gsrnamespace": "6",
        "gsrsearch": f"{search} filetype:bitmap", "gsrlimit": "8", "prop": "imageinfo",
        "iiprop": "url|mime|extmetadata", "iiurlwidth": "1024",
    }
    url = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)
    for attempt in range(5):
        try:
            data = http_json(url)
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
        meta = info.get("extmetadata") or {}
        license_name = (meta.get("LicenseShortName") or {}).get("value", "")
        if not license_name or "fair use" in license_name.lower():
            continue
        if page.get("title") in skip:
            continue
        return {"title": page.get("title"), "page": info.get("descriptionurl"), "thumb": info.get("thumburl") or info.get("url"),
                "license": license_name}
    return None


def jpeg_base64(url, darken=None, blur=None):
    from PIL import Image, ImageEnhance, ImageFilter
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=60) as r:
        raw = r.read()
    im = Image.open(io.BytesIO(raw)).convert("RGB")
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
            return http_json(url, data=body, headers=headers, timeout=120)
        except urllib.error.HTTPError as e:
            payload = e.read().decode(errors="replace")[:300]
            if e.code in (429, 503) and attempt < 3:
                time.sleep(10 * (attempt + 1))
                continue
            return {"error": f"HTTP {e.code}: {payload}"}
        except Exception as e:  # Zeitüberschreitung o. ä.
            if attempt < 3:
                time.sleep(5)
                continue
            return {"error": f"{type(e).__name__}: {e}"}
    return {"error": "keine Antwort"}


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
            # "items.material": [""] = dieses Feld muss in jedem Eintrag der Liste einen erlaubten Wert haben
            list_key, sub = key.split(".", 1)
            for entry in field(result, list_key) or []:
                if field(entry, sub) not in allowed:
                    problems.append(f"{key} ist {field(entry, sub)!r}, erlaubt {allowed}")
                    break
        if case.get("forbid"):
            scope = json.dumps(result.get(case.get("forbid_in", ""), result), ensure_ascii=False).lower()
            hits = [w.strip() for w in case["forbid"] if w in scope]
            if hits:
                problems.append("verbotene Zutaten trotz Vorgabe: " + ", ".join(hits))
    return problems


def main():
    repo = Path(sys.argv[1])
    only = set(sys.argv[2:])
    spec = json.loads((repo / "qa/testfotos/faelle.json").read_text())
    out = repo / "docs/qualitaet"
    out.mkdir(parents=True, exist_ok=True)
    budget_file = out / "ki-budget.json"
    month = datetime.now(timezone.utc).strftime("%Y-%m")
    budget = json.loads(budget_file.read_text()) if budget_file.exists() else {}
    used = budget.get(month, 0)
    if used >= MAX_CALLS_PER_MONTH:
        print(f"::warning::Monatsgrenze erreicht ({used} Aufrufe), kein Lauf.")
        return 0
    if not os.environ.get("PROXY_URL"):
        print("::warning::PROXY_URL fehlt, kein Lauf.")
        return 0

    rows, failures, calls = [], [], 0
    groups = {}  # Gruppe -> Liste (Fall, Antwort) für Gleichheits-Prüfungen
    results_dir = out / "ki-antworten"
    results_dir.mkdir(exist_ok=True)
    for app_id, app in spec["apps"].items():
        if only and app_id not in only:
            continue
        for case in app["cases"]:
            if calls >= MAX_CALLS_PER_RUN or used + calls >= MAX_CALLS_PER_MONTH:
                print("::warning::Kostenbremse: Lauf vorzeitig beendet.")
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
            started = time.time()
            reply = analyze(app_id, image, context)
            calls += 1
            seconds = time.time() - started
            if "result" not in reply:
                problems = [f"Fehler: {reply.get('error', reply)}"]
            else:
                problems = check(case, app["gate"], reply["result"])
                if case.get("group"):
                    groups.setdefault(f"{app_id}/{case['group']}", []).append((case, reply["result"]))
                (results_dir / f"{app_id}-{case['id']}.json").write_text(
                    json.dumps({"foto": photo, "antwort": reply["result"]}, ensure_ascii=False, indent=1), encoding="utf-8")
            status = "ok" if not problems else "Befund"
            detail = "; ".join(problems) or f"{seconds:.0f} s"
            rows.append((name, status, detail, photo["page"]))
            if problems:
                failures.append((name, detail, photo["page"]))
            print(f"{name}: {status} {detail}")
            time.sleep(4)  # schont Proxy und Wikimedia

    for group, members in groups.items():
        keys = members[0][0].get("same") or []
        for key in keys:
            values = {json.dumps(field(r, key), ensure_ascii=False) for _, r in members}
            ok_same = len(values) == 1
            detail = f"{key}: " + (" / ".join(sorted(values)) if not ok_same else "gleich")
            rows.append((f"{group} (Gleichheit)", "ok" if ok_same else "Befund", detail, ""))
            if not ok_same:
                failures.append((f"{group} (Gleichheit)", detail, ""))

    budget[month] = used + calls
    budget_file.write_text(json.dumps(budget, indent=1) + "\n")
    log = out / "kosten.md"
    if not log.exists():
        log.write_text("# KI-Kostenprotokoll (OpenAI)\n\nGemeinsamer Deckel 10 € im Monat (Niels, 28.11.2026): 7 € Testfotos, 3 € Zweitprüfung der Bildschirmfotos.\n"
                       "Kosten sind vorsichtige Schätzungen.\n\n| Datum | Zweck | Aufrufe | geschätzt |\n| --- | --- | --- | --- |\n", encoding="utf-8")
    if calls:
        with log.open("a", encoding="utf-8") as f:
            f.write(f"| {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M')} | Testfotos ({os.environ.get('GITHUB_REF_NAME', 'lokal')}) | {calls} | {calls * CENT_PER_CALL / 100:.2f} € |\n")
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    ok = sum(1 for r in rows if r[1] == "ok")
    lines = [
        "# KI-Auswertung mit Testfotos", "",
        f"Stand: {now}. {ok} von {len(rows)} Fällen ok, {len(failures)} Befunde, {calls} KI-Aufrufe in diesem Lauf, "
        f"{used + calls} im Monat {month} (Grenze {MAX_CALLS_PER_MONTH}, geschätzt höchstens {(used + calls) * CENT_PER_CALL / 100:.2f} €).", "",
        "Fälle stehen in `qa/testfotos/faelle.json`, die vollständigen Antworten in `ki-antworten/`. "
        "Ein Befund kann auch an einem unpassenden Suchfoto liegen: dann den Suchbegriff schärfen.", "",
        "| Fall | Ergebnis | Details | Foto |", "| --- | --- | --- | --- |",
    ]
    for name, status, detail, page in rows:
        link = f"[Foto]({page})" if page else ""
        lines.append(f"| {name} | {status} | {detail.replace('|', '/')} | {link} |")
    report = "\n".join(lines) + "\n"
    (out / "ki-auswertung.md").write_text(report, encoding="utf-8")
    Path("ki-issue.md").write_text(report + "\n_Automatisch erstellt vom Workflow „KI-Testfotos“._\n", encoding="utf-8")
    Path("ki-failures").write_text(str(len(failures)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
