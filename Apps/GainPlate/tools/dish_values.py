#!/usr/bin/env python3
"""Rechnet die Gerichte des Wochenplans aus Resources/Ingredients.json nach (Messlatte Nr. 38: keine erfundenen Zahlen).

Liest `PlanDish.all` in Sources/WeekPlan.swift und `PlanDish.leanMore` in Sources/WeekPlanDishesLight.swift, summiert
für jedes Gericht kcal, Eiweiß, Kohlenhydrate und Fett aus den Zutaten-Gramm und den Werten je 100 g der erzeugten
Zutaten-Tabelle (USDA FoodData Central, `tools/basic_foods.py`) und vergleicht mit den Zahlen im Swift-Code.

Gerundet wird wie bisher in den Dateien: kcal der leichten Gerichte (`lean: true`) ganz, kcal der übrigen Gerichte auf
5 kcal, Eiweiß, Kohlenhydrate und Fett auf ganze Gramm. Die Zutaten-Gramm bleiben unverändert.

Aus dem Repo-Wurzelordner:
    python3 Apps/GainPlate/tools/dish_values.py            # nur prüfen, Abweichungen zeigen (Rückgabe 1 bei Abweichung)
    python3 Apps/GainPlate/tools/dish_values.py --write    # Zahlen in beiden Swift-Dateien neu schreiben
    python3 Apps/GainPlate/tools/dish_values.py --table    # alle Gerichte mit alten und neuen Werten zeigen

Gleiche Rechnung wie `LeanWeekPlanTests.testEveryDishRecomputesFromTheUSDAIngredientFile`.

GP-0355 (Video des Inhabers 10.12.2026, F18): eingebaute Gerichte für die Suche (Reiter „Mahlzeiten“), ohne Netz.
    python3 Apps/GainPlate/tools/dish_values.py --dishes          # Resources/Dishes.json neu schreiben
    python3 Apps/GainPlate/tools/dish_values.py --check-dishes    # Dishes.json gegen BasicFoods.json nachrechnen
Jede Zutat eines Wochenplan-Gerichts wird über die FDC-Nummer genau einem Eintrag in `Resources/BasicFoods.json`
zugeordnet (dieselbe USDA-Zeile, keine ähnliche). Fehlt eine Zutat dort, bleibt das ganze Gericht weg (keine
Schätzung); die fehlenden Grundlebensmittel stehen in der Datei unter „omitted“ und in APP.md („für später“).
Werte des ganzen Rezepts (eine Portion = das Rezept) aus Gramm × Wert je 100 g, auf 0,1 gerundet. Gleiche Rechnung wie
`Z2Gp0355bDishValuesTests`. Namen DE und EN aus den Texten `dish.<id>` der App.
"""
import argparse
import json
import re
import sys
from pathlib import Path

APP = Path(__file__).resolve().parent.parent
INGREDIENTS = APP / "Resources" / "Ingredients.json"
BASIC = APP / "Resources" / "BasicFoods.json"
DISHES = APP / "Resources" / "Dishes.json"
STRINGS = {"de": APP / "Resources" / "de.lproj" / "Localizable.strings",
           "en": APP / "Resources" / "en.lproj" / "Localizable.strings"}
# Weitere Suchwörter (nur Wörter, keine Zahlen): damit z. B. „Spaghetti“ die „Nudeln Bolognese“ findet.
KEYWORDS = {
    "bolognese": "spaghetti",
    "pancakes": "eierkuchen crepes",
    "frenchtoast": "french toast",
    "meatballs": "buletten fleischpflanzerl",
    "omelette": "omelet",
}
FILES = [APP / "Sources" / "WeekPlan.swift", APP / "Sources" / "WeekPlanDishesLight.swift"]

