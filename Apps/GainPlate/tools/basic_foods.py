#!/usr/bin/env python3
"""Erzeugt Resources/BasicFoods.json und Resources/Ingredients.json von GainPlate aus der USDA-Quelldatei.

So läuft es (README)
--------------------
1. Bei USDA FoodData Central (https://fdc.nal.usda.gov/download-datasets) die CSV-ZIP-Dateien laden, z. B.
   FoodData_Central_sr_legacy_food_csv_2018-04.zip und FoodData_Central_foundation_food_csv_2024-10-31.zip.
2. Jede ZIP in einen eigenen Ordner mit dem Namen der ZIP entpacken (der Ordnername nennt den Datenstand):
       unzip FoodData_Central_sr_legacy_food_csv_2018-04.zip -d usda/FoodData_Central_sr_legacy_food_csv_2018-04
3. Aus dem Repo-Wurzelordner:
       python3 Apps/GainPlate/tools/basic_foods.py \\
           --usda-dir usda/FoodData_Central_sr_legacy_food_csv_2018-04 \\
           --usda-dir usda/FoodData_Central_foundation_food_csv_2024-10-31 \\
           --report usda-report.md
   Ohne `--out-dir` schreibt es nach Apps/GainPlate/Resources/. Der Lauf bricht ab, wenn eine USDA-Beschreibung aus
   `basic_foods_selection.py` nicht genau so in food.csv steht (der Bericht nennt ähnliche Einträge). Mit
   `--allow-missing` werden solche Einträge weggelassen statt abzubrechen.
4. Den Bericht lesen (Atwater-Warnungen, weggelassene Einträge, 10 g Öl gegen 90 kcal), dann die beiden JSON-Dateien
   ins Repo übernehmen. Der Workflow-Vorschlag `usda-basic-foods.workflow.yml.example` macht Schritt 1 bis 3 auf
   einem GitHub-Rechner und lädt Dateien und Bericht als Artefakt hoch.

Was das Skript tut
------------------
Es liest food.csv, nutrient.csv, food_nutrient.csv und (für Portionen) food_portion.csv im üblichen FDC-CSV-Aufbau,
sucht jeden Eintrag der Auswahl über die genaue Beschreibung innerhalb des gewählten Datentyps (sr_legacy_food oder
foundation_food) und übernimmt je 100 g: Energie (1008 kcal; bei Foundation Foods ohne 1008: 2048, sonst 2047, Atwater),
Eiweiß 1003, Kohlenhydrate 1005, Fett 1004, Ballaststoffe 1079, Zucker 2000, gesättigte Fettsäuren 1258, Natrium 1093,
Alkohol 1018. Jeder Eintrag bekommt `fdcId`, `dataType` und `source` (Datensatz und Datenstand aus dem Ordnernamen).
Gerundet wird nur: kcal ganz, Gramm auf 0,1, Natrium ganz in mg. Fehlt ein Wert bei USDA, fehlt er in der Datei (nie
geschätzt). Fehlt einer der vier Kernwerte (kcal, Eiweiß, Kohlenhydrate, Fett), zählt der Eintrag als nicht gefunden,
weil die App ihn ohne diese Werte nicht lesen kann. Die Atwater-Probe und die übrigen Plausibilitätsproben stehen nur als
Warnung im Bericht; das Skript ändert deswegen keinen Wert.

Haushaltsmaße (Wunsch des Inhabers 10.12.2026: EL, TL, Tasse, Stück, Glas direkt unter den Gramm): Für jedes
Grundlebensmittel schreibt das Skript die Zeilen aus food_portion.csv derselben FDC-Nummer in das freiwillige Feld
`"portions": [{"label": "EL", "en": "tbsp", "amount": 1, "grams": 13.5}, ...]` (`label` deutsch, `en` die
USDA-Bezeichnung ohne Klammerzusatz, `amount` die Menge der Zeile, `grams` deren Gramm, auf 0,1 gerundet). Regel:
- Nur Zeilen, die in food_portion.csv stehen; nichts wird geschätzt oder umgerechnet.
- Übersetzt nach der Tabelle `PORTION_HEADS`: tbsp → EL, tsp → TL, cup → Tasse, glass → Glas, slice → Scheibe,
  piece/fruit → Stück, large/medium/small (auch extra large, extra small, jumbo) → Stück, groß/mittel/klein usw.
  Ein Zusatz nach dem Maß (z. B. „cup, chopped“) wird nach `PORTION_DETAILS` übersetzt („Tasse, gehackt“).
  Klammerzusätze (Maße in Zoll, „8 fl oz“, „4.86 large eggs“) fallen im deutschen Namen weg.
- Alles andere wird weggelassen (oz, fl oz, lb, NLEA serving, serving, package, unbekannter Zusatz) und im Bericht
  gezählt. Grund: die App zeigt deutsche Maße; englische oder unklare Maße wären dort nicht verständlich.
- Gleicher deutscher Name mit gleicher Menge zweimal: nur die Zeile mit der kleinsten seq_num bleibt (Bericht).
- Hat ein Lebensmittel keine passende Zeile, fehlt das Feld ganz. Die App liest es heute nicht; `BasicFood` ist
  ein synthetisiertes `Decodable` mit dem normalen `JSONDecoder` und übergeht unbekannte Schlüssel.

Hinweis zum Stand (3.12.2026): Die jetzige Resources/BasicFoods.json ist noch die alte, von Hand übertragene Tabelle
ohne `fdcId`. Sie bleibt hinter dem Schalter `BasicFoods.sourceVerified = false` und muss durch die von diesem Skript
erzeugte Datei ersetzt werden, bevor der Schalter umgelegt wird (Messlatte Nr. 38). Der Test
`P2FoodDataTests.testEveryRowComesFromTheGeneratedUSDAFile` wacht darüber.

Daten: USDA FoodData Central, U.S. Department of Agriculture, Agricultural Research Service; gemeinfrei (CC0).
"""
import argparse
import csv
import difflib
import importlib.util
import json
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_OUT = HERE.parent / "Resources"

