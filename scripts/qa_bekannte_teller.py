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

# Gleiche Rechnung wie MealEstimate in Apps/GainPlate/Sources/Estimate.swift (seit 29.11. 06:10 UTC)
SPREAD = {"high": 0.15, "medium": 0.25, "low": 0.35}
MIXED_EXTRA_HIGH = 0.3


def app_range(kcal, confidence, mixed):
    s = SPREAD.get(confidence, 0.35)
    return kcal * (1 - s), kcal * (1 + s + (MIXED_EXTRA_HIGH if mixed else 0))


def shown(confidence, mixed):
    """Angezeigte Stufe wie MealEstimate.shown: gemischte Gerichte eine Stufe tiefer."""
    if not mixed:
        return confidence
    return "medium" if confidence == "high" else "low"


def stored_answers(path):
    """--nachrechnen: gespeicherte Antworten des letzten Laufs neu bewerten (kein KI-Aufruf, keine Kosten)."""
    old = {r["id"]: r for r in json.loads(Path(path).read_text(encoding="utf-8"))["faelle_einzeln"] if "geschaetzt" in r}

    def fake(case):
        r = old[case["id"]]
        return {"result": {"is_food": True, "total": {"kcal": r["geschaetzt"], "protein_g": r.get("eiweiss_geschaetzt")},
                           "confidence": r["sicherheit"], "mixed_dish": r["gemischt"], "hidden_fat": r.get("hidden_fat")}}
    return fake


