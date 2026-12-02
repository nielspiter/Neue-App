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


def teilname(r):
    return r["satz"] + (f" W{r['wdh']}" if r.get("wdhn", 1) > 1 else "")


def schaetzungen(rows, stand, beantworten):
    """Je Schätzung (Teller × Wiederholung) die Zeilen für kcal und Eiweiß nach der nachgestellten Rückfrage."""
    out = []
    for r in rows:
        res = r.get("antwort") or {}
        c = fall(r["case"])
        if not isinstance(q.field(res, "total.kcal"), (int, float)) or not res.get("is_food"):
            out.append({"id": r["id"], "satz": r["satz"], "wdh": r.get("wdh", 1), "fehlt": True})
            continue
        n = q.teller_nachstellen(c, res, beantworten, stand)
        k = q._wert_zeile(c["kcal_wahr"], n["lo"], n["hi"], n["kcal"], n["stufe"], q.G15["kcal"])
        e = q._wert_zeile(c["eiweiss_wahr"], n["plo"], n["phi"], n["eiweiss"], n["eiweiss_stufe"], q.G15["eiweiss"]) if c["eiweiss_wahr"] else None
        roh = sum((i.get("kcal") or 0) for i in (res.get("items") or []) if isinstance(i, dict)) or q.field(res, "total.kcal")
        out.append({"id": r["id"], "satz": r["satz"], "wdh": r.get("wdh", 1), "kcal": k, "eiweiss": e, "frage": n["frage"],
                    "roh_kcal": roh, "menge_sichtbar": n["menge_sichtbar"]})
    return out


# G-15 Fassung c (Prüfer 2pechx ed40db53, gegenpruefung.md): anteilig über alle Schätzungen, Untergrenze je Wiederholung.
FC = {"niedrig_max": 0.30, "niedrig_max_w": 0.35, "hm_min": 0.70, "hm_min_w": 0.60, "niedrig_enthalten": 0.85,
      "abw": {"kcal": 0.25, "eiweiss": 0.30}, "fragen_max": 0.40, "fragen_max_w": 0.45, "neu_hm_min": 0.65,
      "streuung_anteil": 0.85, "fehlend_max": 3, "streuung_gut": 1.3, "streuung_max": 1.6}
NEU = "neu"  # Satz-Name der 20 neu gezogenen Teller


def _quoten(sch, teil):
    rows = [x for x in sch if not x.get("fehlt") and x.get(teil)]
    n = len([x for x in sch if teil == "kcal" or x.get(teil) or x.get("fehlt")])
    low = [x[teil] for x in rows if x[teil]["stufe"] == "low"]
    hm = [x[teil] for x in rows if x[teil]["stufe"] != "low"]
    # Prüfer 75dcccc7: fehlende Antwort = Fehltreffer (hier als „niedrig“ ohne Treffer), nicht weit daneben; mehr als 3 von 120 sperrt.
    fehlt = n - len(rows)
    weit = sum(x[teil]["wahr"] < 0.5 * x[teil]["geschaetzt"] or x[teil]["wahr"] > 2 * x[teil]["geschaetzt"] for x in rows)
    return {"schaetzungen": n, "niedrig": len(low) + fehlt, "niedrig_anteil": round((len(low) + fehlt) / n, 3) if n else None,
            "niedrig_enthalten": round(sum(x["treffer"] for x in low) / (len(low) + fehlt), 3) if low or fehlt else None,
            "hoch_mittel": len(hm), "hm_treffer": sum(x["treffer"] for x in hm),
            "hm_anteil": round(sum(x["treffer"] for x in hm) / len(hm), 3) if hm else None,
            "abweichung": round(statistics.mean(x[teil]["abweichung"] for x in rows), 3) if rows else None,
            "breite": round(statistics.mean(x[teil]["breite"] for x in rows), 2) if rows else None,
            "fragen_anteil": round(sum(x.get("frage") not in (None, "none") for x in sch if not x.get("fehlt")) / len(sch), 3) if sch else None,
            "weit_daneben": weit, "fehlend": fehlt}


