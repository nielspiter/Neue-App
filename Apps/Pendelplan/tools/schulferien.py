#!/usr/bin/env python3
"""Erzeugt Resources/Schulferien.json aus der Tabelle unten und prüft sie.

Quellen (abgeglichen am 24.12.2026, je Angabe mindestens zwei übereinstimmende):
  2027:       schulferien-uebersicht.de/2027, kalenderklick.com/schulferien/2027, deutschland-rechner.de/schulferien-2027,
              terminkalender.net/schulferien
  Jan–Sep 2028: schulferien-uebersicht.de/2027-28, terminkalender.net/schulferien, smart-rechner.de (Schulferien 2027/2028)
  Winter 2026/27: schulferien-uebersicht.de/weihnachtsferien/2026, schulferienplaner.de/ferien/weihnachtsferien-2026
Alle berufen sich auf den Ferienkalender der Kultusministerkonferenz.
Zweiter Abgleich am 28.12.2026, alle 16 Länder: Suchauszüge der KMK-Tabellen FER2026_27.pdf und FER2027_28.pdf (kmk.org selbst war
von hier gesperrt), Bremen dazu mit der Ferienverordnung vom 1.11.2022, Hamburg mit hamburg.de, und Zeile für Zeile
github.com/openpotato/openholidaysapi.data. Ergänzt wurden nur einzelne Tage (BW, BE, MV, SN); alle Ferienzeiten stimmten.
Weggelassen: bewegliche und variable Ferientage, die je Schule anders liegen oder in den Quellen abweichen.

Aufruf: python3 tools/schulferien.py          schreibt die Datei
        python3 tools/schulferien.py --check  prüft nur
Jedes Jahr im Herbst um das nächste Jahr ergänzen.
"""
import datetime as dt, json, pathlib, sys

OUT = pathlib.Path(__file__).resolve().parent.parent / "Resources/Schulferien.json"
W, F, E, P, S, H, X, O = "winter", "spring", "easter", "whitsun", "summer", "autumn", "christmas", "other"

# Jahr der Spalte: Beginn der Ferien. Weihnachten endet im Folgejahr, wenn das Ende im Januar liegt.
Y26 = {"BW": "23.12-09.01", "BY": "24.12-08.01", "BE": "23.12-02.01", "BB": "23.12-02.01", "HB": "23.12-09.01", "HH": "21.12-01.01",
       "HE": "23.12-12.01", "MV": "21.12-02.01", "NI": "23.12-09.01", "NW": "23.12-06.01", "RP": "23.12-08.01", "SL": "21.12-31.12",
       "SN": "23.12-02.01", "ST": "21.12-02.01", "SH": "21.12-06.01", "TH": "23.12-02.01"}
