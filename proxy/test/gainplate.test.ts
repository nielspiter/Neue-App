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