def fassung_c(rows, stand):
    """Bewertung nach G-15 Fassung c für den App-Stand: Fragen beantwortet, dazu „Weiß ich nicht“ (weit daneben = Sperre)."""
    sch = schaetzungen(rows, stand, True)
    wn = schaetzungen(rows, stand, False)
    wdhs = sorted({x["wdh"] for x in sch})
    res = {"wiederholungen": len(wdhs), "teile": {}}
    for teil in ("kcal", "eiweiss"):
        ges = _quoten(sch, teil)
        je = {w: _quoten([x for x in sch if x["wdh"] == w], teil) for w in wdhs}
        neu = _quoten([x for x in sch if x["satz"] == NEU], teil)
        gruende = []
        if ges["niedrig_anteil"] is None or ges["niedrig_anteil"] > FC["niedrig_max"] + 1e-9: gruende.append("niedrig über 30 %")
        if (ges["hm_anteil"] or 0) < FC["hm_min"] - 1e-9: gruende.append("hoch/mittel unter 70 %")
        if ges["niedrig_enthalten"] is not None and ges["niedrig_enthalten"] < FC["niedrig_enthalten"] - 1e-9: gruende.append("niedrig enthält unter 85 %")
        if (ges["abweichung"] or 9) > FC["abw"][teil] + 1e-9: gruende.append("Abweichung zu hoch")
        if teil == "kcal" and (ges["fragen_anteil"] or 0) > FC["fragen_max"] + 1e-9: gruende.append("Rückfragen über 40 %")
        if teil == "kcal" and ges["weit_daneben"]: gruende.append("weit daneben")
        if ges["fehlend"] > FC["fehlend_max"] * ges["schaetzungen"] / 120 + 1e-9: gruende.append("mehr als 3 von 120 Antworten fehlen")
        if neu["schaetzungen"] and (neu["hm_anteil"] or 0) < FC["neu_hm_min"] - 1e-9: gruende.append("neue Teller hoch/mittel unter 65 %")
        for w, j in je.items():
            if j["niedrig_anteil"] is None or j["niedrig_anteil"] > FC["niedrig_max_w"] + 1e-9: gruende.append(f"W{w}: niedrig über 35 %")
            if (j["hm_anteil"] or 0) < FC["hm_min_w"] - 1e-9: gruende.append(f"W{w}: hoch/mittel unter 60 %")
            if (j["abweichung"] or 9) > FC["abw"][teil] + 1e-9: gruende.append(f"W{w}: Abweichung zu hoch")
            if teil == "kcal" and (j["fragen_anteil"] or 0) > FC["fragen_max_w"] + 1e-9: gruende.append(f"W{w}: Rückfragen über 45 %")
        if teil == "kcal":
            wn_weit = _quoten(wn, "kcal")["weit_daneben"]
            ges["weiss_nicht_weit_daneben"] = wn_weit
            if wn_weit: gruende.append("weit daneben bei „Weiß ich nicht“")
        res["teile"][teil] = {"gesamt": ges, "je_wiederholung": je, "neu": neu, "gruende": gruende, "bestanden": not gruende}
    # Streuung: größter / kleinster Schätzwert je Teller über die Wiederholungen (Kalorien vor der Rückfrage).
    st = {}
    for x in sch:
        if not x.get("fehlt") and x["roh_kcal"]:
            st.setdefault(x["id"], []).append(x["roh_kcal"])
    quot = {i: max(v) / min(v) for i, v in st.items() if len(v) > 1 and min(v) > 0}
    if quot:
        gut = sum(v <= FC["streuung_gut"] + 1e-9 for v in quot.values()) / len(quot)
        schlecht = [i for i, v in quot.items() if v > FC["streuung_max"] + 1e-9]
        res["streuung"] = {"teller": len(quot), "anteil_bis_1_3": round(gut, 3), "ueber_1_6": len(schlecht),
                           "groesster": round(max(quot.values()), 2), "median": round(statistics.median(quot.values()), 2),
                           "bestanden": gut >= FC["streuung_anteil"] - 1e-9 and not schlecht}
    ok = [x for x in sch if not x.get("fehlt")]
    # gainplate@6 (G15-HEBEL.md): Menge nicht sichtbar, Tellergrößen-Frage getrennt, Eiweiß-Treffer je Eiweiß-Stufe.
    res["zusatz"] = {
        "menge_nicht_sichtbar": sum(x.get("menge_sichtbar") is False for x in ok),
        "fragen": {a: sum(x["frage"] == a for x in ok) for a in ("portion", "plate", "fat")},
        "eiweiss_je_stufe": {st: [sum(x["eiweiss"]["treffer"] for x in ok if x.get("eiweiss") and x["eiweiss"]["stufe"] == st),
                                  sum(1 for x in ok if x.get("eiweiss") and x["eiweiss"]["stufe"] == st)]
                             for st in ("high", "medium", "low")}}
    res["bestanden"] = all(t["bestanden"] for t in res["teile"].values()) and res.get("streuung", {}).get("bestanden", False)
    return res


