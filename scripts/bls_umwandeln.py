#!/usr/bin/env python3
"""Wandelt den Bundeslebensmittelschlüssel (BLS 4.0, Excel) in die kompakte JSON-Liste der App um.

Aufruf:
    python3 scripts/bls_umwandeln.py BLS_4_0_Daten_2025_DE.xlsx ausgabe.json [--basis-liste codes.txt]
    python3 scripts/bls_umwandeln.py --selftest

Die BLS-Daten liegen NICHT im Repo (Weitergabe noch nicht geklärt, siehe bls-pruefung.md).
Format der Ausgabe: siehe Kommentar oben in Apps/GainPlate/Sources/GermanFoodSearch.swift.
Fehlende Werte werden zu null (unbekannt), nie zu 0.
Braucht nur Python 3 und, für Excel, openpyxl (pip install openpyxl). Beim Importieren läuft nichts.
"""
import argparse
import json
import sys

# ---------------------------------------------------------------------------
# Spaltennamen offen, aus MRI-Doku prüfen.
# Die genauen Kopfzeilen der Excel-Datei sind hier NICHT geprüft. Vor dem ersten echten Lauf
# die Dokumentation (PDF) des MRI lesen und diese Konstanten anpassen. Verglichen wird ohne
# Groß/Klein und ohne Leerzeichen am Rand; pro Feld sind mehrere mögliche Namen erlaubt.
# ---------------------------------------------------------------------------
HEADER_ZEILE = 1  # Zeile mit den Spaltennamen (1 = erste Zeile). Offen, prüfen.
SPALTE_CODE = ["SBLS", "Code", "BLS Code"]                  # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_NAME_DE = ["Name", "Lebensmittelbezeichnung", "Bezeichnung"]  # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_NAME_EN = ["Name_EN", "Name (EN)", "Food name"]      # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_KCAL = ["ENERCC", "Energie (kcal)", "GCAL"]          # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_PROTEIN = ["PROT625", "Protein", "ZE"]               # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_FETT = ["FAT", "Fett", "ZF"]                         # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_KOHLENHYDRATE = ["CHO", "Kohlenhydrate", "ZK"]       # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_BALLASTSTOFFE = ["FIBT", "Ballaststoffe", "ZB"]      # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_ZUCKER = ["SUGAR", "Zucker", "ZS"]                   # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_SALZ = ["NACL", "Salz"]                              # Spaltennamen offen, aus MRI-Doku prüfen
SPALTE_NATRIUM = ["NA", "Natrium"]                          # Spaltennamen offen, aus MRI-Doku prüfen
NATRIUM_EINHEIT_MG = True  # Natrium in mg je 100 g? Offen, prüfen. Salz (g) = Natrium (mg) * 2,5 / 1000.

# Feldname im JSON -> Liste möglicher Spaltennamen
WERT_SPALTEN = {
    "kcal": SPALTE_KCAL,
    "protein": SPALTE_PROTEIN,
    "fat": SPALTE_FETT,
    "carbs": SPALTE_KOHLENHYDRATE,
    "fibre": SPALTE_BALLASTSTOFFE,
    "sugar": SPALTE_ZUCKER,
}


def _norm(text):
    return str(text).strip().lower() if text is not None else ""


def zahl(wert):
    """Zahl oder None. Leer, '-', 'n.b.' und Text sind unbekannt (None), echte 0 bleibt 0."""
    if wert is None:
        return None
    if isinstance(wert, bool):
        return None
    if isinstance(wert, (int, float)):
        return float(wert)
    text = str(wert).strip().replace(",", ".")
    if text == "" or text.lower() in ("-", "n.b.", "nb", "n/a", "na", "null", "none"):
        return None
    try:
        return float(text)
    except ValueError:
        return None


def runden(wert):
    if wert is None:
        return None
    r = round(wert, 2)
    return int(r) if r == int(r) else r


def finde_spalte(kopf, moegliche):
    """Index der ersten passenden Spalte oder None."""
    index = {}
    for i, name in enumerate(kopf):
        index.setdefault(_norm(name), i)
    for name in moegliche:
        if _norm(name) in index:
            return index[_norm(name)]
    return None


def umwandeln(zeilen, basis_codes=None):
    """zeilen: Liste von Listen (erste = Kopfzeile). Ergebnis: Liste von Dicts im App-Format."""
    if not zeilen:
        raise ValueError("Keine Zeilen")
    kopf = list(zeilen[0])
    c_code = finde_spalte(kopf, SPALTE_CODE)
    c_name = finde_spalte(kopf, SPALTE_NAME_DE)
    c_en = finde_spalte(kopf, SPALTE_NAME_EN)
    if c_code is None or c_name is None:
        raise ValueError("Spalte für Code oder Name nicht gefunden. Spaltennamen offen, aus MRI-Doku prüfen "
                         "(Konstanten oben im Skript). Gefundene Kopfzeile: %r" % (kopf,))
    spalten = {feld: finde_spalte(kopf, namen) for feld, namen in WERT_SPALTEN.items()}
    c_salz = finde_spalte(kopf, SPALTE_SALZ)
    c_na = finde_spalte(kopf, SPALTE_NATRIUM)
    basis_codes = basis_codes or set()

    def zelle(zeile, i):
        return zeile[i] if i is not None and i < len(zeile) else None

    ausgabe = []
    for zeile in zeilen[1:]:
        code = zelle(zeile, c_code)
        name = zelle(zeile, c_name)
        if code is None or name is None or str(name).strip() == "":
            continue
        code = str(code).strip()
        werte = {feld: runden(zahl(zelle(zeile, i))) for feld, i in spalten.items()}
        salz = zahl(zelle(zeile, c_salz))
        if salz is None:
            natrium = zahl(zelle(zeile, c_na))
            if natrium is not None:
                salz = natrium * 2.5 / 1000.0 if NATRIUM_EINHEIT_MG else natrium * 2.5
        werte["salt"] = runden(salz)
        eintrag = {"id": code, "name": str(name).strip(), "lang": "de"}
        en = zelle(zeile, c_en)
        if en is not None and str(en).strip() != "":
            eintrag["en"] = str(en).strip()
        if code in basis_codes:
            eintrag["basic"] = True
        eintrag["n"] = werte
        ausgabe.append(eintrag)
    return ausgabe


