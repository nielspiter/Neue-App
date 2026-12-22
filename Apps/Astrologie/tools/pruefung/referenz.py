#!/usr/bin/env python3
"""Unabhängige Referenzwerte für Tests/ReferenzTests.swift, gerechnet mit Swiss Ephemeris (nur Prüfwerkzeug, nicht in der App).
Aufruf: pip install pyswisseph && python3 tools/pruefung/referenz.py > Tests/ReferenzWerte.swift"""
import datetime as dt
from zoneinfo import ZoneInfo
import swisseph as swe

F = swe.FLG_MOSEPH
CASES = [  # Name, Ortszeit, Zone, Breite, Länge
    ("Wien, Sommerzeit", "1992-09-20 16:40", "Europe/Vienna", 48.2082, 16.3738),
    ("Wien, Winterzeit", "1995-01-15 03:20", "Europe/Vienna", 48.2082, 16.3738),
    ("Berlin 1945, Doppelsommerzeit", "1945-06-10 08:00", "Europe/Berlin", 52.52, 13.405),
    ("New York", "1988-07-04 21:15", "America/New_York", 40.7128, -74.006),
    ("Neu-Delhi, halbe Stunde", "2001-11-30 05:45", "Asia/Kolkata", 28.6139, 77.209),
    ("Kathmandu, Viertelstunde", "1990-03-08 23:10", "Asia/Kathmandu", 27.7172, 85.324),
    ("Sydney, Sommerzeit im Januar", "1999-01-20 12:00", "Australia/Sydney", -33.8688, 151.2093),
    ("Buenos Aires", "1975-05-01 00:30", "America/Argentina/Buenos_Aires", -34.6037, -58.3816),
    ("Reykjavík", "1983-12-24 18:00", "Atlantic/Reykjavik", 64.1466, -21.9426),
    ("Tromsø, Polarkreis", "2004-06-21 02:00", "Europe/Oslo", 69.6492, 18.9553),
    ("Lissabon 1920", "1920-10-05 14:00", "Europe/Lisbon", 38.7223, -9.1393),
    ("Quito, Äquator", "2010-02-14 09:09", "America/Guayaquil", -0.1807, -78.4678),
]
DAYS = [  # Name, Beginn (Ortszeit 0 Uhr), Zone, Breite, Länge
    ("Wien 18.12.2026", "2026-12-18", "Europe/Vienna", 48.2082, 16.3738),
    ("Wien, Beginn der Sommerzeit", "2027-03-28", "Europe/Vienna", 48.2082, 16.3738),
    ("Wien, Ende der Sommerzeit", "2026-10-25", "Europe/Vienna", 48.2082, 16.3738),
    ("New York", "2026-07-04", "America/New_York", 40.7128, -74.006),
    ("Sydney", "2026-12-24", "Australia/Sydney", -33.8688, 151.2093),
    ("Tromsø, Polarnacht", "2026-12-21", "Europe/Oslo", 69.6492, 18.9553),
    ("Tromsø, Mitternachtssonne", "2026-06-21", "Europe/Oslo", 69.6492, 18.9553),
    ("Reykjavík", "2026-06-21", "Atlantic/Reykjavik", 64.1466, -21.9426),
]


def ts(text, zone):
    d = dt.datetime.fromisoformat(text).replace(tzinfo=ZoneInfo(zone))
    return int(d.timestamp())


jd = lambda t: t / 86400 + 2440587.5
print("// Automatisch erzeugt von tools/pruefung/referenz.py mit Swiss Ephemeris – nicht von Hand ändern.\n")
print("struct ReferenzHoroskop {\n    let name: String, ortszeit: String, zone: String\n    let breite: Double, laenge: Double, utc: Double")
print("    /// Sonne, Mond, Merkur, Venus, Mars, Jupiter, Saturn, Uranus, Neptun, Pluto, Mondknoten")
print("    let koerper: [Double]\n    let aszendent: Double, mc: Double\n    let haeuser: [Double]\n}\n")
print("struct ReferenzTag {\n    let name: String, zone: String\n    let breite: Double, laenge: Double, beginn: Double, ende: Double")
print("    let sonneAuf: [Double], sonneUnter: [Double], mondAuf: [Double], mondUnter: [Double]\n    let phase: Double, beleuchtet: Double\n}\n")
print("enum Referenz {\n    static let horoskope: [ReferenzHoroskop] = [")
for name, local, zone, la, lo in CASES:
    t = ts(local, zone)
    pos = [swe.calc_ut(jd(t), b, F)[0][0] for b in range(11)]
    polar = abs(la) >= 66
    cusps, am = swe.houses(jd(t), la, lo, b"W" if polar else b"P")
    f = lambda xs: "[" + ", ".join(f"{x:.4f}" for x in xs) + "]"
    print(f'        ReferenzHoroskop(name: "{name}", ortszeit: "{local}", zone: "{zone}", breite: {la}, laenge: {lo}, utc: {t},\n'
          f"                         koerper: {f(pos)},\n                         aszendent: {am[0]:.4f}, mc: {am[1]:.4f}, haeuser: {f(cusps)}),")
print("    ]\n\n    static let tage: [ReferenzTag] = [")
for name, day, zone, la, lo in DAYS:
    a = ts(day + " 00:00", zone)
    nxt = (dt.date.fromisoformat(day) + dt.timedelta(days=1)).isoformat()
    e = ts(nxt + " 00:00", zone)
    out = []
    for b in (0, 1):
        for flag in (swe.CALC_RISE, swe.CALC_SET):
            found, q = [], jd(a - 7200)  # Vorlauf: Ereignisse kurz nach dem Start nicht verpassen
            while True:
                res, tt = swe.rise_trans(q, b, flag, (lo, la, 0), 1013.25, 10, F)
                if res != 0 or tt[0] >= jd(e):
                    break
                if tt[0] >= jd(a):
                    found.append(round((tt[0] - 2440587.5) * 86400))
                q = tt[0] + 0.01
            out.append(found)
    m, s = swe.calc_ut(jd(a), 1, F)[0][0], swe.calc_ut(jd(a), 0, F)[0][0]
    ill = swe.pheno_ut(jd(a), 1, F)[1]
    print(f'        ReferenzTag(name: "{name}", zone: "{zone}", breite: {la}, laenge: {lo}, beginn: {a}, ende: {e},\n'
          f"                    sonneAuf: {out[0]}, sonneUnter: {out[1]}, mondAuf: {out[2]}, mondUnter: {out[3]}, phase: {(m - s) % 360:.4f}, beleuchtet: {ill:.4f}),")
print("    ]\n}")