def fassung_c_md(fc):
    def pz(v):
        return "–" if v is None else f"{v * 100:.0f} %"
    md = ["", f"## G-15 Fassung c (App-Stand, {fc['wiederholungen']} Wiederholungen, anteilig über alle Schätzungen)", "",
          "| Teil | Bereich | Schätzungen | niedrig (≤ 30 %, je W ≤ 35 %) | hoch/mittel im Band (≥ 70 %, je W ≥ 60 %, neu ≥ 65 %) | "
          "niedrig enthält (≥ 85 %) | Abweichung | Breite | Rückfragen (≤ 40 %, je W ≤ 45 %) | weit daneben | fehlend |",
          "|---|---|---|---|---|---|---|---|---|---|---|"]
    for teil, t in fc["teile"].items():
        bereiche = [("alle", t["gesamt"])] + [(f"W{w}", j) for w, j in t["je_wiederholung"].items()] + [("20 neue", t["neu"])]
        for b, x in bereiche:
            md.append(f"| {'Kalorien' if teil == 'kcal' else 'Eiweiß'} | {b} | {x['schaetzungen']} | {x['niedrig']} ({pz(x['niedrig_anteil'])}) | "
                      f"{x['hm_treffer']} von {x['hoch_mittel']} ({pz(x['hm_anteil'])}) | {pz(x['niedrig_enthalten'])} | {pz(x['abweichung'])} | "
                      f"{x['breite']} | {pz(x['fragen_anteil']) if teil == 'kcal' else '–'} | {x['weit_daneben']}{'' if teil == 'kcal' else ' (nur berichtet)'} | {x['fehlend']} |")
    md.append("")
    for teil, t in fc["teile"].items():
        md.append(f"- {'Kalorien' if teil == 'kcal' else 'Eiweiß'}: {'bestanden' if t['bestanden'] else '**nicht bestanden** (' + ', '.join(t['gruende']) + ')'}")
    s = fc.get("streuung")
    if s:
        md.append(f"- Streuung (größter / kleinster Schätzwert je Teller): {pz(s['anteil_bis_1_3'])} der {s['teller']} Teller bis 1,3 "
                  f"(nötig 85 %), {s['ueber_1_6']} über 1,6 (nötig 0), Median {s['median']}, größter {s['groesster']}: "
                  f"{'bestanden' if s['bestanden'] else '**nicht bestanden**'}")
    else:
        md.append("- Streuung: nur eine Wiederholung, nicht bewertbar")
    z = fc.get("zusatz")
    if z:
        md.append(f"- Zusatz: Menge laut KI nicht sichtbar bei {z['menge_nicht_sichtbar']} Schätzungen; Rückfragen Portion "
                  f"{z['fragen']['portion']}, Tellergröße {z['fragen']['plate']} (immer „Weiß ich nicht“, Größe unbekannt), "
                  f"Fett {z['fragen']['fat']}; Eiweiß-Treffer je Eiweiß-Stufe: "
                  + ", ".join(f"{st} {v[0]} von {v[1]}" for st, v in z["eiweiss_je_stufe"].items()))
    md += ["", f"**Gesamt nach Fassung c: {'bestanden' if fc['bestanden'] else 'nicht bestanden'}**"]
    if fc.get("verworfen"):
        md += ["", "Beim Ziehen der 20 neuen Teller verworfen (vor jedem Lauf, Foto passt nicht zur Zutatenliste):", ""]
        md += [f"- {v['id']}: {v['grund']}" for v in fc["verworfen"]]
    return md