Y27 = {
 "BW": [(O, "25.03-25.03"), (E, "30.03-03.04"), (P, "18.05-29.05"), (S, "29.07-11.09"), (H, "02.11-06.11"), (X, "23.12-08.01")],
 "BY": [(F, "08.02-12.02"), (E, "22.03-02.04"), (P, "18.05-28.05"), (S, "02.08-13.09"), (H, "02.11-05.11"), (X, "24.12-07.01")],
 "BE": [(W, "01.02-06.02"), (E, "22.03-02.04"), (O, "07.05-07.05"), (P, "18.05-19.05"), (S, "01.07-14.08"), (H, "11.10-23.10"), (X, "22.12-31.12")],
 "BB": [(W, "01.02-06.02"), (E, "22.03-03.04"), (P, "18.05-18.05"), (S, "01.07-14.08"), (H, "11.10-23.10"), (X, "23.12-31.12")],
 "HB": [(W, "01.02-02.02"), (E, "22.03-03.04"), (O, "07.05-07.05"), (P, "18.05-18.05"), (S, "08.07-18.08"), (H, "18.10-30.10"), (X, "23.12-08.01")],
 "HH": [(W, "29.01-29.01"), (F, "01.03-12.03"), (O, "07.05-14.05"), (S, "01.07-11.08"), (H, "11.10-22.10"), (X, "20.12-31.12")],
 "HE": [(E, "22.03-02.04"), (S, "28.06-06.08"), (H, "04.10-16.10"), (X, "23.12-11.01")],
 "MV": [(W, "08.02-19.02"), (E, "24.03-02.04"), (O, "07.05-07.05"), (P, "14.05-18.05"), (S, "05.07-14.08"), (H, "14.10-23.10"), (X, "22.12-04.01")],
 "NI": [(W, "01.02-02.02"), (E, "22.03-03.04"), (O, "07.05-07.05"), (P, "18.05-18.05"), (S, "08.07-18.08"), (H, "16.10-30.10"), (X, "23.12-08.01")],
 "NW": [(E, "22.03-03.04"), (P, "18.05-18.05"), (S, "19.07-31.08"), (H, "23.10-06.11"), (X, "24.12-08.01")],
 "RP": [(E, "22.03-02.04"), (S, "28.06-06.08"), (H, "04.10-15.10"), (X, "23.12-07.01")],
 "SL": [(W, "08.02-12.02"), (E, "30.03-09.04"), (S, "28.06-06.08"), (H, "04.10-15.10"), (X, "20.12-31.12")],
 "SN": [(W, "08.02-19.02"), (E, "26.03-02.04"), (O, "07.05-07.05"), (P, "15.05-18.05"), (S, "10.07-20.08"), (H, "11.10-23.10"), (X, "23.12-01.01")],
 "ST": [(W, "01.02-06.02"), (E, "22.03-27.03"), (P, "15.05-22.05"), (S, "10.07-20.08"), (H, "18.10-23.10"), (X, "20.12-31.12")],
 "SH": [(E, "30.03-10.04"), (O, "07.05-07.05"), (S, "03.07-14.08"), (H, "11.10-23.10"), (X, "23.12-08.01")],
 "TH": [(W, "01.02-06.02"), (E, "22.03-03.04"), (O, "07.05-07.05"), (S, "10.07-20.08"), (H, "09.10-23.10"), (X, "23.12-31.12")],
}
Y28 = {
 "BW": [(O, "13.04-13.04"), (E, "18.04-22.04"), (P, "06.06-17.06"), (S, "27.07-09.09")],
 "BY": [(F, "28.02-03.03"), (E, "10.04-21.04"), (P, "06.06-16.06"), (S, "31.07-11.09")],
 "BE": [(W, "31.01-05.02"), (E, "10.04-22.04"), (O, "26.05-26.05"), (P, "01.06-02.06"), (S, "01.07-12.08")],
 "BB": [(W, "31.01-05.02"), (E, "10.04-22.04"), (S, "29.06-12.08")],
 "HB": [(W, "31.01-01.02"), (E, "10.04-22.04"), (O, "26.05-26.05"), (P, "06.06-06.06"), (S, "20.07-30.08")],
 "HH": [(W, "28.01-28.01"), (F, "06.03-17.03"), (O, "22.05-26.05"), (S, "03.07-11.08")],
 "HE": [(E, "03.04-14.04"), (S, "03.07-11.08")],
 "MV": [(W, "05.02-17.02"), (O, "18.02-18.02"), (E, "12.04-21.04"), (O, "26.05-26.05"), (P, "02.06-06.06"), (S, "26.06-05.08")],
 "NI": [(W, "31.01-01.02"), (E, "10.04-22.04"), (O, "26.05-26.05"), (P, "06.06-06.06"), (S, "20.07-30.08")],
 "NW": [(E, "10.04-22.04"), (S, "10.07-22.08")],
 "RP": [(E, "10.04-21.04"), (S, "03.07-11.08")],
 "SL": [(W, "21.02-29.02"), (E, "12.04-21.04"), (S, "03.07-11.08")],
 "SN": [(W, "14.02-26.02"), (E, "14.04-22.04"), (O, "26.05-26.05"), (S, "22.07-01.09")],
 "ST": [(W, "07.02-12.02"), (E, "10.04-22.04"), (P, "03.06-10.06"), (S, "22.07-01.09")],
 "SH": [(E, "03.04-15.04"), (O, "26.05-26.05"), (S, "24.06-04.08")],
 "TH": [(W, "07.02-12.02"), (E, "03.04-15.04"), (O, "26.05-26.05"), (S, "22.07-01.09")],
}


def span(year, text):
    (d1, m1), (d2, m2) = [map(int, part.split(".")) for part in text.split("-")]
    return dt.date(year, m1, d1), dt.date(year + (1 if m2 < m1 else 0), m2, d2)


def build():
    states = {}
    for state in sorted(Y27):
        rows = [(X, *span(2026, Y26[state]))]
        rows += [(kind, *span(2027, text)) for kind, text in Y27[state]]
        rows += [(kind, *span(2028, text)) for kind, text in Y28[state]]
        for (_, a1, a2), (_, b1, _) in zip(rows, rows[1:]):
            assert a1 <= a2 < b1, (state, a1, a2, b1)
        for kind, a, b in rows:
            limits = {S: (38, 48), X: (9, 22)}.get(kind, (1, 21))
            assert limits[0] <= (b - a).days + 1 <= limits[1], (state, kind, a, b)
            assert a.weekday() != 6 and (b.weekday() != 6), (state, kind, a, b)
        states[state] = [{"kind": k, "from": a.isoformat(), "to": b.isoformat()} for k, a, b in rows]
    assert len(states) == 16
    return {"source": "Ferienkalender der Länder (KMK), abgeglichen an Auszügen der KMK-Tabellen", "as_of": "2026-12-28",
            "covers_until": "2028-09-11",
            "note": "Erzeugt mit tools/schulferien.py; Quellen und Auslassungen stehen dort. Jedes Jahr im Herbst ergänzen.",
            "year": 2027, "states": states}


text = json.dumps(build(), ensure_ascii=False, indent=1) + "\n"
if "--check" in sys.argv:
    sys.exit(0 if OUT.read_text(encoding="utf-8") == text else "Schulferien.json weicht von der Tabelle ab")
OUT.write_text(text, encoding="utf-8")
print("geschrieben:", OUT)
