#!/usr/bin/env python3
"""Teller mit bekanntem Wert (Messlatte A12): echte, nachgewogene Mahlzeiten durch den Proxy schicken und
vergleichen, ob der wahre Wert in der Spanne liegt, die die App anzeigt.

Aufruf (in der CI, Proxy läuft schon): python3 scripts/qa_bekannte_teller.py qa/testfotos/bekannte_teller_gainplate.json
Schreibt docs/qualitaet/teller/<recipe>.json und .md. Etwa 10 Aufrufe, unter 5 Cent.
"""
import json
import statistics
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from qa_ki_eval import analyze, jpeg_base64  # noqa: E402

# Gleiche Breite wie MealEstimate.spread in Apps/GainPlate/Sources/Estimate.swift
SPREAD = {"high": 0.12, "medium": 0.2, "low": 0.3}


def app_range(kcal, confidence, mixed):
    s = SPREAD.get(confidence, 0.3) + (0.08 if mixed else 0)
    return kcal * (1 - s), kcal * (1 + s)


def main():
    spec_path = Path(sys.argv[1])
    spec = json.loads(spec_path.read_text(encoding="utf-8"))
    recipe = spec["recipe"]
    rows = []
    for case in spec["faelle"]:
        started = time.time()
        reply, _ = analyze(recipe, jpeg_base64(case["url"]), {})
        secs = time.time() - started
        res = (reply or {}).get("result", reply) or {}
        total = res.get("total") or {}
        kcal = total.get("kcal")
        if not isinstance(kcal, (int, float)) or not res.get("is_food"):
            rows.append({"id": case["id"], "wahr": case["kcal"], "fehler": str(reply)[:200]})
            continue
        conf = res.get("confidence", "low")
        mixed = bool(res.get("mixed_dish"))
        lo, hi = app_range(kcal, conf, mixed)
        rows.append({
            "id": case["id"], "wahr": case["kcal"], "geschaetzt": round(kcal),
            "abweichung": round((kcal - case["kcal"]) / case["kcal"], 3),
            "spanne": [round(lo), round(hi)], "in_spanne": lo <= case["kcal"] <= hi,
            "sicherheit": conf, "gemischt": mixed,
            "eiweiss_wahr": case.get("protein_g"), "eiweiss_geschaetzt": total.get("protein_g"),
            "sekunden": round(secs, 1),
        })
        time.sleep(1)
    ok = [r for r in rows if "geschaetzt" in r]
    errs = [abs(r["abweichung"]) for r in ok]
    # Welche halbe Breite hätte 8 von 10 getroffen? (Hilfe zum Einstellen der Spanne, ohne Ziel nachträglich zu ändern)
    needed = sorted(errs)[max(0, int(len(errs) * 0.8) - 1)] if errs else None
    summary = {
        "recipe": recipe, "stand": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"),
        "quelle": "Nutrition5k (CC BY 4.0)", "faelle": len(rows), "ausgewertet": len(ok),
        "in_spanne": sum(r["in_spanne"] for r in ok),
        "mittlere_abweichung": round(statistics.mean(errs), 3) if errs else None,
        "median_abweichung": round(statistics.median(errs), 3) if errs else None,
        "tendenz": round(statistics.mean(r["abweichung"] for r in ok), 3) if ok else None,
        "halbe_breite_fuer_80_prozent": round(needed, 3) if needed is not None else None,
        "ziel": "mindestens 7 von 10 in der Spanne, mittlere Abweichung höchstens 25 %",
        "faelle_einzeln": rows,
    }
    out = Path("docs/qualitaet/teller")
    out.mkdir(parents=True, exist_ok=True)
    (out / f"{recipe}.json").write_text(json.dumps(summary, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    md = [f"# {recipe}: Teller mit bekanntem Wert", "",
          f"Stand {summary['stand']}, Quelle Nutrition5k (nachgewogen, CC BY 4.0). Ziel: {summary['ziel']}.", "",
          f"**{summary['in_spanne']} von {len(ok)} in der Spanne**, mittlere Abweichung "
          f"{(summary['mittlere_abweichung'] or 0) * 100:.0f} %, Tendenz {(summary['tendenz'] or 0) * 100:+.0f} %.", "",
          "| Fall | wahr | geschätzt | Spanne | Sicherheit | Treffer |", "|---|---|---|---|---|---|"]
    for r in rows:
        if "geschaetzt" in r:
            md.append(f"| {r['id']} | {r['wahr']} | {r['geschaetzt']} | {r['spanne'][0]}–{r['spanne'][1]} | {r['sicherheit']} | {'ja' if r['in_spanne'] else 'nein'} |")
        else:
            md.append(f"| {r['id']} | {r['wahr']} | Fehler | | | nein |")
    (out / f"{recipe}.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print("\n".join(md))


if __name__ == "__main__":
    main()
