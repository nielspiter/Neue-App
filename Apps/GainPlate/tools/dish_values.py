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
"""
import argparse
import json
import re
import sys
from pathlib import Path

APP = Path(__file__).resolve().parent.parent
INGREDIENTS = APP / "Resources" / "Ingredients.json"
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


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--write", action="store_true", help="Zahlen in den Swift-Dateien neu schreiben")
    parser.add_argument("--table", action="store_true", help="alle Gerichte zeigen")
    args = parser.parse_args()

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