# G-15 Fassung d (Prüfer 2pechx 50068333, Entscheidung des Inhabers 2.12.: Circa-Zahl statt Spanne). Verglichen wird die
def fassung_d(rows, stand, wertung=None):
    """Bewertung nach G-15 Fassung d. `wertung`: Satz-Name, der gewertet wird (frische Teller); sonst alle (Einstellen)."""
    sch_all = schaetzungen(rows, stand, True)
    sch = [x for x in sch_all if wertung is None or x["satz"] == wertung]
    wdhn = len({x["wdh"] for x in sch}) or 1
    res = {"gewertet": wertung or "alle (Einstellen)", "wiederholungen": wdhn, "teile": {}}
    for teil in ("kcal", "eiweiss"):
        g, klein, gross, gr = q.g15_d_teil(sch, teil, wdhn)
        res["teile"][teil] = {"gesamt": g, "klein": klein, "ab_300": gross, "je_wiederholung":
                              {w: q.g15_d_quoten([x for x in sch if x["wdh"] == w], teil) for w in sorted({x["wdh"] for x in sch})},
                              "gruende": gr, "bestanden": not gr}
    st = {}
    for x in sch:
        if not x.get("fehlt") and x["roh_kcal"]:
            st.setdefault(x["id"], []).append(x["roh_kcal"])
    quot = {i: max(v) / min(v) for i, v in st.items() if len(v) > 1 and min(v) > 0}
    if quot:
        gut = sum(v <= FC["streuung_gut"] + 1e-9 for v in quot.values()) / len(quot)
        res["streuung"] = {"teller": len(quot), "anteil_bis_1_3": round(gut, 3),
                           "ueber_1_6": sum(v > FC["streuung_max"] + 1e-9 for v in quot.values()),
                           "groesster": round(max(quot.values()), 2), "median": round(statistics.median(quot.values()), 2)}
        res["streuung"]["bestanden"] = gut >= FC["streuung_anteil"] - 1e-9 and res["streuung"]["ueber_1_6"] == 0
    res["bestanden"] = all(t["bestanden"] for t in res["teile"].values()) and res.get("streuung", {}).get("bestanden", False)
    return res