DISH = re.compile(
    r'PlanDish\(id: "(?P<id>\w+)", slot: \.(?P<slot>\w+), '
    r'kcal: (?P<kcal>[\d.]+), protein: (?P<protein>[\d.]+), carbs: (?P<carbs>[\d.]+), fat: (?P<fat>[\d.]+), '
    r'ingredients: \[(?P<ings>.*?)\], easy: (?P<easy>true|false)(?P<lean>, lean: true)?\)',
    re.S,
)
ING = re.compile(r'\.init\(id: "(\w+)", grams: ([\d.]+)\)')
FIELDS = ["kcal", "protein", "carbs", "fat"]


def load_table():
    data = json.loads(INGREDIENTS.read_text(encoding="utf-8"))
    return data["source"], {row["id"]: row for row in data["ingredients"]}


def step(field, lean):
    if field == "kcal":
        return 1 if lean else 5
    return 1


def rounded(value, unit):
    # Kaufmännisch (0,5 nach oben), nicht Pythons Banker-Rundung.
    return int((value / unit) + 0.5) * unit if value >= 0 else -int((-value / unit) + 0.5) * unit


def compute(ings, table):
    total = {f: 0.0 for f in FIELDS}
    missing = []
    for ing_id, grams in ings:
        row = table.get(ing_id)
        if row is None:
            missing.append(ing_id)
            continue
        for f in FIELDS:
            total[f] += row[f] * grams / 100
    return total, missing


def dishes(text):
    for m in DISH.finditer(text):
        ings = [(i, float(g)) for i, g in ING.findall(m.group("ings"))]
        yield m, ings


def fmt(value):
    return str(int(value)) if float(value).is_integer() else str(value)


def strings(lang):
    out = {}
    for line in STRINGS[lang].read_text(encoding="utf-8").splitlines():
        m = re.match(r'^"(dish\.\w+)"\s*=\s*"(.*)";\s*$', line)
        if m:
            out[m.group(1)] = m.group(2).replace('\\"', '"')
    return out


def basic_table():
    data = json.loads(BASIC.read_text(encoding="utf-8"))
    return data["source"], {row["id"]: row for row in data["foods"]}


def ingredient_map():
    """Zutat des Wochenplans -> Kennung in BasicFoods.json, nur bei gleicher FDC-Nummer (sonst None)."""
    ingredients = json.loads(INGREDIENTS.read_text(encoding="utf-8"))["ingredients"]
    _, basics = basic_table()
    by_fdc = {}
    for row in basics.values():
        if row.get("fdcId") is not None:
            by_fdc.setdefault(row["fdcId"], row["id"])
    return {row["id"]: (by_fdc.get(row["fdcId"]), row["usda"]) for row in ingredients}


def one_decimal(value):
    return rounded(value * 10, 1) / 10


def dish_totals(items, basics):
    total = {f: 0.0 for f in FIELDS}
    for basic_id, grams in items:
        row = basics[basic_id]
        for f in FIELDS:
            total[f] += row[f] * grams / 100
    return {f: one_decimal(total[f]) for f in FIELDS}


def build_dishes():
    source, basics = basic_table()
    mapping = ingredient_map()
    de, en = strings("de"), strings("en")
    dishes, omitted = [], []
    for path in FILES:
        for m, ings in dishes_in(path.read_text(encoding="utf-8")):
            dish_id = m.group("id")
            missing = [i for i, _ in ings if mapping.get(i, (None, None))[0] is None]
            if missing:
                omitted.append({"id": dish_id, "missing": sorted(set(missing))})
                continue
            items = [(mapping[i][0], g) for i, g in ings]
            row = {"id": dish_id, "slot": m.group("slot"), "de": de["dish." + dish_id], "en": en["dish." + dish_id]}
            if dish_id in KEYWORDS:
                row["keywords"] = KEYWORDS[dish_id]
            row["ingredients"] = [{"id": b, "grams": g} for b, g in items]
            row["grams"] = one_decimal(sum(g for _, g in items))
            row.update(dish_totals(items, basics))
            dishes.append(row)
    missing_foods = sorted({i for o in omitted for i in o["missing"]})
    return {
        "source": source,
        "basis": "BasicFoods.json",
        "note": "Mengen: Rezept der App (Wochenplan). Werte: Summe der Zutaten aus BasicFoods.json, je Rezept "
                "(eine Portion = das ganze Rezept), auf 0,1 gerundet. Erzeugt mit tools/dish_values.py --dishes.",
        "dishes": dishes,
        "omitted": omitted,
        "missingBasicFoods": [{"ingredient": i, "usda": mapping[i][1]} for i in missing_foods],
    }


