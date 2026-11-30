#!/usr/bin/env python3
"""Teller mit bekanntem Wert (Messlatte A12, Freigaberegel G-15 Fassung b mit Rückfrage-Zusatz des Prüfers):
echte, nachgewogene Mahlzeiten durch den Proxy schicken und so rechnen, wie die App die Spanne zeigt.

Die App stellt höchstens eine Rückfrage je Teller (Portion oder Fett, Apps/GainPlate/G15-HEBEL.md). Der Test stellt sie
ehrlich nach (Portion: wahre Masse gegen die Gramm der KI, klein unter 0,7, groß über 1,4, nur bei sichtbarer Menge; Fett: wahres Öl; sonst „Weiß ich nicht“) und rechnet zwei
Fassungen: (a) alle Fragen beantwortet, (b) alle Fragen „Weiß ich nicht“. Dazu drei Rechenstände der App:
Hebel 1/2 (ohne Mindestbreite), Hebel 3 (Mindestbreite ±60 kcal / ±5 g), Hebel 4 (dazu Portionsfrage bei kleinen Tellern).
Welcher Stand gilt, hängt von der Rezept-Fassung (meta.recipe) ab; berichtet werden alle drei.

Aufruf (in der CI, Proxy läuft schon): python3 scripts/qa_bekannte_teller.py qa/testfotos/bekannte_teller_gainplate.json
Mit --nachrechnen: gespeicherte Antworten neu bewerten (kein KI-Aufruf). Schreibt docs/qualitaet/teller/<recipe>-<fassung>-<modell>-<zeit>.*
"""
import json
import os
import re
import statistics
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import qa_ki_eval as q  # noqa: E402

STAENDE = [
    ("Hebel 1/2 (ohne Mindestbreite)", {"mindestbreite": False, "kleine_portionen": False}),
    ("Hebel 3 (Mindestbreite)", {"mindestbreite": True, "kleine_portionen": False}),
    ("Hebel 4 (App-Stand 64397286)", {"mindestbreite": True, "kleine_portionen": True}),
]


def fall(case):
    return {"kcal_wahr": case["kcal"], "eiweiss_wahr": case.get("protein_g"), "gramm": case.get("gramm"),
            "fett_kcal": case.get("fett_kcal", 0)}


def auswerten(rows, stand, beantworten):
    """G-15 Fassung b je Teil (abstimmung/kontrolle) für einen Rechenstand und eine Antwort-Fassung."""
    teile = {}
    for name in sorted({r["satz"] for r in rows}):
        kc, ew, einzel = [], [], []
        for r in rows:
            if r["satz"] != name:
                continue
            res = r.get("antwort") or {}
            if not isinstance(q.field(res, "total.kcal"), (int, float)) or not res.get("is_food"):
                kc.append({"stufe": "low", "treffer": False}); ew.append({"stufe": "low", "treffer": False})
                einzel.append({"id": r["id"], "fehlt": True})
                continue
            c = fall(r["case"])
            n = q.teller_nachstellen(c, res, beantworten, stand)
            k = q._wert_zeile(c["kcal_wahr"], n["lo"], n["hi"], n["kcal"], n["stufe"], q.G15["kcal"])
            k.update(frage=n["frage"], antwort=n["antwort"], zustand=n["zustand"])
            kc.append(k)
            if c["eiweiss_wahr"]:
                ew.append(q._wert_zeile(c["eiweiss_wahr"], n["plo"], n["phi"], n["eiweiss"], n["stufe"], q.G15["eiweiss"]))
            einzel.append({"id": r["id"], **{x: k[x] for x in ("wahr", "lo", "hi", "stufe", "treffer", "frage", "antwort")},
                           "geschaetzt": round(k["geschaetzt"]), "breite": round(k["breite"], 2),
                           "eiweiss": [round(ew[-1]["wahr"]), ew[-1]["lo"], ew[-1]["hi"], ew[-1]["treffer"]] if c["eiweiss_wahr"] else None})
        rk = q._teil_bewerten(kc, q.G15["kcal"])
        mf = [x for x in kc if x.get("frage") not in (None, "none")]
        rk["mit_frage"] = len(mf)
        rk["mit_frage_treffer"] = sum(x["treffer"] for x in mf)
        rk["mit_frage_breite"] = round(statistics.mean(x["breite"] for x in mf), 2) if mf else None
        of = [x for x in kc if "breite" in x and x.get("frage") in (None, "none")]
        rk["ohne_frage_treffer"] = sum(x["treffer"] for x in of)
        rk["ohne_frage_breite"] = round(statistics.mean(x["breite"] for x in of), 2) if of else None
        rk["weit_daneben"] = sum(x.get("luecke", 0) > 0.5 * x.get("wahr", 1) for x in kc)
        rk["fragen_ok"] = len(mf) <= q.FRAGEN_MAX * len(kc) + 1e-9
        rk["bestanden"] = rk["bestanden"] and rk["fragen_ok"] and rk["weit_daneben"] == 0
        re_ = q._teil_bewerten(ew, q.G15["eiweiss"]) if ew else None
        teile[name] = {"kcal": rk, "eiweiss": re_, "einzeln": einzel}
    return teile


