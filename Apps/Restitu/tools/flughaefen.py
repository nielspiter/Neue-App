#!/usr/bin/env python3
"""Erzeugt Resources/flughaefen.csv aus der gemeinfreien Liste von OurAirports.

Quelle: https://raw.githubusercontent.com/davidmegginson/ourairports-data/main/airports.csv (Public Domain), Stand 24.12.2026.
Aufruf: python3 -I tools/flughaefen.py <airports.csv>
Nur Flughäfen mit Linienverkehr und IATA-Code. Zeile: Code;Ort;Breite;Länge;Land;Suchwörter.
Ausgelassen, weil die Zuordnung zum EU-Recht nicht einfach „ja“ oder „nein“ ist (die App fragt dann nach):
ECN (Nordzypern) und LYR (Spitzbergen).
"""
import csv, pathlib, re, sys

SKIP = {"ECN", "LYR"}
# Bisherige Ortsnamen der App (Landessprache) und gebräuchliche andere Namen als Suchwort.
CITY = {"MUC": "München", "CGN": "Köln/Bonn", "NUE": "Nürnberg", "LEJ": "Leipzig/Halle", "VIE": "Wien", "ZRH": "Zürich", "GVA": "Genève",
        "BRU": "Bruxelles", "CDG": "Paris", "ORY": "Paris-Orly", "BVA": "Paris-Beauvais", "LIS": "Lisboa", "FCO": "Roma", "CIA": "Roma-Ciampino",
        "MXP": "Milano", "LIN": "Milano-Linate", "BGY": "Milano-Bergamo", "VCE": "Venezia", "NAP": "Napoli", "TRN": "Torino", "FLR": "Firenze",
        "ATH": "Athína", "WAW": "Warszawa", "KRK": "Kraków", "PRG": "Praha", "CPH": "København", "ARN": "Stockholm", "LHR": "London",
        "LGW": "London-Gatwick", "STN": "London-Stansted", "LTN": "London-Luton", "LCY": "London-City", "IST": "İstanbul", "SAW": "İstanbul-Sabiha",
        "FMM": "Memmingen", "HHN": "Frankfurt-Hahn", "NRN": "Weeze", "GWT": "Sylt", "PMI": "Palma", "LPA": "Gran Canaria", "TFS": "Tenerife Sur",
        "TFN": "Tenerife Norte", "ACE": "Lanzarote", "FUE": "Fuerteventura", "SPC": "La Palma", "IBZ": "Ibiza", "MAH": "Menorca", "AGP": "Málaga",
        "SVQ": "Sevilla", "HER": "Heraklion", "CHQ": "Chania", "RHO": "Rhodos", "KGS": "Kos", "CFU": "Korfu", "JTR": "Santorini", "JMK": "Mykonos",
        "ZTH": "Zakynthos", "OTP": "București", "NCE": "Nice", "LYS": "Lyon", "BSL": "Basel/Mulhouse", "JFK": "New York", "EWR": "New York-Newark",
        "LGA": "New York-LaGuardia", "SIN": "Singapore", "DPS": "Bali-Denpasar", "HRG": "Hurghada", "SSH": "Sharm el-Sheikh", "RMF": "Marsa Alam",
        "TLV": "Tel Aviv", "PUJ": "Punta Cana", "CUN": "Cancún", "MLE": "Malé", "ZNZ": "Zanzibar", "JNB": "Johannesburg", "CPT": "Cape Town"}
ALIAS = {"MUC": "Munich Monaco di Baviera", "CGN": "Cologne Colonia", "VIE": "Vienna Vienne Viena", "GVA": "Genf Geneva Ginevra", "ZRH": "Zurich Zurigo",
         "BRU": "Brüssel Brussels", "LIS": "Lissabon Lisbon", "FCO": "Rom Rome Fiumicino", "CIA": "Rom Rome", "MXP": "Mailand Milan Malpensa",
         "LIN": "Mailand Milan", "BGY": "Mailand Milan", "VCE": "Venedig Venice", "NAP": "Neapel Naples", "TRN": "Turin", "FLR": "Florenz Florence",
         "ATH": "Athen Athens", "WAW": "Warschau Warsaw", "KRK": "Krakau Krakow", "PRG": "Prag Prague", "CPH": "Kopenhagen Copenhagen", "NCE": "Nizza",
         "IST": "Istanbul", "SAW": "Istanbul", "PMI": "Mallorca", "TFS": "Teneriffa", "TFN": "Teneriffa", "HER": "Kreta Crete", "CHQ": "Kreta Crete",
         "CFU": "Corfu Kerkyra", "RHO": "Rhodes", "OTP": "Bukarest Bucharest", "BUD": "Budapest", "SVQ": "Seville", "AGP": "Malaga", "SIN": "Singapur",
         "CPT": "Kapstadt", "CUN": "Cancun", "GOT": "Göteborg", "BSL": "Basel Mulhouse", "MLH": "Basel Mulhouse", "HKG": "Hongkong", "PEK": "Peking Beijing",
         "PKX": "Peking", "HAV": "Havanna", "MLA": "Malta", "KEF": "Island Iceland", "NUE": "Nuremberg", "DUS": "Duesseldorf", "ZNZ": "Sansibar", "TLL": "Tallinn Reval"}

def clean(t):
    return re.sub(r"\s+", " ", t.replace(";", ",").replace("\n", " ")).strip()

rows = []
for x in csv.DictReader(open(sys.argv[1], encoding="utf-8")):
    code = x["iata_code"]
    if x["scheduled_service"] != "yes" or not re.fullmatch(r"[A-Z]{3}", code) or "airport" not in x["type"] or code in SKIP:
        continue
    town = clean(re.sub(r"\(.*?\)", "", x["municipality"])) or clean(x["name"])
    city = CITY.get(code, town)
    name = clean(re.sub(r"\b(International|Airport|Regional)\b", "", x["name"]))
    words = " ".join(w for w in [town if town != city else "", name, ALIAS.get(code, "")] if w)
    rows.append(";".join([code, city, f'{float(x["latitude_deg"]):.4f}', f'{float(x["longitude_deg"]):.4f}', x["iso_country"], words]))
rows.sort()
out = pathlib.Path(__file__).resolve().parent.parent / "Resources" / "flughaefen.csv"
out.write_text("\n".join(rows) + "\n", encoding="utf-8")
print(len(rows), "Flughäfen,", out.stat().st_size // 1024, "KB")