SR = "sr_legacy_food"
FF = "foundation_food"
DATASET_NAMES = {"sr_legacy_food": "SR Legacy", "foundation_food": "Foundation Foods"}

# Nährstoff-Nummern (Spalte `id` in nutrient.csv, `nutrient_id` in food_nutrient.csv) und erwartete Einheit.
N_KCAL, N_KCAL_ATWATER_SPECIFIC, N_KCAL_ATWATER_GENERAL = 1008, 2048, 2047
NUTRIENTS = {
    "protein": (1003, "G"), "carbs": (1005, "G"), "fat": (1004, "G"), "fiber": (1079, "G"), "sugar": (2000, "G"),
    "satFat": (1258, "G"), "sodium": (1093, "MG"), "alcohol": (1018, "G"),
}
ENERGY_IDS = (N_KCAL, N_KCAL_ATWATER_SPECIFIC, N_KCAL_ATWATER_GENERAL)
CORE = ("kcal", "protein", "carbs", "fat")

# Wert, den die App heute für 1 EL Öl annimmt (Sources/Estimate.swift, HiddenFat.extraKcal). Nur für den Vergleich im
# Bericht; der Generator schreibt ihn nirgends hin.
APP_OIL_KCAL_PER_TBSP = 90
OIL_TOLERANCE = 0.05

# Haushaltsmaße aus food_portion.csv: englischer Anfang des Maßes → (deutsches Maß, Größe oder None). Längste zuerst.
PORTION_HEADS = [
    ("extra large", "Stück", "sehr groß"), ("extra small", "Stück", "sehr klein"), ("jumbo", "Stück", "extragroß"),
    ("large", "Stück", "groß"), ("medium", "Stück", "mittel"), ("small", "Stück", "klein"),
    ("tablespoons", "EL", None), ("tablespoon", "EL", None), ("tbsp", "EL", None),
    ("teaspoons", "TL", None), ("teaspoon", "TL", None), ("tsp", "TL", None),
    ("cups", "Tasse", None), ("cup", "Tasse", None), ("glass", "Glas", None),
    ("slices", "Scheibe", None), ("slice", "Scheibe", None),
    ("pieces", "Stück", None), ("piece", "Stück", None), ("fruit", "Stück", None),
]
# Zusatz nach dem Maß (z. B. „cup, chopped“, „slice, large“, „cup slices“). Unbekannter Zusatz → Zeile weglassen.
PORTION_DETAILS = {
    "chopped": "gehackt", "diced": "gewürfelt", "chopped or diced": "gehackt oder gewürfelt", "sliced": "in Scheiben",
    "slices": "in Scheiben", "mashed": "zerdrückt", "shredded": "geraspelt", "grated": "gerieben", "whole": "ganz",
    "halves": "Hälften", "pieces": "Stücke", "cubes": "Würfel", "cubed": "Würfel", "packed": "fest gedrückt",
    "unpacked": "locker", "crumbled": "zerbröckelt", "melted": "geschmolzen", "cooked": "gekocht", "raw": "roh",
    "quartered or chopped": "geviertelt oder gehackt", "pitted": "entsteint", "large": "groß", "medium": "mittel",
    "small": "klein", "thin": "dünn", "thick": "dick", "without skin and seed": "ohne Schale und Kern",
    "without skin and seeds": "ohne Schale und Kerne",
}

