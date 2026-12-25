import { test } from "node:test";
import assert from "node:assert/strict";
import { labelNetCarbs, recipe } from "../src/recipes/keto.ts";

const label = (kind: string, item: Record<string, unknown>) => ({
  is_food: true, meal_name: "Riegel", from_label: true, label_kind: kind,
  items: [{ name: "Riegel", grams: 50, net_carbs_g: 1, fiber_g: 8, protein_g: 10, fat_g: 9, kcal: 160, label_carbs_g: 0, label_sugar_alcohols_g: 0, ...item }],
  total: { net_carbs_g: 1, fiber_g: 8, protein_g: 10, fat_g: 9, kcal: 160 },
});

test("keto: EU label already excludes fiber, nothing is subtracted", () => {
  // Fehler bis Fassung 1: 9 g Kohlenhydrate minus 8 g Ballaststoffe = 1 g, richtig sind 9 g.
  const out = recipe.finalize!(label("available", { label_carbs_g: 9 }), {}) as any;
  assert.equal(out.items[0].net_carbs_g, 9);
  assert.equal(out.total.net_carbs_g, 9);
  assert.equal(out.total.protein_g, 10);
});

test("keto: US label includes fiber, fiber is subtracted", () => {
  const out = recipe.finalize!(label("total", { label_carbs_g: 17 }), {}) as any;
  assert.equal(out.items[0].net_carbs_g, 9);
  assert.equal(out.total.net_carbs_g, 9);
});

test("keto: sugar alcohols are subtracted on both kinds, never below zero", () => {
  assert.equal(labelNetCarbs("available", 12, 8, 5), 7);
  assert.equal(labelNetCarbs("total", 12, 8, 5), 0);
});

test("keto: unclear label counts as EU label, never as the lower value", () => {
  const out = recipe.finalize!(label("none", { label_carbs_g: 9 }), {}) as any;
  assert.equal(out.items[0].net_carbs_g, 9);
  assert.equal(out.label_kind, "available");
});

test("keto: estimates from a photo stay as the model gave them", () => {
  const meal = { ...label("none", { label_carbs_g: 9 }), from_label: false };
  assert.deepEqual(recipe.finalize!(meal, {}), meal);
  const noValue = recipe.finalize!(label("available", {}), {}) as any;
  assert.equal(noValue.items[0].net_carbs_g, 1);
  assert.equal(recipe.finalize!(null, {}), null);
});

test("keto: prompt explains both labels, schema carries the short swap names", () => {
  const system = recipe.system("de");
  assert.match(system, /already EXCLUDE fiber/);
  assert.match(system, /INCLUDES fiber/);
  assert.doesNotMatch(system, /total carbs minus fiber/);
  assert.match(system, /medication, insulin/);
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.label_kind.enum, ["none", "available", "total"]);
  assert.ok(props.swaps.items.required.includes("swap_short"));
});
