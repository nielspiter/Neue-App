import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, finalizeMeal } from "../src/recipes/gainplate.ts";

test("gainplate: finalize rechnet kcal aus Nährwerten und bildet die Summe", () => {
  const out = finalizeMeal({
    is_food: true,
    items: [
      { name: "Spaghetti", grams: 248, kcal: 380, protein_g: 13.6, carbs_g: 77.2, fat_g: 2.1 },
      { name: "Parmesan", grams: 14, kcal: 70, protein_g: 5, carbs_g: 0.4, fat_g: 4 },
    ],
    total: { kcal: 999, protein_g: 0, carbs_g: 0, fat_g: 0 },
    gain_tip: "x",
  }) as any;
  assert.equal(out.items[0].grams, 250);
  assert.equal(out.items[0].kcal, 380); // 4*14 + 4*77 + 9*2 = 382 → 380
  assert.equal(out.items[1].kcal, 55); // 4*5 + 0 + 9*4 = 56 → 55
  assert.equal(out.total.kcal, 435);
  assert.equal(out.total.protein_g, 19);
});

test("gainplate: Alkohol behält die kcal der KI", () => {
  const out = finalizeMeal({ is_food: true, items: [{ name: "Bier", grams: 500, kcal: 213, protein_g: 2, carbs_g: 16, fat_g: 0 }], total: {} }) as any;
  assert.equal(out.items[0].kcal, 215);
});

test("gainplate: kein Essen ergibt null und keinen Tipp", () => {
  const out = finalizeMeal({ is_food: false, items: [{ name: "a", grams: 1, kcal: 1, protein_g: 0, carbs_g: 0, fat_g: 0 }], total: { kcal: 35 }, gain_tip: "Iss mehr" }) as any;
  assert.deepEqual(out.items, []);
  assert.equal(out.total.kcal, 0);
  assert.equal(out.gain_tip, "");
  assert.ok(recipe.allowsTextOnly);
});

test("gainplate: Anweisung zählt kleine Portionen nach Stücken und kennzeichnet Rohes", () => {
  const text = recipe.system("de");
  assert.match(text, /do not scale a small plate/);
  assert.match(text, /Count the visible pieces/);
  assert.match(text, /not a prepared meal, confidence is never "high"/);
  assert.match(text, /amount is hard to judge/);
  assert.match(text, /Food displays, shop windows/);
  assert.match(text, /"medium" is the normal case/);
});

test("gainplate: Schema hat Alltagsmenge je Posten und die eine Rückfrage", () => {
  const schema = recipe.schema as any;
  assert.deepEqual(schema.properties.main_uncertainty.enum, ["portion", "fat", "none"]);
  assert.ok(schema.required.includes("main_uncertainty"));
  assert.equal(schema.properties.items.items.properties.household_measure.type, "string");
  assert.ok(schema.properties.items.items.required.includes("household_measure"));
  // Bestehende Felder bleiben, ältere App-Fassungen lesen die Antwort weiter.
  for (const key of ["is_food", "meal_name", "items", "total", "confidence", "hidden_fat", "mixed_dish"]) {
    assert.ok(schema.required.includes(key), key);
  }
  const text = recipe.system("de");
  assert.match(text, /main_uncertainty: the ONE thing/);
  assert.match(text, /Most ordinary plates are "none"/);
  assert.match(text, /household_measure \(every item\)/);
  assert.match(text, /when main_uncertainty is "fat", do not add a guess for hidden fat/);
});

test("gainplate: finalize ordnet die Rückfrage ein", () => {
  const high = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "Gabel", main_uncertainty: "portion", items: [{ name: "Apfel", grams: 150, protein_g: 0, carbs_g: 20, fat_g: 0 }], total: {} }) as any;
  assert.equal(high.main_uncertainty, "none");
  assert.equal(high.items[0].household_measure, "");
  const odd = finalizeMeal({ is_food: true, confidence: "medium", main_uncertainty: "sauce", items: [], total: {} }) as any;
  assert.equal("main_uncertainty" in odd, false);
  const kept = finalizeMeal({ is_food: true, confidence: "medium", main_uncertainty: "portion", items: [{ name: "Reis", grams: 180, household_measure: "ca. 1 Tasse gekocht", protein_g: 4, carbs_g: 50, fat_g: 0 }], total: {} }) as any;
  assert.equal(kept.main_uncertainty, "portion");
  assert.equal(kept.items[0].household_measure, "ca. 1 Tasse gekocht");
  const none = finalizeMeal({ is_food: false, main_uncertainty: "fat", items: [], total: {} }) as any;
  assert.equal(none.main_uncertainty, "none");
});