def main():
    spec = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    recipe = spec["recipe"]
    out = Path("docs/qualitaet/teller")
    out.mkdir(parents=True, exist_ok=True)
    nach = "--nachrechnen" in sys.argv
    old = None
    if nach:
        src = next((a for a in sys.argv[2:] if a.endswith(".json")), None)
        alt = json.loads(Path(src).read_text(encoding="utf-8"))
        old = {r["id"]: r for r in alt["roh"]}
    rows, eur, secs = [], 0.0, []
    for case in spec["faelle"]:
        if old is not None:
            o = old.get(case["id"], {})
            rows.append({"id": case["id"], "satz": case.get("satz", ""), "case": case, "antwort": o.get("antwort"),
                         "fassung": o.get("fassung"), "sekunden": o.get("sekunden")})
            continue
        started = time.time()
        reply, usage = q.analyze(recipe, q.jpeg_base64(case["url"]), {})
        s = time.time() - started
        eur += q.cost_eur(usage)
        secs.append(s)
        res = (reply or {}).get("result", reply) or {}
        fassung = ((reply or {}).get("meta") or {}).get("recipe") or res.get("_recipe")
        rows.append({"id": case["id"], "satz": case.get("satz", ""), "case": case, "antwort": res, "fassung": fassung,
                     "sekunden": round(s, 1)})
        time.sleep(1)
    fassungen = sorted({r["fassung"] for r in rows if r.get("fassung")})
    fassung = fassungen[0] if len(fassungen) == 1 else ("+".join(fassungen) or "unbekannt")
    tag = re.sub(r"[^A-Za-z0-9]+", "-", fassung).strip("-")
    modell = os.environ.get("OPENAI_MODEL") or os.environ.get("QA_MODELL") or "wie wrangler.toml"
    ergebnis = {s_name: {"beantwortet": auswerten(rows, st, True), "weiss_nicht": auswerten(rows, st, False)}
                for s_name, st in STAENDE}
    summary = {"recipe": recipe, "fassung": fassung, "modell": modell, "nachgerechnet": nach,
               "stand": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"), "quelle": "Nutrition5k (CC BY 4.0)",
               "sekunden_je_foto": round(statistics.mean(secs), 1) if secs else None,
               "kosten_eur": round(eur, 4), "kosten_eur_je_1000": round(eur / len(secs) * 1000, 2) if secs else None,
               "ergebnis": ergebnis,
               "roh": [{k: r[k] for k in ("id", "satz", "antwort", "fassung", "sekunden")} for r in rows]}
    if nach:  # Zeit und Kosten des ursprünglichen Laufs behalten
        for k in ("sekunden_je_foto", "kosten_eur", "kosten_eur_je_1000", "modell"):
            summary[k] = alt.get(k, summary[k])
        modell = summary["modell"]
    # Ein Bericht je Lauf (Rezept-Fassung, Modell, Zeit), damit kein Lauf einen anderen überschreibt; Nachrechnen schreibt
    # in die Datei zurück, aus der es gelesen hat.
    if nach:
        base = Path(src).with_suffix("")
    else:
        mtag = re.sub(r"[^A-Za-z0-9]+", "-", modell).strip("-")
        base = out / f"{recipe}-{tag}-{mtag}-{datetime.now(timezone.utc).strftime('%Y%m%d-%H%M')}"
    base.with_suffix(".json").write_text(json.dumps(summary, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    md = [f"# {recipe}: Teller mit bekanntem Wert, Rezept {fassung}", "",
          f"Stand {summary['stand']}, Modell {modell}, Quelle Nutrition5k (nachgewogen, CC BY 4.0). Regel: G-15 Fassung b "
          "mit Rückfrage-Zusatz des Prüfers (gegenpruefung.md, 2pechx a3a921fe / cfee003d).", ""]
    if nach:
        md += ["_Nachgerechnet aus den gespeicherten Antworten, ohne neuen KI-Aufruf._", ""]
    if summary["sekunden_je_foto"]:
        md += [f"{len(rows)} Fotos, {summary['sekunden_je_foto']} s je Foto, geschätzt {summary['kosten_eur']:.2f} € "
               f"({summary['kosten_eur_je_1000']:.2f} € je 1.000 Fotos{', ursprünglicher Lauf' if nach else ''}).", ""]
    md += ["| Rechenstand | Antworten | Teil | kcal Treffer | hoch/mittel | niedrig (im Band) | Abw. | Breite | "
           "mit Frage (Treffer, Breite) | ohne Frage (Treffer, Breite) | weit daneben | Eiweiß Treffer | Eiweiß niedrig | Eiweiß Abw. | G-15 |",
           "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for s_name, fass in ergebnis.items():
        for a_name, teile in fass.items():
            for t_name, t in teile.items():
                k, e = t["kcal"], t["eiweiss"] or {}
                ok = k["bestanden"] and (not e or e["bestanden"])
                md.append(f"| {s_name} | {'beantwortet' if a_name == 'beantwortet' else 'Weiß ich nicht'} | {t_name} | "
                          f"{k['treffer']}/{k['faelle']} | {k['hoch_mittel_treffer']}/{k['hoch_mittel']} | {k['niedrig']} ({k['niedrig_treffer']}) | "
                          f"{(k['mittlere_abweichung'] or 0) * 100:.0f} % | {k['mittlere_breite']} | "
                          f"{k['mit_frage']} ({k['mit_frage_treffer']}, {k['mit_frage_breite']}) | "
                          f"{k['faelle'] - k['mit_frage']} ({k['ohne_frage_treffer']}, {k['ohne_frage_breite']}) | {k['weit_daneben']} | "
                          f"{e.get('treffer', '–')}/{e.get('faelle', '–')} | {e.get('niedrig', '–')} | "
                          f"{(e.get('mittlere_abweichung') or 0) * 100:.0f} % | {'bestanden' if ok else '**nicht bestanden**'} |")
    md += ["", "## Einzelne Teller (App-Stand, Fragen beantwortet)", "",
           "| Fall | Teil | wahr | geschätzt | Spanne | Stufe | Frage: Antwort | Treffer | Eiweiß wahr / Spanne |", "|---|---|---|---|---|---|---|---|---|"]
    for t_name, t in ergebnis[STAENDE[-1][0]]["beantwortet"].items():
        for x in t["einzeln"]:
            if x.get("fehlt"):
                md.append(f"| {x['id']} | {t_name} | | Fehler | | | | nein | |")
                continue
            fr = f"{x['frage']}: {x['antwort']}" if x["frage"] != "none" else "–"
            ei = f"{x['eiweiss'][0]} / {x['eiweiss'][1]}–{x['eiweiss'][2]} {'ja' if x['eiweiss'][3] else 'nein'}" if x["eiweiss"] else ""
            md.append(f"| {x['id']} | {t_name} | {x['wahr']} | {x['geschaetzt']} | {x['lo']}–{x['hi']} ({x['breite']}) | {x['stufe']} | "
                      f"{fr} | {'ja' if x['treffer'] else 'nein'} | {ei} |")
    base.with_suffix(".md").write_text("\n".join(md) + "\n", encoding="utf-8")
    print("\n".join(md))

    if secs:  # Kostenprotokoll wie qa_ki_eval.py
        qdir = Path("docs/qualitaet")
        bf = qdir / "ki-budget.json"
        month = datetime.now(timezone.utc).strftime("%Y-%m")
        budget = json.loads(bf.read_text()) if bf.exists() else {}
        e = budget.get(month, {})
        budget[month] = {"calls": e.get("calls", 0) + len(secs), "eur": round(e.get("eur", 0) + eur, 4)}
        bf.write_text(json.dumps(budget, indent=1) + "\n")
        with (qdir / "kosten.md").open("a", encoding="utf-8") as f:
            f.write(f"| {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M')} | Teller {recipe} {fassung}, {modell} "
                    f"({os.environ.get('GITHUB_REF_NAME', 'lokal')}) | {len(secs)} | {eur:.2f} € |\n")


if __name__ == "__main__":
    main()