csv.field_size_limit(min(sys.maxsize, 2 ** 31 - 1))


# --- Eingaben ---------------------------------------------------------------------------------------------------------

def load_selection(path):
    spec = importlib.util.spec_from_file_location("basic_foods_selection", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def find_csv_dir(root):
    """Ordner mit food.csv: der angegebene selbst oder genau ein Unterordner (je nach ZIP-Aufbau)."""
    root = pathlib.Path(root)
    if (root / "food.csv").is_file():
        return root
    hits = sorted({p.parent for p in root.glob("*/food.csv")} | {p.parent for p in root.glob("*/*/food.csv")})
    if len(hits) != 1:
        sys.exit(f"Keine eindeutige food.csv unter {root} gefunden ({len(hits)} Treffer).")
    return hits[0]


def release_of(root, csv_dir):
    """Datenstand aus dem Ordnernamen, z. B. FoodData_Central_sr_legacy_food_csv_2018-04 → (sr_legacy_food, 2018-04)."""
    for name in (pathlib.Path(root).name, csv_dir.name, csv_dir.parent.name):
        m = re.search(r"FoodData_Central_(?:([a-z_]+?)_)?csv_\s*(\d{4}-\d{2}(?:-\d{2})?)", name)
        if m:
            return (m.group(1) or "all"), m.group(2)
    sys.exit(f"Datenstand nicht erkennbar: {root}. Den Ordner wie die ZIP-Datei benennen, "
             "z. B. FoodData_Central_sr_legacy_food_csv_2018-04.")


def read_csv(path):
    with open(path, newline="", encoding="utf-8-sig") as handle:
        yield from csv.DictReader(handle)


class Dataset:
    def __init__(self, root):
        self.dir = find_csv_dir(root)
        self.kind, self.release = release_of(root, self.dir)
        self.foods = {}   # (data_type, description) → [fdc_id]
        self.types = {}   # fdc_id → data_type
        for row in read_csv(self.dir / "food.csv"):
            dt = row.get("data_type", "")
            if dt not in (SR, FF):
                continue
            fid = int(row["fdc_id"])
            self.foods.setdefault((dt, row["description"]), []).append(fid)
            self.types[fid] = dt

    def label(self, data_type):
        return f"{DATASET_NAMES.get(data_type, data_type)} {self.release}"


def read_nutrient_units(datasets):
    units = {}
    for ds in datasets:
        path = ds.dir / "nutrient.csv"
        if not path.is_file():
            sys.exit(f"nutrient.csv fehlt in {ds.dir}")
        for row in read_csv(path):
            try:
                units[int(row["id"])] = (row.get("name", ""), row.get("unit_name", "").upper())
            except (KeyError, ValueError):
                continue
    problems = []
    for nid, unit in [(N_KCAL, "KCAL")] + list(NUTRIENTS.values()):
        if nid in units and units[nid][1] != unit:
            problems.append(f"Nährstoff {nid}: Einheit {units[nid][1]} statt {unit}")
    if N_KCAL not in units:
        problems.append("Nährstoff 1008 (Energie, kcal) fehlt in nutrient.csv")
    if problems:
        sys.exit("nutrient.csv passt nicht zum erwarteten Aufbau:\n" + "\n".join(problems))
    return units


def read_amounts(datasets, wanted):
    wanted_nutrients = set(ENERGY_IDS) | {nid for nid, _ in NUTRIENTS.values()}
    amounts = {}
    for ds in datasets:
        for row in read_csv(ds.dir / "food_nutrient.csv"):
            try:
                fid = int(row["fdc_id"])
                nid = int(row["nutrient_id"])
            except (KeyError, ValueError):
                continue
            if fid not in wanted or nid not in wanted_nutrients:
                continue
            text = (row.get("amount") or "").strip()
            if text == "":
                continue
            amounts.setdefault(fid, {})[nid] = float(text)
    return amounts


def read_portions(datasets, wanted):
    units = {}
    portions = {}
    for ds in datasets:
        unit_path = ds.dir / "measure_unit.csv"
        if unit_path.is_file():
            for row in read_csv(unit_path):
                units[row.get("id", "")] = (row.get("name") or "").strip().lower()
        path = ds.dir / "food_portion.csv"
        if not path.is_file():
            continue
        for row in read_csv(path):
            try:
                fid = int(row["fdc_id"])
            except (KeyError, ValueError):
                continue
            if fid in wanted:
                portions.setdefault(fid, []).append(row)
    return portions, units


def portion_text(row, unit_names):
    """Englische Bezeichnung einer food_portion-Zeile: Einheit (Foundation Foods) und Zusatz, sonst modifier bzw.
    portion_description (SR Legacy, Einheit „undetermined“)."""
    unit = unit_names.get((row.get("measure_unit_id") or "").strip(), "")
    modifier = (row.get("modifier") or "").strip()
    description = (row.get("portion_description") or "").strip()
    if unit and unit != "undetermined":
        return ", ".join(x for x in (unit, modifier) if x)
    return modifier or description


def portion_label(text):
    """(deutsches Maß, englisches Maß) oder None, wenn das Maß nicht in PORTION_HEADS/PORTION_DETAILS steht."""
    english = re.sub(r"\s+", " ", re.sub(r"\([^)]*\)", " ", text.lower())).strip(" ,")
    for head, german, size in PORTION_HEADS:
        if english == head or english.startswith(head + " ") or english.startswith(head + ","):
            rest = english[len(head):].strip(" ,")
            parts = [size] if size else []
            if rest:
                if rest not in PORTION_DETAILS:
                    return None
                parts.append(PORTION_DETAILS[rest])
            return (", ".join([german] + parts), english)
    return None


def household_portions(rows, unit_names, dropped, notes, key):
    """Haushaltsmaße eines Grundlebensmittels aus seinen food_portion-Zeilen (Regel im Kopf der Datei)."""
    out, seen = [], set()
    for row in sorted(rows, key=lambda r: (int(float(r.get("seq_num") or 0)), r.get("id") or "")):
        text = portion_text(row, unit_names)
        try:
            amount = float(row.get("amount") or 0)
            grams = float(row.get("gram_weight") or 0)
        except ValueError:
            continue
        label = portion_label(text)
        if not label or amount <= 0 or grams <= 0:
            dropped[text.lower() or "(leer)"] = dropped.get(text.lower() or "(leer)", 0) + 1
            continue
        amount = round(amount, 3)
        if (label[0], amount) in seen:
            notes.append(f"{key}: „{text}“ doppelt als {label[0]}, erste Zeile genommen")
            continue
        seen.add((label[0], amount))
        out.append({"label": label[0], "en": label[1], "amount": int(amount) if amount.is_integer() else amount,
                    "grams": round(grams, 1)})
    return out


# --- Zuordnung -----------------------------------------------------------------------------------------------------------

class Resolver:
    def __init__(self, datasets):
        self.datasets = datasets
        self.missing = []   # (Bereich, Kennung, Beschreibung, Grund, Vorschläge)

    def resolve(self, area, key, description, data_type):
        holders = [ds for ds in self.datasets if any(k[0] == data_type for k in ds.foods)]
        if not holders:
            self.missing.append((area, key, description, f"kein Datensatz vom Typ {data_type} geladen", []))
            return None
        hits = [(ds, fid) for ds in holders for fid in ds.foods.get((data_type, description), [])]
        if len(hits) == 1:
            return hits[0]
        if len(hits) > 1:
            ids = ", ".join(str(fid) for _, fid in hits)
            self.missing.append((area, key, description, f"mehrdeutig ({ids})", []))
            return None
        pool = [d for ds in holders for (dt, d) in ds.foods if dt == data_type]
        head = description.split(",")[0] + ","
        close = sorted(d for d in pool if d.startswith(head))[:5]
        close += [d for d in difflib.get_close_matches(description, pool, n=3, cutoff=0.6) if d not in close]
        self.missing.append((area, key, description, f"nicht in {data_type}", close))
        return None


def values(fid, amounts):
    """Werte je 100 g aus food_nutrient.csv, ungerundet. Fehlt ein Wert, fehlt der Schlüssel."""
    raw = amounts.get(fid, {})
    out = {}
    for nid in ENERGY_IDS:
        if nid in raw:
            out["kcal"] = raw[nid]
            out["kcalNutrient"] = nid
            break
    for key, (nid, _) in NUTRIENTS.items():
        if nid in raw:
            out[key] = raw[nid]
    return out


def rounded(v):
    out = {"kcal": int(round(v["kcal"])), "protein": round(v["protein"], 1), "carbs": round(v["carbs"], 1),
           "fat": round(v["fat"], 1)}
    for key in ("fiber", "sugar", "satFat"):
        if key in v:
            out[key] = round(v[key], 1)
    if "sodium" in v:
        out["sodium"] = int(round(v["sodium"]))
    if v.get("alcohol", 0) > 0:
        out["alcohol"] = round(v["alcohol"], 1)
    return out


def warnings_for(key, v):
    """Plausibilitätsproben wie in Tests/P2FoodDataTests.swift. Nur Hinweise, nie eine Änderung."""
    out = []
    alc = 7 * v.get("alcohol", 0)
    fib = v.get("fiber", 0)
    plain = 4 * v["protein"] + 4 * v["carbs"] + 9 * v["fat"] + alc
    fibre = 4 * v["protein"] + 4 * max(v["carbs"] - fib, 0) + 2 * fib + 9 * v["fat"] + alc
    if min(abs(plain - v["kcal"]), abs(fibre - v["kcal"])) > max(0.15 * v["kcal"], 8):
        out.append(f"{key}: Atwater-Probe passt nicht ({v['kcal']:.0f} kcal, Atwater {plain:.0f})")
    if v["protein"] + v["carbs"] + v["fat"] > 100.5:
        out.append(f"{key}: mehr als 100 g Nährstoffe je 100 g")
    if not 0 <= v["kcal"] <= 900:
        out.append(f"{key}: {v['kcal']:.0f} kcal außerhalb 0 bis 900")
    for part, whole, text in (("sugar", "carbs", "Zucker"), ("fiber", "carbs", "Ballaststoffe"),
                              ("satFat", "fat", "gesättigte Fette")):
        if part in v and v[part] > v[whole] + 0.05:
            out.append(f"{key}: {text} größer als {whole}")
    return out


def check_selection(sel):
    problems = []
    ids = set()
    for r in sel.BASIC:
        if r["id"] in ids:
            problems.append(f"{r['id']}: Kennung doppelt")
        ids.add(r["id"])
        if not r["de"].strip() or not r["en"].strip():
            problems.append(f"{r['id']}: Name fehlt")
        if r["group"] not in sel.GROUPS:
            problems.append(f"{r['id']}: unbekannte Gruppe {r['group']}")
        if not r["usda"].strip():
            problems.append(f"{r['id']}: USDA-Beschreibung fehlt")
    for area, rows in (("Zutat", sel.INGREDIENTS), ("Portion", sel.PORTIONS), ("Vorschlag", sel.SUGGESTIONS)):
        seen = set()
        for r in rows:
            if r["id"] in seen:
                problems.append(f"{area} {r['id']}: Kennung doppelt")
            seen.add(r["id"])
    basic_ids = {r["id"] for r in sel.BASIC}
    ing_ids = {r["id"] for r in sel.INGREDIENTS}
    for s in sel.SUGGESTIONS:
        for part in s["parts"]:
            ref = part["ref"]
            if ref.startswith("b:") and ref[2:] not in basic_ids:
                problems.append(f"Vorschlag {s['id']}: {ref} unbekannt")
            if ref.startswith("i:") and ref[2:] not in ing_ids:
                problems.append(f"Vorschlag {s['id']}: {ref} unbekannt")
            if not part["grams"] > 0:
                problems.append(f"Vorschlag {s['id']}: Gramm fehlen")
    if problems:
        sys.exit("Auswahl fehlerhaft, nichts geschrieben:\n" + "\n".join(problems))


# --- Hauptteil -------------------------------------------------------------------------------------------------------------

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--usda-dir", action="append", required=True,
                        help="entpackter FoodData-Central-CSV-Ordner (mehrfach möglich, Name wie die ZIP-Datei)")
    parser.add_argument("--report", help="Bericht als Markdown schreiben")
    parser.add_argument("--out-dir", default=str(DEFAULT_OUT), help="Zielordner für die JSON-Dateien")
    parser.add_argument("--selection", default=str(HERE / "basic_foods_selection.py"))
    parser.add_argument("--allow-missing", action="store_true",
                        help="nicht gefundene Einträge weglassen statt abzubrechen")
    args = parser.parse_args(argv)

    sel = load_selection(args.selection)
    check_selection(sel)
    datasets = [Dataset(d) for d in args.usda_dir]
    read_nutrient_units(datasets)
    resolver = Resolver(datasets)

    lookup = resolver.resolve
    basic_hits = {r["id"]: lookup("Grundlebensmittel", r["id"], r["usda"], r["dataType"]) for r in sel.BASIC}
    ing_hits = {r["id"]: lookup("Zutat", r["id"], r["usda"], r["dataType"]) for r in sel.INGREDIENTS}
    portion_hits = {r["id"]: lookup("Portion", r["id"], r["usda"], r["dataType"]) for r in sel.PORTIONS}
    free_hits = {}
    for s in sel.SUGGESTIONS:
        for part in s["parts"]:
            ref = part["ref"]
            if not ref.startswith(("b:", "i:")) and ref not in free_hits:
                free_hits[ref] = lookup("Vorschlag", s["id"], ref, SR)

    wanted = {fid for hit in list(basic_hits.values()) + list(ing_hits.values()) + list(free_hits.values())
              + list(portion_hits.values()) if hit for fid in [hit[1]]}
    amounts = read_amounts(datasets, wanted)
    portions_raw, unit_names = read_portions(
        datasets, {h[1] for h in list(portion_hits.values()) + list(basic_hits.values()) if h})

    warnings = []
    core_missing = []
    used_labels = set()

    def build(area, key, hit):
        if not hit:
            return None
        ds, fid = hit
        v = values(fid, amounts)
        lacking = [k for k in CORE if k not in v]
        if lacking:
            core_missing.append((area, key, fid, lacking))
            resolver.missing.append((area, key, f"FDC {fid}", "Kernwert fehlt: " + ", ".join(lacking), []))
            return None
        warnings.extend(f"{area} " + w for w in warnings_for(key, v))
        data_type = ds.types[fid]
        used_labels.add(ds.label(data_type))
        return ds, fid, data_type, v

    # Grundlebensmittel
    foods = []
    household_dropped = {}
    household_notes = []
    for r in sel.BASIC:
        built = build("Grundlebensmittel", r["id"], basic_hits[r["id"]])
        if not built:
            continue
        ds, fid, data_type, v = built
        out = {"id": r["id"], "group": r["group"], "de": r["de"], "en": r["en"]}
        out.update(rounded(v))
        if r["serving"]:
            out["serving"] = r["serving"]
        if r["ml"]:
            out["liquid"] = True
        if r["kw"]:
            out["keywords"] = r["kw"]
        household = household_portions(portions_raw.get(fid, []), unit_names, household_dropped, household_notes, r["id"])
        if household:
            out["portions"] = household
        out.update({"fdcId": fid, "dataType": data_type, "source": "USDA FoodData Central, " + ds.label(data_type)})
        foods.append(out)

    # Zutaten
    per100 = {}
    ingredients = []
    for r in sel.INGREDIENTS:
        built = build("Zutat", r["id"], ing_hits[r["id"]])
        if not built:
            continue
        ds, fid, data_type, v = built
        per100["i:" + r["id"]] = (fid, data_type, ds, v, r["usda"])
        out = {"id": r["id"], "usda": r["usda"]}
        out.update(rounded(v))
        out.update({"fdcId": fid, "dataType": data_type, "source": "USDA FoodData Central, " + ds.label(data_type)})
        if r["note"]:
            out["note"] = r["note"]
        ingredients.append(out)
    for r in sel.BASIC:
        hit = basic_hits[r["id"]]
        if hit and all(k in values(hit[1], amounts) for k in CORE):
            per100["b:" + r["id"]] = (hit[1], hit[0].types[hit[1]], hit[0], values(hit[1], amounts), r["usda"])

    # Portionen aus food_portion.csv
    portions = []
    portion_notes = []
    for r in sel.PORTIONS:
        hit = portion_hits[r["id"]]
        if not hit:
            continue
        ds, fid = hit
        found = []
        for row in portions_raw.get(fid, []):
            unit = unit_names.get(row.get("measure_unit_id", ""), "")
            texts = {(row.get("modifier") or "").strip().lower(), (row.get("portion_description") or "").strip().lower()}
            if unit and unit != "undetermined":
                texts |= {unit, (unit + " " + (row.get("modifier") or "")).strip().lower()}
            if texts & set(r["matches"]):
                amount = float(row.get("amount") or 1) or 1
                found.append((int(row.get("seq_num") or 0), float(row["gram_weight"]) / amount, row))
        if not found:
            resolver.missing.append(("Portion", r["id"], f"FDC {fid}", f"kein Maß {r['matches']} in food_portion.csv",
                                     [f"{(x.get('amount') or '')} {(x.get('modifier') or x.get('portion_description') or '')}"
                                      f" = {x.get('gram_weight')} g" for x in portions_raw.get(fid, [])][:6]))
            continue
        found.sort(key=lambda t: t[0])
        grams = round(found[0][1], 2)
        if len({round(g, 2) for _, g, _ in found}) > 1:
            portion_notes.append(f"{r['id']}: mehrere Maße passen, genommen das erste ({grams} g)")
        data_type = ds.types[fid]
        used_labels.add(ds.label(data_type))
        portions.append({"id": r["id"], "measure": r["measure"], "grams": grams, "usda": r["usda"], "fdcId": fid,
                         "dataType": data_type, "source": "USDA FoodData Central, " + ds.label(data_type)})

    # Feste Vorschläge
    for ref, hit in free_hits.items():
        built = build("Vorschlag", ref, hit)
        if built:
            ds, fid, data_type, v = built
            per100[ref] = (fid, data_type, ds, v, ref)
    suggestions = []
    suggestion_lines = []
    oil_check = None
    for s in sel.SUGGESTIONS:
        parts, kcal, protein, complete = [], 0.0, 0.0, True
        for part in s["parts"]:
            entry = per100.get(part["ref"])
            if not entry:
                complete = False
                continue
            fid, data_type, ds, v, usda = entry
            kcal += v["kcal"] * part["grams"] / 100
            protein += v["protein"] * part["grams"] / 100
            parts.append({"usda": usda, "fdcId": fid, "dataType": data_type, "grams": part["grams"]})
        if not complete:
            resolver.missing.append(("Vorschlag", s["id"], s["label"], "ein Bestandteil fehlt", []))
            continue
        suggestions.append({"id": s["id"], "list": s["where"], "label": s["label"], "kcal": int(round(kcal)),
                            "protein": round(protein, 1), "parts": parts})
        grams = " + ".join(f"{p['grams']:g} g {p['ref']}" for p in s["parts"])
        suggestion_lines.append(f"| {s['id']} | {s['where']} | {grams} | {kcal:.0f} | {protein:.1f} |")
        if s["id"] == sel.HIDDEN_FAT_SUGGESTION:
            oil_check = kcal

    # Abbruch bei fehlenden Einträgen
    missing = resolver.missing
    report = make_report(args, datasets, sel, foods, ingredients, portions, suggestions, missing, warnings,
                         portion_notes, suggestion_lines, oil_check, used_labels, household_dropped, household_notes)
    if args.report:
        pathlib.Path(args.report).write_text(report, encoding="utf-8")
    if missing and not args.allow_missing:
        print(report)
        sys.exit(f"{len(missing)} Einträge nicht gefunden, nichts geschrieben (Bericht oben). "
                 "Beschreibungen in basic_foods_selection.py korrigieren oder --allow-missing setzen.")

    source = "USDA FoodData Central, " + "; ".join(sorted(used_labels))
    out_dir = pathlib.Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    write_lines(out_dir / "BasicFoods.json", {"source": source, "license": "Public Domain (CC0)", "version": 2},
                [("foods", foods)])
    write_lines(out_dir / "Ingredients.json", {"source": source, "license": "Public Domain (CC0)", "version": 1},
                [("ingredients", ingredients), ("portions", portions), ("suggestions", suggestions)])
    print(f"{len(foods)} Grundlebensmittel, {len(ingredients)} Zutaten, {len(portions)} Portionen, "
          f"{len(suggestions)} Vorschläge geschrieben nach {out_dir} ({len(missing)} weggelassen, "
          f"{len(warnings)} Warnungen)")
    if oil_check is not None and abs(oil_check - APP_OIL_KCAL_PER_TBSP) > OIL_TOLERANCE * APP_OIL_KCAL_PER_TBSP:
        print(f"ACHTUNG: 10 g Öl = {oil_check:.1f} kcal nach USDA, die App nimmt {APP_OIL_KCAL_PER_TBSP} an "
              f"(mehr als {OIL_TOLERANCE:.0%} Abstand).")