test("gainplate: Größenbezug benennen, ohne Bezug nie hoch", () => {
  const schema = recipe.schema as any;
  assert.equal(schema.properties.size_anchor.type, "string");
  assert.ok(schema.required.includes("size_anchor"));
  const text = recipe.system("en");
  assert.match(text, /Size reference: judge the amount against a reference of known size/);
  assert.match(text, /if there is none, size_anchor is an empty string and confidence is never "high"/);
  const noAnchor = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "  ", main_uncertainty: "none", items: [], total: {} }) as any;
  assert.equal(noAnchor.confidence, "medium");
  assert.equal(noAnchor.size_anchor, "");
  const missing = finalizeMeal({ is_food: true, confidence: "high", items: [], total: {} }) as any;
  assert.equal(missing.confidence, "medium");
  const anchored = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "Gabel neben dem Teller", main_uncertainty: "fat", items: [], total: {} }) as any;
  assert.equal(anchored.confidence, "high");
  assert.equal(anchored.main_uncertainty, "none");
  assert.equal(anchored.size_anchor, "Gabel neben dem Teller");
});

test("gainplate: kleine Mengen werden ausdrücklich gezählt", () => {
  const text = recipe.system("de");
  assert.match(text, /Small amounts \(snacks, single pieces, a small bowl/);
  assert.match(text, /write that count in household_measure/);
  assert.match(text, /Do not round a small amount up to a standard serving/);
  assert.equal(recipe.version, "5");
});

test("gainplate: weitere Foto-Arten (Speisekarte, Packungen, Rezept) über scan_kind", () => {
  const menu = recipe.userText({ scan_kind: "menu" }, "de");
  assert.match(menu, /Scan kind: menu/);
  assert.match(menu, /only suggestions/);
  const products = recipe.userText({ scan_kind: "products" }, "de");
  assert.match(products, /each distinct product as its own item/);
  const text = recipe.userText({ scan_kind: "recipe", input: "text", description: "Chili für 4" }, "de");
  assert.match(text, /WHOLE recipe/);
  assert.match(text, /No photo is attached/);
  assert.match(text, /Chili für 4/);
  // Ohne Art bleibt der Teller wie bisher.
  assert.match(recipe.userText({}, "de"), /^Estimate this meal\./);
  assert.match(recipe.userText({ scan_kind: "unbekannt" }, "de"), /^Estimate this meal\./);
  assert.match(recipe.system("de"), /follow the rules for that scan kind/);
  const schema = recipe.schema as any;
  assert.ok(schema.required.includes("servings"));
});

test("gainplate: Portionen nur beim Rezept, begrenzt auf 1 bis 20", () => {
  const item = { name: "Reis", grams: 300, kcal: 0, protein_g: 7, carbs_g: 80, fat_g: 1 };
  const plate = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, servings: 4 }, {}) as any;
  assert.equal(plate.servings, 1);
  const recipeOut = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, servings: 4.4 }, { scan_kind: "recipe" }) as any;
  assert.equal(recipeOut.servings, 4);
  const big = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, servings: 80 }, { scan_kind: "recipe" }) as any;
  assert.equal(big.servings, 20);
  const none = finalizeMeal({ is_food: true, items: [{ ...item }], total: {} }, { scan_kind: "recipe" }) as any;
  assert.equal(none.servings, 1);
  const menu = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, confidence: "high", size_anchor: "Teller" }, { scan_kind: "menu" }) as any;
  assert.equal(menu.confidence, "medium");
});
