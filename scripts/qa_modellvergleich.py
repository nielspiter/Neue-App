#!/usr/bin/env python3
"""Modellvergleich (Messlatte 3.2 Nr. 24/25): Liegt die Schwäche am Modell, an der Bildschärfe oder am Rezept?

Je Fall dieselbe Aufgabe in mehreren Varianten (qa/modellvergleich/faelle.json, "varianten"):
  mit Rezept über den lokalen Vermittler (je Variante ein eigener Port mit OPENAI_MODEL und DETAIL),
  ohne Rezept direkt an OpenAI mit einer schlichten Frage, wie sie jemand in der ChatGPT-App stellen würde.
Bildgröße je Variante (1280 wie die App heute, 2048 wie mit sendsFineDetail). Kostenbremse: budget_eur je Lauf.
Reihenfolge: erst alle Fälle mit den günstigen Varianten, dann die teuren Fall für Fall, bis das Geld reicht.

Ausgabe: docs/qualitaet/modellvergleich/ (Antworten je Fall, Fotos, Bericht mit Kosten je Auswertung).
Die Bewertung richtig/teilweise/falsch macht der Test-Strang danach von Hand gegen die feste "wahrheit".

Aufruf: qa_modellvergleich.py <repo>   Umgebung: OPENAI_API_KEY, PORTS='{"A heute": 8791, ...}'
"""
import base64
import io
import json
import os
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import qa_ki_eval as q  # noqa: E402

# USD je 1 Mio. Token (Standard), Stand Nov. 2026 laut OpenAI-Preisliste (über puter.com/morphllm.com gegengelesen).
PREISE = {"gpt-5.4-mini": (0.75, 4.50), "gpt-5.4": (2.50, 15.00), "gpt-5.5": (5.00, 30.00),
          "gpt-6.1-terra": (1.00, 5.00), "gpt-6.2-sol": (2.00, 10.00), "gpt-6.2-astra": (8.00, 40.00)}
USD_EUR = 0.92


def eur(model, usage):
    p_in, p_out = PREISE.get(model, (8.0, 40.0))
    return (usage.get("input", 0) * p_in + usage.get("output", 0) * p_out) / 1e6 * USD_EUR


def original(case, synth_dir):
    if case.get("synth"):
        return (synth_dir / f"{case['synth']}.jpg").read_bytes(), ""
    if case.get("url"):  # festes Foto außerhalb von Commons (z. B. Nutrition5k-Teller mit bekanntem Wert, GainPlate)
        req = urllib.request.Request(case["url"], headers={"User-Agent": q.UA})
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.read(), case["url"]
    photo = q.find_file(case["file"])
    if not photo:
        raise RuntimeError("Foto nicht gefunden")
    # Große Fassung holen (bis 2400 px), damit 2048 wirklich 2048 ist.
    urls = [photo["thumb"]]
    if "/thumb/" in photo["thumb"]:
        base = photo["thumb"].split("?")[0].rsplit("/", 1)[0]
        urls = [base + "/2400px-" + base.rsplit("/", 1)[1], base.replace("/thumb/", "/"), photo["thumb"]]
    data = None
    for u in urls:
        try:
            req = urllib.request.Request(u, headers={"User-Agent": q.UA})
            with urllib.request.urlopen(req, timeout=60) as r:
                body = r.read()
            from PIL import Image
            Image.open(io.BytesIO(body)).verify()  # kein Bild (z. B. Fehlerseite) -> nächste Fassung
            data = body
            break
        except Exception:  # noqa: BLE001
            time.sleep(3)
    if data is None:
        raise RuntimeError("Foto nicht ladbar")
    return data, photo["page"]


def scaled(raw, px):
    from PIL import Image
    im = Image.open(io.BytesIO(raw)).convert("RGB")
    im.thumbnail((px, px))
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=85)
    return base64.b64encode(buf.getvalue()).decode(), im.size


def mit_rezept(port, recipe, image, context):
    os.environ["PROXY_URL"] = f"http://127.0.0.1:{port}"
    t = time.time()
    reply, usage = q.analyze(recipe, image, context)
    return reply, usage or {}, time.time() - t


def ohne_rezept(model, detail, image, frage):
    body = json.dumps({"model": model, "store": False, "input": [{"role": "user", "content": [
        {"type": "input_image", "image_url": f"data:image/jpeg;base64,{image}", "detail": detail},
        {"type": "input_text", "text": frage}]}]}).encode()
    req = urllib.request.Request("https://api.openai.com/v1/responses", data=body, headers={
        "content-type": "application/json", "authorization": f"Bearer {os.environ['OPENAI_API_KEY']}"})
    t = time.time()
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=300) as r:
                data = json.loads(r.read())
            text = data.get("output_text") or "".join(
                c.get("text", "") for o in data.get("output", []) for c in (o.get("content") or []) if c.get("type") == "output_text")
            u = data.get("usage") or {}
            return {"text": text, "model": data.get("model")}, {"input": u.get("input_tokens", 0), "output": u.get("output_tokens", 0)}, time.time() - t
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors="replace")[:300]
            if e.code in (429, 500, 503) and attempt < 2:
                time.sleep(10)
                continue
            return {"error": f"HTTP {e.code}: {msg}"}, {}, time.time() - t
        except Exception as e:  # noqa: BLE001
            if attempt < 2:
                time.sleep(5)
                continue
            return {"error": f"{type(e).__name__}: {e}"}, {}, time.time() - t