def write_lines(path, header, lists):
    """Eine Zeile je Eintrag: gut lesbar in Git-Unterschieden, trotzdem klein."""
    text = "{" + ",".join(json.dumps(k) + ":" + json.dumps(v, ensure_ascii=False) for k, v in header.items())
    for name, rows in lists:
        body = ",\n".join(json.dumps(e, ensure_ascii=False, separators=(",", ":")) for e in rows)
        text += "," + json.dumps(name) + ":[\n" + body + ("\n" if rows else "") + "]"
    path.write_text(text + "}\n", encoding="utf-8")


def make_report(args, datasets, sel, foods, ingredients, portions, suggestions, missing, warnings, portion_notes,
                suggestion_lines, oil_check, used_labels, household_dropped=None, household_notes=()):
    lines = ["# USDA-Erzeugung GainPlate (BasicFoods.json, Ingredients.json)", ""]
    lines.append("Datensätze: " + ", ".join(f"`{ds.dir.name}` ({ds.kind}, {ds.release})" for ds in datasets))
    lines.append("")
    lines.append(f"- Grundlebensmittel: {len(foods)} von {len(sel.BASIC)}")
    lines.append(f"- Zutaten: {len(ingredients)} von {len(sel.INGREDIENTS)}")
    lines.append(f"- Portionen: {len(portions)} von {len(sel.PORTIONS)}")
    lines.append(f"- Vorschläge: {len(suggestions)} von {len(sel.SUGGESTIONS)}")
    lines.append(f"- Nicht gefunden: {len(missing)}" + (" (weggelassen, --allow-missing)" if args.allow_missing and missing
                                                         else ""))
    lines.append(f"- Warnungen (nur Hinweis, Werte unverändert): {len(warnings)}")
    lines.append("")
    lines.append("## 10 g Öl gegen die Annahme der App")
    lines.append("")
    if oil_check is None:
        lines.append("Nicht berechnet: der Öl-Eintrag fehlt.")
    else:
        diff = (oil_check - APP_OIL_KCAL_PER_TBSP) / APP_OIL_KCAL_PER_TBSP
        flag = "ABWEICHUNG über 5 %" if abs(diff) > OIL_TOLERANCE else "innerhalb 5 %"
        lines.append(f"10 g Öl = {oil_check:.1f} kcal (USDA), App: {APP_OIL_KCAL_PER_TBSP} kcal, "
                     f"Abstand {diff:+.1%}: {flag}.")
        tbsp = next((p for p in portions if p["id"] == "oil.tbsp"), None)
        if tbsp:
            lines.append(f"1 EL Öl wiegt laut USDA {tbsp['grams']} g, also {oil_check / 10 * tbsp['grams']:.0f} kcal.")
    lines.append("")
    lines.append("## Nicht gefunden")
    lines.append("")
    if not missing:
        lines.append("Keine.")
    for area, key, desc, why, close in missing:
        lines.append(f"- {area} `{key}`: „{desc}“, {why}")
        for c in close:
            lines.append(f"  - vorhanden: „{c}“")
    lines.append("")
    lines.append("## Warnungen")
    lines.append("")
    lines.extend(f"- {w}" for w in warnings) if warnings else lines.append("Keine.")
    lines.extend(f"- Portion {n}" for n in portion_notes)
    lines.append("")
    lines.append("## Portionen")
    lines.append("")
    lines.extend(f"- {p['id']}: {p['measure']} = {p['grams']} g (FDC {p['fdcId']})" for p in portions)
    lines.append("")
    lines.append("## Haushaltsmaße der Grundlebensmittel (food_portion.csv)")
    lines.append("")
    with_portions = [f for f in foods if f.get("portions")]
    lines.append(f"{len(with_portions)} von {len(foods)} Grundlebensmitteln mit Haushaltsmaß, "
                 f"{sum(len(f['portions']) for f in with_portions)} Maße.")
    labels = {}
    for f in with_portions:
        for p in f["portions"]:
            head = p["label"].split(",")[0]
            labels[head] = labels.get(head, 0) + 1
    if labels:
        lines.append("Je Maß: " + ", ".join(f"{k} {v}" for k, v in sorted(labels.items(), key=lambda kv: -kv[1])) + ".")
    dropped = household_dropped or {}
    if dropped:
        lines.append(f"Weggelassen (nicht in der Übersetzungstabelle): {sum(dropped.values())} Zeilen, häufigste:")
        top = sorted(dropped.items(), key=lambda kv: (-kv[1], kv[0]))[:25]
        lines.extend(f"- „{k}“: {v}" for k, v in top)
    lines.extend(f"- {n}" for n in household_notes)
    lines.append("")
    lines.append("## Feste Vorschläge (kcal und Eiweiß aus USDA, Gramm von Hand)")
    lines.append("")
    lines.append("| Kennung | Liste | Portion | kcal | Eiweiß g |")
    lines.append("|---|---|---|---|---|")
    lines.extend(suggestion_lines)
    lines.append("")
    lines.append("Quelle: USDA FoodData Central, " + "; ".join(sorted(used_labels)))
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    main()
