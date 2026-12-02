"""Tiefensensor-Test GainPlate (Niels 2.12.2026): wertet das Testprotokoll-CSV der App aus (keine KI-Aufrufe).
CSV (Semikolon, Punkt als Dezimalzeichen), eine Zeile je Schätzung:
motiv;variante;wiederholung;gezeigt;tiefen_text;modell_rezept;gramm_geschaetzt;kcal_roh;kcal_angezeigt;rueckfrage;
antwort;gewogen_g;bestandteile_gewogen;teller_cm;iphone;datum
Urteil „Tiefe hilft“: mittlere Abweichung der Gramm mit Tiefe mindestens 5 Prozentpunkte kleiner als ohne, und bei
höchstens 30 % der Motive schlechter. Aufruf: python3 scripts/qa_tiefe_auswertung.py <protokoll.csv>"""
import csv
import statistics
import sys
from collections import defaultdict


def zahl(t):
    try:
        return float(str(t).replace(",", "."))
    except (TypeError, ValueError):
        return None


def main(pfad):
    zeilen = list(csv.DictReader(open(pfad, encoding="utf-8"), delimiter=";"))
    je = defaultdict(lambda: {"mit": [], "ohne": [], "gewogen": None})
    for z in zeilen:
        m, v, g, w = z["motiv"], z["variante"].strip(), zahl(z["gramm_geschaetzt"]), zahl(z["gewogen_g"])
        if w:
            je[m]["gewogen"] = w
        if v in ("mit", "ohne") and g:
            je[m][v].append(g)
    paare, nur_ohne = [], 0
    for m, d in sorted(je.items()):
        w = d["gewogen"]
        if not w:
            print(f"Motiv {m}: keine gewogenen Gramm, übersprungen")
            continue
        if not d["mit"]:
            nur_ohne += 1
            continue
        a_mit = statistics.mean(abs(g - w) / w for g in d["mit"])
        a_ohne = statistics.mean(abs(g - w) / w for g in d["ohne"]) if d["ohne"] else None
        s = lambda xs: round(max(xs) / min(xs), 2) if len(xs) > 1 and min(xs) > 0 else None  # noqa: E731
        paare.append((m, w, a_mit, a_ohne, s(d["mit"]), s(d["ohne"])))
    print("| Motiv | gewogen g | Abweichung mit Tiefe | ohne Tiefe | Streuung mit | ohne |")
    print("| --- | --- | --- | --- | --- | --- |")
    for m, w, am, ao, sm, so in paare:
        print(f"| {m} | {w:.0f} | {am * 100:.0f} % | {'–' if ao is None else f'{ao * 100:.0f} %'} | {sm} | {so} |")
    voll = [p for p in paare if p[3] is not None]
    if not voll:
        print("Keine Motive mit beiden Varianten.")
        return
    mit, ohne = statistics.mean(p[2] for p in voll), statistics.mean(p[3] for p in voll)
    schlechter = sum(p[2] > p[3] + 1e-9 for p in voll) / len(voll)
    hilft = (ohne - mit) >= 0.05 and schlechter <= 0.30
    print(f"\n{len(voll)} Motive mit beiden Varianten ({nur_ohne} nur ohne Tiefe). Mittlere Abweichung der Gramm: "
          f"mit Tiefe {mit * 100:.0f} %, ohne {ohne * 100:.0f} %; mit Tiefe schlechter bei {schlechter * 100:.0f} % der Motive.")
    print("Urteil: Tiefe hilft" if hilft else "Urteil: Tiefe hilft nicht genug (Regel: mindestens 5 Punkte besser, höchstens 30 % schlechter)")


if __name__ == "__main__":
    main(sys.argv[1])