def main():
    repo = Path(sys.argv[1])
    spec_file = os.environ.get("SPEC", "qa/modellvergleich/faelle.json")
    spec = json.loads((repo / spec_file).read_text())
    ports = json.loads(os.environ.get("PORTS", "{}"))
    out = repo / "docs/qualitaet" / spec.get("ausgabe", "modellvergleich")
    wdh = int(spec.get("wiederholungen", 1))
    (out / "fotos").mkdir(parents=True, exist_ok=True)
    (out / "antworten").mkdir(exist_ok=True)
    synth_dir = Path(os.environ.get("SYNTH_DIR", out / "fotos"))
    budget = float(spec.get("budget_eur", 3.0))
    varianten = spec["varianten"]
    cheap = [v for v in varianten if PREISE.get(v["model"], (99,))[0] < 5]
    dear = [v for v in varianten if v not in cheap]
    images, results, spent, stopped = {}, {}, 0.0, False

    for case in spec["faelle"]:
        try:
            raw, page = original(case, synth_dir)
            from PIL import Image
            prev = io.BytesIO()
            im = Image.open(io.BytesIO(raw)).convert("RGB")
            im.thumbnail((1400, 1400))
            im.save(prev, "JPEG", quality=82)
        except Exception as e:  # noqa: BLE001
            print(f"{case['id']}: übersprungen ({type(e).__name__}: {e})")
            continue
        images[case["id"]] = (raw, page)
        (out / "fotos" / f"{case['recipe']}-{case['id']}.jpg").write_bytes(prev.getvalue())

    def run(case, v, rep=0):
        nonlocal spent
        raw, page = images[case["id"]]
        image, size = scaled(raw, v["px"])
        if v.get("ohne_rezept"):
            reply, usage, sec = ohne_rezept(v["model"], v["detail"], image, spec["ohne_rezept_frage"][case["recipe"]])
        else:
            reply, usage, sec = mit_rezept(ports[v["name"]], case["recipe"], image, case.get("context", {}))
        cost = eur(v["model"], usage) if usage else 0.0
        spent += cost
        key = f"{case['recipe']}-{case['id']}"
        name = v["name"] + (f" #{rep + 1}" if wdh > 1 else "")
        results.setdefault(key, {"fall": case, "foto": page, "varianten": {}})["varianten"][name] = {
            "model": v["model"], "detail": v["detail"], "px": list(size), "sekunden": round(sec, 1),
            "tokens": usage, "eur": round(cost, 4), "antwort": reply.get("result") or reply.get("text") or reply,
            "meta": reply.get("meta")}
        print(f"{key} [{name}]: {'Fehler ' + str(reply.get('error'))[:120] if 'error' in reply else 'ok'} "
              f"{sec:.0f} s, {cost * 100:.2f} ct (Summe {spent:.2f} €)")

    order = [(c, v, r) for r in range(wdh) for v in cheap for c in spec["faelle"] if c["id"] in images]
    order += [(c, v, r) for r in range(wdh) for c in spec["faelle"] if c["id"] in images for v in dear]
    for case, v, rep in order:
        if spent >= budget:
            print(f"::warning::Kostenbremse {budget:.2f} € erreicht, Rest übersprungen.")
            stopped = True
            break
        run(case, v, rep)

    for key, r in results.items():
        (out / "antworten" / f"{key}.json").write_text(json.dumps(r, ensure_ascii=False, indent=1), encoding="utf-8")

    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    lines = [f"# {spec.get('titel', 'Modellvergleich Rotstift und Wiederwert')} (Messlatte 3.2 Nr. 24/25)", "",
             f"Stand: {now}. Ausgaben dieses Laufs: {spent:.2f} € (Grenze {budget:.2f} €)"
             + (", vorzeitig beendet." if stopped else "."), "",
             "Varianten: " + "; ".join(f"**{v['name']}** = {v['model']}, Bildgenauigkeit {v['detail']}, {v['px']} px"
                                       + (", ohne unser Rezept" if v.get("ohne_rezept") else "") for v in varianten), "",
             "## Kosten und Dauer je Auswertung", "", "| Variante | Auswertungen | Cent je Auswertung | Token ein | Token aus | Sekunden |",
             "| --- | --- | --- | --- | --- | --- |"]
    for v in varianten:
        rows = [x for r in results.values() for n, x in r["varianten"].items() if n.split(" #")[0] == v["name"]]
        ok = [x for x in rows if x["tokens"]]
        if not ok:
            lines.append(f"| {v['name']} | {len(rows)} | – | – | – | – |")
            continue
        avg = lambda f: sum(f(x) for x in ok) / len(ok)  # noqa: E731
        lines.append(f"| {v['name']} | {len(rows)} | {avg(lambda x: x['eur']) * 100:.2f} | {avg(lambda x: x['tokens'].get('input', 0)):.0f} | "
                     f"{avg(lambda x: x['tokens'].get('output', 0)):.0f} | {avg(lambda x: x['sekunden']):.0f} |")
    lines += ["", "Bewertung je Fall (richtig / teilweise / falsch) folgt in `bewertung.md`.", ""]
    (out / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    month = datetime.now(timezone.utc).strftime("%Y-%m")
    with (repo / "docs/qualitaet/kosten.md").open("a", encoding="utf-8") as fh:
        fh.write(f"| {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M')} | Modellvergleich ({os.environ.get('GITHUB_REF_NAME', 'lokal')}) | "
                 f"{sum(len(r['varianten']) for r in results.values())} | {spent:.2f} € |\n")
    budget_file = repo / "docs/qualitaet/ki-budget.json"
    b = json.loads(budget_file.read_text()) if budget_file.exists() else {}
    e = b.setdefault(month, {"calls": 0, "eur": 0.0})
    e["calls"] += sum(len(r["varianten"]) for r in results.values())
    e["eur"] = round(e["eur"] + spent, 4)
    budget_file.write_text(json.dumps(b, indent=1) + "\n")
    print(f"Fertig: {spent:.2f} €")


if __name__ == "__main__":
    main()