def fassung_d_md(fd):
    def pz(v):
        return "–" if v is None else f"{v * 100:.0f} %"
    md = ["", f"## G-15 Fassung d: Circa-Zahl (gewertet: {fd['gewertet']}, {fd['wiederholungen']} Wiederholungen)", "",
          "Verglichen wird die angezeigte Zahl (Kalorien ab 300 auf 50, darunter auf 25 gerundet, Eiweiß auf 5 g) nach der Rückfrage.", "",
          "| Teil | Bereich | Schätzungen | mittl. Abweichung (≤ 25 % / Eiweiß 30 %) | ≤ ⅓ daneben (≥ 75 % / 70 %) | "
          "≤ ½ daneben (≥ 90 % / 85 %) | weit daneben (≤ 3 %) | Median Zahl/wahr (0,90–1,10) | fehlend |",
          "|---|---|---|---|---|---|---|---|---|"]
    for teil, t in fd["teile"].items():
        name = "Kalorien" if teil == "kcal" else "Eiweiß"
        for b, x in [("alle", t["gesamt"]), ("unter 300 kcal", t["klein"]), ("ab 300 kcal", t["ab_300"])] + \
                    [(f"W{w}", j) for w, j in t["je_wiederholung"].items()]:
            md.append(f"| {name} | {b} | {x['schaetzungen']} | {pz(x['abweichung'])} | {pz(x['drittel'])} | {pz(x['haelfte'])} | "
                      f"{x['weit']} ({pz(x['weit_anteil'])}){'' if teil == 'kcal' else ', nur berichtet'} | {x['median_ratio']} | {x['fehlend']} |")
    md.append("")
    k = fd["teile"]["kcal"]["gesamt"]
    md.append(f"- Rückfragen: {pz(k.get('fragen_anteil'))} der Schätzungen (≤ 40 %); kleine Portionen: Abweichung ≤ 35 %, Median ≤ 1,25")
    for teil, t in fd["teile"].items():
        md.append(f"- {'Kalorien' if teil == 'kcal' else 'Eiweiß'}: {'bestanden' if t['bestanden'] else '**nicht bestanden** (' + ', '.join(t['gruende']) + ')'}")
    s = fd.get("streuung")
    md.append(f"- Streuung: {pz(s['anteil_bis_1_3'])} der {s['teller']} Teller bis 1,3 (≥ 85 %), {s['ueber_1_6']} über 1,6, größter {s['groesster']}: "
              f"{'bestanden' if s['bestanden'] else '**nicht bestanden**'}" if s else "- Streuung: nur eine Wiederholung, nicht bewertbar")
    md += ["", f"**Gesamt nach Fassung d: {'bestanden' if fd['bestanden'] else 'nicht bestanden'}**"]
    return md