def dishes_in(text):
    return dishes(text)


def check_dishes():
    _, basics = basic_table()
    data = json.loads(DISHES.read_text(encoding="utf-8"))
    problems = 0
    for d in data["dishes"]:
        items = [(i["id"], i["grams"]) for i in d["ingredients"]]
        unknown = [b for b, _ in items if b not in basics]
        if unknown:
            problems += 1
            print(f"FEHLT {d['id']}: {', '.join(unknown)} nicht in BasicFoods.json")
            continue
        new = dish_totals(items, basics)
        for f in FIELDS:
            if abs(new[f] - d[f]) > 0.051:
                problems += 1
                print(f"ALT {d['id']} {f} {d[f]} -> {new[f]}")
    expected = build_dishes()
    if expected != data:
        problems += 1
        print("Dishes.json weicht vom erzeugten Stand ab: python3 Apps/GainPlate/tools/dish_values.py --dishes")
    print(f"{len(data['dishes'])} Gerichte in Dishes.json, {len(data['omitted'])} weggelassen, {problems} Abweichungen")
    return 1 if problems else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--write", action="store_true", help="Zahlen in den Swift-Dateien neu schreiben")
    parser.add_argument("--table", action="store_true", help="alle Gerichte zeigen")
    parser.add_argument("--dishes", action="store_true", help="Resources/Dishes.json aus BasicFoods.json schreiben")
    parser.add_argument("--check-dishes", action="store_true", help="Resources/Dishes.json nachrechnen")
    args = parser.parse_args()
    if args.dishes:
        data = build_dishes()
        DISHES.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"{len(data['dishes'])} Gerichte geschrieben, {len(data['omitted'])} weggelassen "
              f"(fehlend in BasicFoods: {', '.join(x['ingredient'] for x in data['missingBasicFoods'])})")
        return 0
    if args.check_dishes:
        return check_dishes()

    source, table = load_table()
    print(f"Quelle: {source} ({len(table)} Zutaten)")
    problems = 0
    count = 0
    for path in FILES:
        text = path.read_text(encoding="utf-8")
        out = []
        last = 0
        for m, ings in dishes(text):
            count += 1
            lean = m.group("lean") is not None
            total, missing = compute(ings, table)
            if missing:
                problems += 1
                print(f"FEHLT {m.group('id')}: {', '.join(missing)} nicht in Ingredients.json")
                continue
            new = {f: rounded(total[f], step(f, lean)) for f in FIELDS}
            old = {f: float(m.group(f)) for f in FIELDS}
            changed = any(old[f] != new[f] for f in FIELDS)
            if changed:
                problems += 1
            if args.table or changed:
                parts = " ".join(f"{f} {fmt(old[f])}->{new[f]}" for f in FIELDS)
                print(f"{'ALT ' if changed else 'OK  '}{m.group('id'):20} {parts}")
            if args.write and changed:
                head = (f'PlanDish(id: "{m.group("id")}", slot: .{m.group("slot")}, kcal: {new["kcal"]}, '
                        f'protein: {new["protein"]}, carbs: {new["carbs"]}, fat: {new["fat"]}, ingredients: [')
                start = m.start()
                head_end = text.index("ingredients: [", start) + len("ingredients: [")
                out.append(text[last:start])
                out.append(head)
                last = head_end
        if args.write:
            out.append(text[last:])
            path.write_text("".join(out), encoding="utf-8")
    print(f"{count} Gerichte geprüft, {problems} mit Abweichung oder fehlender Zutat")
    if args.write:
        print("Geschrieben.")
        return 0
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