def main():
    spec_path = Path(sys.argv[1])
    spec = json.loads(spec_path.read_text(encoding="utf-8"))
    recipe = spec["recipe"]
    rows = []
    fake = stored_answers(f"docs/qualitaet/teller/{recipe}.json") if "--nachrechnen" in sys.argv else None
    for case in spec["faelle"]:
        started = time.time()
        reply, _ = (fake(case), None) if fake else analyze(recipe, jpeg_base64(case["url"]), {})
        secs = time.time() - started
        res = (reply or {}).get("result", reply) or {}
        total = res.get("total") or {}
        kcal = total.get("kcal")
        if not isinstance(kcal, (int, float)) or not res.get("is_food"):
            rows.append({"id": case["id"], "satz": case.get("satz", ""), "wahr": case["kcal"], "fehler": str(reply)[:200]})
            continue
        conf = res.get("confidence", "low")
        mixed = bool(res.get("mixed_dish"))
        lo, hi = app_range(kcal, conf, mixed)
        # Antwort auf die Fett-Frage der App, wie sie jemand gibt, der das Öl kennt (0, 1 oder 2 Esslöffel).
        fett = min((0, 90, 180), key=lambda a: abs(a - case.get("fett_kcal", 0)))
        lo2, hi2 = app_range(kcal + fett, conf, mixed)
        rows.append({
            "id": case["id"], "satz": case.get("satz", ""), "wahr": case["kcal"], "geschaetzt": round(kcal),
            "fett_antwort": fett, "spanne_mit_fett": [round(lo2), round(hi2)], "in_spanne_mit_fett": lo2 <= case["kcal"] <= hi2,
            "abweichung_mit_fett": round((kcal + fett - case["kcal"]) / case["kcal"], 3),
            "hidden_fat": res.get("hidden_fat"),
            "abweichung": round((kcal - case["kcal"]) / case["kcal"], 3),
            "spanne": [round(lo), round(hi)], "in_spanne": lo <= case["kcal"] <= hi,
            "sicherheit": conf, "gemischt": mixed, "angezeigt": shown(conf, mixed),
            "eiweiss_wahr": case.get("protein_g"), "eiweiss_geschaetzt": total.get("protein_g"),
            "sekunden": round(secs, 1),
        })
        if not fake:
            time.sleep(1)
    teile = {}
    for name in sorted({r["satz"] for r in rows}):
        sub = [r for r in rows if r["satz"] == name and "geschaetzt" in r]
        if sub:
            teile[name or "alle"] = {
                "faelle": sum(r["satz"] == name for r in rows), "ausgewertet": len(sub),
                "in_spanne": sum(r["in_spanne"] for r in sub),
                "in_spanne_mit_fett": sum(r["in_spanne_mit_fett"] for r in sub),
                "mittlere_abweichung": round(statistics.mean(abs(r["abweichung"]) for r in sub), 3),
                "mittlere_abweichung_mit_fett": round(statistics.mean(abs(r["abweichung_mit_fett"]) for r in sub), 3),
                "tendenz_mit_fett": round(statistics.mean(r["abweichung_mit_fett"] for r in sub), 3),
            }
    ok = [r for r in rows if "geschaetzt" in r]
    errs = [abs(r["abweichung"]) for r in ok]
    # Welche halbe Breite hätte 8 von 10 getroffen? (Hilfe zum Einstellen der Spanne, ohne Ziel nachträglich zu ändern)
    needed = sorted(errs)[max(0, int(len(errs) * 0.8) - 1)] if errs else None
    summary = {
        "nachgerechnet": bool(fake),
        "recipe": recipe, "stand": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"),
        "quelle": "Nutrition5k (CC BY 4.0)", "faelle": len(rows), "ausgewertet": len(ok),
        "in_spanne": sum(r["in_spanne"] for r in ok),
        "mittlere_abweichung": round(statistics.mean(errs), 3) if errs else None,
        "median_abweichung": round(statistics.median(errs), 3) if errs else None,
        "tendenz": round(statistics.mean(r["abweichung"] for r in ok), 3) if ok else None,
        "halbe_breite_fuer_80_prozent": round(needed, 3) if needed is not None else None,
        "ziel": "mindestens 7 von 10 in der Spanne, mittlere Abweichung höchstens 25 %",
        "teile": teile,
        "faelle_einzeln": rows,
    }
    out = Path("docs/qualitaet/teller")
    out.mkdir(parents=True, exist_ok=True)
    (out / f"{recipe}.json").write_text(json.dumps(summary, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    md = [f"# {recipe}: Teller mit bekanntem Wert", "",
          f"Stand {summary['stand']}, Quelle Nutrition5k (nachgewogen, CC BY 4.0). Ziel: {summary['ziel']}.", "",
          *(["_Nachgerechnet mit der Spannen-Rechnung von heute aus den gespeicherten Antworten des letzten Laufs, ohne neuen KI-Aufruf._", ""] if fake else []),
          f"**{summary['in_spanne']} von {len(ok)} in der Spanne**, mittlere Abweichung "
          f"{(summary['mittlere_abweichung'] or 0) * 100:.0f} %, Tendenz {(summary['tendenz'] or 0) * 100:+.0f} %.", "",
          ]
    for name, t in teile.items():
        md.append(f"- **{name}**: {t['in_spanne']} von {t['ausgewertet']} in der Spanne ohne Fett-Antwort, "
                  f"{t['in_spanne_mit_fett']} mit passender Fett-Antwort; mittlere Abweichung {t['mittlere_abweichung'] * 100:.0f} % "
                  f"bzw. {t['mittlere_abweichung_mit_fett'] * 100:.0f} %, Tendenz mit Fett {t['tendenz_mit_fett'] * 100:+.0f} %")
    md += ["", "| Fall | Teil | wahr | geschätzt | Spanne | Fett-Antwort | Spanne mit Fett | Sicherheit | Treffer ohne / mit Fett |",
           "|---|---|---|---|---|---|---|---|---|"]
    for r in rows:
        if "geschaetzt" in r:
            md.append(f"| {r['id']} | {r['satz']} | {r['wahr']} | {r['geschaetzt']} | {r['spanne'][0]}–{r['spanne'][1]} | +{r['fett_antwort']} | "
                      f"{r['spanne_mit_fett'][0]}–{r['spanne_mit_fett'][1]} | {r['angezeigt']} (KI: {r['sicherheit']}) | "
                      f"{'ja' if r['in_spanne'] else 'nein'} / {'ja' if r['in_spanne_mit_fett'] else 'nein'} |")
        else:
            md.append(f"| {r['id']} | {r['satz']} | {r['wahr']} | Fehler | | | | | nein |")
    (out / f"{recipe}.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print("\n".join(md))


if __name__ == "__main__":
    main()