def auswerten(rows, stand, beantworten):
    """G-15 Fassung b je Teil (abstimmung/kontrolle) für einen Rechenstand und eine Antwort-Fassung."""
    teile = {}
    for name in sorted({teilname(r) for r in rows}):
        kc, ew, einzel = [], [], []
        for r in rows:
            if teilname(r) != name:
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
                ew.append(q._wert_zeile(c["eiweiss_wahr"], n["plo"], n["phi"], n["eiweiss"], n["eiweiss_stufe"], q.G15["eiweiss"]))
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
        old = {}
    rows, eur, secs = [], 0.0, []
    tok = {"eingabe": 0, "davon_zwischengespeichert": 0, "ausgabe": 0, "davon_denken": 0, "aufrufe_mit_zahlen": 0}
    wdhn = int(os.environ.get("QA_WIEDERHOLUNGEN") or 1)
    if old is not None:
        wdhn = max([r.get("wdh", 1) for r in alt["roh"]] or [1])
        old = {(r["id"], r.get("wdh", 1)): r for r in alt["roh"]}
    # Wiederholungen nacheinander über den ganzen Satz (nicht dreimal derselbe Teller hintereinander).
    # Modellvergleich (2.12.2026): nur jeder n-te Einstell-Teller (QA_TELLER_JEDER=2 → 20 von 40, alle drei Teile gemischt).
    jeder = int(os.environ.get("QA_TELLER_JEDER") or 1)
    if jeder > 1 and not nach:
        spec["faelle"] = spec["faelle"][::jeder]
    auftraege = [(w, c) for w in range(1, wdhn + 1) for c in spec["faelle"]]
    if old is not None:
        for wdh, case in auftraege:
            o = old.get((case["id"], wdh), {})
            rows.append({"id": case["id"], "satz": case.get("satz", ""), "case": case, "antwort": o.get("antwort"),
                         "fassung": o.get("fassung"), "sekunden": o.get("sekunden"), "wdh": wdh, "wdhn": wdhn})
    else:
        # Mehrere Aufrufe gleichzeitig (QA_PARALLEL, Standard 6): 120 Aufrufe in ca. 7 statt 40 Minuten; 429 wird in q.analyze mit Wartezeit wiederholt.
        # Reihenfolge der Ergebnisse bleibt wie in `auftraege`; Kosten und Token werden je Aufruf gezählt.
        from concurrent.futures import ThreadPoolExecutor
        parallel = max(1, min(int(os.environ.get("QA_PARALLEL") or 6), 8))
        for c in spec["faelle"]:
            q.jpeg_base64(c["url"])  # Fotos vorher laden (Zwischenspeicher), nicht in den Threads

        def einer(auftrag):
            wdh, case = auftrag
            started = time.time()
            reply, usage = q.analyze(recipe, q.jpeg_base64(case["url"]), {})
            return wdh, case, reply, usage, time.time() - started

        ergebnisse = []
        with ThreadPoolExecutor(max_workers=parallel) as pool:
            # Frühabbruch: Scheitern die ersten Aufrufe alle mit demselben nicht wiederholbaren Fehler (z. B. Modell
            # beim Anbieter nicht erreichbar), wird der Rest nicht mehr geschickt.
            # Kostenregel (Anforderungs-Strang 2.12. 20:18 UTC): erst EIN Aufruf, Kosten hochrechnen; über
            # QA_MAX_CENT_FOTO (Standard 1 Cent) je Foto bricht das Modell sofort ab, statt den ganzen Satz zu laufen.
            grenze = float(os.environ.get("QA_MAX_CENT_FOTO") or 1.0)
            probe = einer(auftraege[0])
            ergebnisse.append(probe)
            cent = 100 * q.cost_eur(probe[3]) if probe[3] else 0.0
            print(f"Probe-Aufruf: {cent:.2f} Cent, hochgerechnet auf {len(auftraege)} Fotos: {cent * len(auftraege) / 100:.2f} €")
            if (probe[2] or {}).get("error") and not probe[3] and '"retryable":false' in str(probe[2].get("error")):
                print(f"::error::Abbruch nach dem Probe-Aufruf: {str(probe[2].get('error'))[:120]}")
                auftraege = auftraege[:1]
            elif cent > 1.5 * grenze:  # ein einzelner Aufruf schwankt; deutlich drüber = sofort Schluss
                print(f"::error::Abbruch: {cent:.2f} Cent je Foto liegt deutlich über der Grenze von {grenze} Cent")
                auftraege = auftraege[:1]
            erste = list(pool.map(einer, auftraege[1:1 + parallel]))
            mit = [100 * q.cost_eur(u) for _, _, _, u, _ in erste if u]
            if mit and sum(mit) / len(mit) > grenze:
                print(f"::error::Abbruch: im Mittel {sum(mit) / len(mit):.2f} Cent je Foto, über {grenze} Cent")
                auftraege = auftraege[:1 + len(erste)]
            fehler = {str((r or {}).get("error"))[:120] for _, _, r, u, _ in erste if (r or {}).get("error") and not u}
            ergebnisse += erste
            if len(fehler) == 1 and all((r or {}).get("error") for _, _, r, _, _ in erste) and '"retryable":false' in next(iter(fehler)):
                print(f"::error::Abbruch nach {len(erste)} Aufrufen, alle mit Fehler: {next(iter(fehler))}")
            else:
                ergebnisse += list(pool.map(einer, auftraege[1 + parallel:]))
        for wdh, case, reply, usage, s in ergebnisse:
            fehlgeschlagen = bool((reply or {}).get("error")) and not usage
            eur += 0.0 if fehlgeschlagen else q.cost_eur(usage)  # gescheiterte Aufrufe ohne Token kosten nichts
            if usage:  # Token je Aufruf für die Kostenaufteilung (Bild/Anweisung/Antwort, Zwischenspeicher)
                tok["aufrufe_mit_zahlen"] += 1
                tok["eingabe"] += usage.get("input", 0)
                tok["davon_zwischengespeichert"] += usage.get("cached", 0)
                tok["ausgabe"] += usage.get("output", 0)
                tok["davon_denken"] += usage.get("reasoning", 0)
            secs.append(s)
            res = (reply or {}).get("result", reply) or {}
            fassung = ((reply or {}).get("meta") or {}).get("recipe") or res.get("_recipe")
            rows.append({"id": case["id"], "satz": case.get("satz", ""), "case": case, "antwort": res, "fassung": fassung,
                         "sekunden": round(s, 1), "wdh": wdh, "wdhn": wdhn})
    fassungen = sorted({r["fassung"] for r in rows if r.get("fassung")})
    fassung = fassungen[0] if len(fassungen) == 1 else ("+".join(fassungen) or "unbekannt")
    tag = re.sub(r"[^A-Za-z0-9]+", "-", fassung).strip("-")
    modell = os.environ.get("OPENAI_MODEL") or os.environ.get("QA_MODELL") or "wie wrangler.toml"
    ergebnis = {s_name: {"beantwortet": auswerten(rows, st, True), "weiss_nicht": auswerten(rows, st, False)}
                for s_name, st in STAENDE}
    summary = {"recipe": recipe, "fassung": fassung, "modell": modell, "nachgerechnet": nach,
               "stand": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"), "quelle": "Nutrition5k (CC BY 4.0)",
               "sekunden_je_foto": round(statistics.mean(secs), 1) if secs else None,
               "token_summe": tok if old is None else (alt.get("token_summe") if nach else None),
               "kosten_eur": round(eur, 4), "kosten_eur_je_1000": round(eur / len(secs) * 1000, 2) if secs else None,
               "ergebnis": ergebnis, "g15_fassung_c": {**fassung_c(rows, STAENDE[-1][1]), "verworfen": spec.get("verworfen_neu", [])},
               "g15_fassung_d": fassung_d(rows, STAENDE[-1][1], spec.get("wertung")),
               "roh": [{k: r[k] for k in ("id", "satz", "antwort", "fassung", "sekunden", "wdh")} for r in rows]}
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
        base = out / f"{recipe}{'-wertung' if spec.get('wertung') else ''}-{tag}-{mtag}-{datetime.now(timezone.utc).strftime('%Y%m%d-%H%M')}"
    base.with_suffix(".json").write_text(json.dumps(summary, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    md = [f"# {recipe}: Teller mit bekanntem Wert, Rezept {fassung}", "",
          f"Stand {summary['stand']}, Modell {modell}, Quelle Nutrition5k (nachgewogen, CC BY 4.0). Regel: G-15 Fassung c "
          "mit Rückfrage-Zusatz des Prüfers (gegenpruefung.md, 2pechx ed40db53 / cfee003d / 160ff77a).", ""]
    if nach:
        md += ["_Nachgerechnet aus den gespeicherten Antworten, ohne neuen KI-Aufruf._", ""]
    if summary["sekunden_je_foto"]:
        md += [f"{len(rows)} Fotos, {summary['sekunden_je_foto']} s je Foto, geschätzt {summary['kosten_eur']:.2f} € "
               f"({summary['kosten_eur_je_1000']:.2f} € je 1.000 Fotos{', ursprünglicher Lauf' if nach else ''}).", ""]
    md += fassung_d_md(summary["g15_fassung_d"])
    md += ["", "_Ab 2.12. gilt Fassung d (Circa-Zahl); Fassung c steht nur noch zur Einordnung darunter._"]
    md += fassung_c_md(summary["g15_fassung_c"])
    md += ["", "## Je Teil (Zählung Fassung b, nur zur Einordnung)", "", "| Rechenstand | Antworten | Teil | kcal Treffer | hoch/mittel | niedrig (im Band) | Abw. | Breite | "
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