def excel_zeilen(pfad):
    try:
        import openpyxl
    except ImportError:
        sys.exit("Fehler: openpyxl fehlt. Installieren mit: pip install openpyxl")
    mappe = openpyxl.load_workbook(pfad, read_only=True, data_only=True)
    blatt = mappe.worksheets[0]
    zeilen = [list(z) for z in blatt.iter_rows(values_only=True)]
    mappe.close()
    return zeilen[HEADER_ZEILE - 1:]


def schreiben(daten, pfad):
    with open(pfad, "w", encoding="utf-8") as f:
        json.dump(daten, f, ensure_ascii=False, separators=(",", ":"))
        f.write("\n")


def selftest():
    probe = [
        ["SBLS", "Name", "Name_EN", "ENERCC", "PROT625", "FAT", "CHO", "FIBT", "SUGAR", "NA"],
        ["B100000", "Gouda", "Gouda cheese", 356, "25,0", 27.5, 0, None, "", 800],
        ["B200000", "Wasser", None, 0, 0, 0, 0, 0, 0, "-"],
        [None, "ohne Code", None, 1, 1, 1, 1, 1, 1, 1],
        ["B300000", "Kartoffel, roh", "Potato, raw", 70, 2, 0.1, 15, 2.1, 0.8, 3],
    ]
    daten = umwandeln(probe, basis_codes={"B300000"})
    fehler = []

    def pruefe(bedingung, text):
        if not bedingung:
            fehler.append(text)

    pruefe(len(daten) == 3, "Anzahl 3, war %d" % len(daten))
    gouda = daten[0]
    pruefe(gouda["id"] == "B100000" and gouda["name"] == "Gouda", "Gouda Kopf")
    pruefe(gouda["n"]["kcal"] == 356, "kcal")
    pruefe(gouda["n"]["protein"] == 25, "protein aus '25,0'")
    pruefe(gouda["n"]["carbs"] == 0 and gouda["n"]["carbs"] is not None, "0 bleibt 0")
    pruefe(gouda["n"]["fibre"] is None, "None bleibt unbekannt")
    pruefe(gouda["n"]["sugar"] is None, "leer ist unbekannt")
    pruefe(gouda["n"]["salt"] == 2, "Salz aus Natrium 800 mg = 2 g")
    pruefe("basic" not in gouda, "Gouda kein Grundlebensmittel")
    pruefe(daten[1]["n"]["salt"] is None, "'-' beim Natrium ist unbekannt")
    pruefe(daten[1]["n"]["kcal"] == 0, "Wasser 0 kcal")
    pruefe(daten[2].get("basic") is True and daten[2]["en"] == "Potato, raw", "Basis + en")
    text = json.dumps(daten, ensure_ascii=False)
    pruefe('"fibre": null' in text, "null im JSON")
    if fehler:
        print("Selbsttest FEHLER: " + "; ".join(fehler))
        return 1
    print("Selbsttest OK (%d Einträge)" % len(daten))
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description="BLS 4.0 (xlsx) in kompaktes JSON umwandeln")
    parser.add_argument("excel", nargs="?", help="Pfad zu BLS_4_0_Daten_2025_DE.xlsx (lokal)")
    parser.add_argument("ausgabe", nargs="?", help="Pfad der JSON-Ausgabe")
    parser.add_argument("--basis-liste", help="Textdatei, ein BLS-Code je Zeile: als Grundlebensmittel markieren")
    parser.add_argument("--selftest", action="store_true", help="Kleine Probe ohne Excel umwandeln und prüfen")
    args = parser.parse_args(argv)

    if args.selftest:
        return selftest()
    if not args.excel or not args.ausgabe:
        parser.error("Excel-Pfad und Ausgabe-Pfad angeben (oder --selftest)")
    basis = set()
    if args.basis_liste:
        with open(args.basis_liste, encoding="utf-8") as f:
            basis = {z.strip() for z in f if z.strip()}
    daten = umwandeln(excel_zeilen(args.excel), basis)
    schreiben(daten, args.ausgabe)
    print("%d Lebensmittel geschrieben nach %s" % (len(daten), args.ausgabe))
    return 0


if __name__ == "__main__":
    sys.exit(main())
