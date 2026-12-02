"""Modellvergleich GainPlate (Niels 2.12.2026): je Modell auf denselben 20 Einstell-Tellern (jeder 2.) Genauigkeit nach
G-15 Fassung d, kleine Teller einzeln (Rohzahl gegen wahr), Kosten je Foto, je Test-Nutzer und je Abonnent.
Rechnet nur gespeicherte Antworten nach, ruft keine KI auf. Aufruf: python3 scripts/qa_modell_tabelle.py <bericht.json> ..."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import qa_bekannte_teller as b  # noqa: E402

TEST_FOTOS = 42  # 14 Tage Probezeit, angenommen 3 Fotos am Tag
ABO_FOTOS = 90   # Abonnent, angenommen 3 Fotos am Tag im Monat


def zeile(pfad):
    d = json.loads(Path(pfad).read_text(encoding="utf-8"))
    spec = json.loads(Path("qa/testfotos/bekannte_teller_gainplate.json").read_text(encoding="utf-8"))
    vergleich = {c["id"] for c in spec["faelle"][::2]}
    cases = {c["id"]: c for c in spec["faelle"]}
    roh = [r for r in d["roh"] if r["id"] in vergleich and r.get("wdh", 1) == 1]
    rows = [{**r, "case": cases[r["id"]], "wdhn": 1} for r in roh]
    fd = b.fassung_d(rows, b.STAENDE[-1][1])
    k, e = fd["teile"]["kcal"], fd["teile"]["eiweiss"]
    sch = b.schaetzungen(rows, b.STAENDE[-1][1], True)
    klein = sorted(((x["kcal"]["wahr"], round(x["roh_kcal"] or 0), b.q.circa(x["kcal"]["geschaetzt"], "kcal"))
                    for x in sch if not x.get("fehlt") and x["kcal"]["wahr"] < 300))
    n_alle = len(d["roh"]) or 1
    cent = d["kosten_eur"] / n_alle * 100 if d.get("kosten_eur") is not None else None
    return {"modell": d.get("modell"), "fassung": d.get("fassung"), "teller": len(rows), "fehlend": k["gesamt"]["fehlend"],
            "kcal_abw": k["gesamt"]["abweichung"], "kcal_drittel": k["gesamt"]["drittel"], "kcal_weit": k["gesamt"]["weit"],
            "kcal_median": k["gesamt"]["median_ratio"], "klein_abw": k["klein"]["abweichung"], "klein_median": k["klein"]["median_ratio"],
            "klein_einzeln": klein, "eiweiss_abw": e["gesamt"]["abweichung"], "fragen": k["gesamt"].get("fragen_anteil"),
            "sekunden": d.get("sekunden_je_foto"), "cent_je_foto": round(cent, 3) if cent is not None else None,
            "eur_test_nutzer": round(cent * TEST_FOTOS / 100, 3) if cent is not None else None,
            "eur_abonnent_monat": round(cent * ABO_FOTOS / 100, 3) if cent is not None else None,
            "token": d.get("token_summe")}


if __name__ == "__main__":
    out = [zeile(p) for p in sys.argv[1:]]
    pz = lambda v: "–" if v is None else f"{v * 100:.0f} %"  # noqa: E731
    print("| Modell | Teller | fehlt | kcal Abw. | ≤⅓ | weit | Median | klein Abw. / Median | kleine Teller (wahr → roh) | Eiweiß Abw. | Fragen | s/Foto | Cent/Foto | Test-Nutzer (42) | Abonnent (90/Monat) |")
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for z in out:
        kl = ", ".join(f"{w}→{r}" for w, r, _ in z["klein_einzeln"])
        print(f"| {z['modell']} ({z['fassung']}) | {z['teller']} | {z['fehlend']} | {pz(z['kcal_abw'])} | {pz(z['kcal_drittel'])} | {z['kcal_weit']} | "
              f"{z['kcal_median']} | {pz(z['klein_abw'])} / {z['klein_median']} | {kl} | {pz(z['eiweiss_abw'])} | {pz(z['fragen'])} | "
              f"{z['sekunden']} | {z['cent_je_foto']} | {z['eur_test_nutzer']} € | {z['eur_abonnent_monat']} € |")
