#!/usr/bin/env python3
"""Prüft die Haushaltsmaße in BasicFoods.json und die zehn Grundlebensmittel für die Gerichte (F18) ohne USDA-Download.

Kleine, erfundene FDC-CSV-Dateien in `fixtures/` (gleicher Aufbau wie SR Legacy, Werte nur zum Testen).
Aus dem Repo-Wurzelordner:
    python3 -m unittest discover -s Apps/GainPlate/tools -p 'test_*.py'
"""
import contextlib
import io
import json
import pathlib
import sys
import tempfile
import unittest

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import basic_foods  # noqa: E402

FIXTURE = HERE / "fixtures" / "FoodData_Central_sr_legacy_food_csv_2018-04"

# Zutat des Wochenplans → FDC-Nummer (APP.md, „für später“, F18).
NEW_FOR_DISHES = {"beans": 174285, "cocoa": 169593, "nuts": 170585, "peas": 170016, "pesto": 171579,
                  "puddingrice": 168881, "quark": 172181, "spaetzle": 169731, "turkey": 171098, "wraps": 167535}


class PortionsFromFixture(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        out = pathlib.Path(cls.tmp.name)
        with contextlib.redirect_stdout(io.StringIO()):
            basic_foods.main(["--usda-dir", str(FIXTURE), "--out-dir", str(out), "--report", str(out / "r.md"),
                              "--allow-missing"])
        cls.foods = {f["id"]: f for f in json.loads((out / "BasicFoods.json").read_text())["foods"]}
        cls.ingredients = {i["id"]: i for i in json.loads((out / "Ingredients.json").read_text())["ingredients"]}
        cls.report = (out / "r.md").read_text()

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_tbsp_and_cup_get_german_labels_and_documented_grams(self):
        self.assertEqual(self.foods["oliveoil"]["portions"], [
            {"label": "EL", "en": "tbsp", "amount": 1, "grams": 13.5},
            {"label": "Tasse", "en": "cup", "amount": 1, "grams": 216.0},
            {"label": "TL", "en": "tsp", "amount": 1, "grams": 4.5},
        ])  # „fl oz“ weggelassen, „cup (8 fl oz)“ doppelt zu „cup“

    def test_unit_from_measure_unit_table_and_fractional_amount(self):
        self.assertEqual(self.foods["peasfrozen"]["portions"], [{"label": "Tasse", "en": "cup", "amount": 0.5,
                                                                 "grams": 67.0}])

    def test_food_without_portions_has_no_field(self):
        self.assertIn("banana", self.foods)
        self.assertNotIn("portions", self.foods["banana"])

    def test_new_basic_food_has_the_fdc_number_of_the_ingredient(self):
        self.assertEqual(self.foods["peasfrozen"]["fdcId"], self.ingredients["peas"]["fdcId"])
        self.assertEqual(self.foods["peasfrozen"]["fdcId"], NEW_FOR_DISHES["peas"])

    def test_report_counts_dropped_measures(self):
        self.assertIn("„fl oz“: 1", self.report)


class Labels(unittest.TestCase):
    def test_mapping_rule(self):
        cases = {"tbsp": "EL", "tsp": "TL", "cup": "Tasse", "glass": "Glas", "slice": "Scheibe",
                 "large (3-1/4\" dia)": "Stück, groß", "medium (7\" to 7-7/8\" long)": "Stück, mittel",
                 "cup, chopped": "Tasse, gehackt", "slice, large": "Scheibe, groß"}
        for text, label in cases.items():
            self.assertEqual(basic_foods.portion_label(text)[0], label, text)
        for text in ("fl oz", "oz", "NLEA serving", "serving 8 fl oz", "cup, sections", "package", ""):
            self.assertIsNone(basic_foods.portion_label(text), text)


class Selection(unittest.TestCase):
    def test_ten_new_basic_foods_reuse_the_ingredient_descriptions(self):
        sel = basic_foods.load_selection(HERE / "basic_foods_selection.py")
        ingredient = {r["id"]: r["usda"] for r in sel.INGREDIENTS}
        basic = {}
        for r in sel.BASIC:
            basic.setdefault(r["usda"], []).append(r["id"])
        for ing_id in NEW_FOR_DISHES:
            self.assertEqual(len(basic.get(ingredient[ing_id], [])), 1,
                             f"{ing_id}: genau ein Grundlebensmittel mit „{ingredient[ing_id]}“")
        ids = [r["id"] for r in sel.BASIC]
        self.assertEqual(len(ids), len(set(ids)))


if __name__ == "__main__":
    unittest.main()
