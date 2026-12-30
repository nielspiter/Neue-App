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

test("keto: only erythritol is subtracted in full, all other sugar alcohols by half", () => {
  // Zuckerfreie Schokolade, 50 g: 26 g Kohlenhydrate, davon 23 g Maltit. Bis Fassung 2 waren das 3 g, richtig sind 14,5 g.
  assert.equal(labelNetCarbs("available", { carbs: 26, sugarAlcohols: 23 }), 14.5);
  // Erythrit-Riegel: ganz abgezogen.
  assert.equal(labelNetCarbs("available", { carbs: 22, sugarAlcohols: 19, erythritol: 19 }), 3);
  // Gemischt: 10 g Erythrit ganz, 8 g Maltit halb.
  assert.equal(labelNetCarbs("available", { carbs: 20, sugarAlcohols: 18, erythritol: 10 }), 6);
  // Nur „Polyole“ ohne Namen: halb, nie voll.
  assert.equal(labelNetCarbs("available", { carbs: 12, fiber: 8, sugarAlcohols: 5 }), 9.5);
  assert.equal(labelNetCarbs("total", { carbs: 12, fiber: 8, sugarAlcohols: 5 }), 1.5);
  assert.equal(labelNetCarbs("total", { carbs: 12, fiber: 12, sugarAlcohols: 5 }), 0);
  // Mehr Erythrit als Polyole gemeldet: nicht doppelt.
  assert.equal(labelNetCarbs("available", { carbs: 20, sugarAlcohols: 0, erythritol: 10 }), 10);
});

test("keto: allulose is subtracted only from the US total", () => {
  assert.equal(labelNetCarbs("total", { carbs: 20, fiber: 5, allulose: 10 }), 5);
  assert.equal(labelNetCarbs("available", { carbs: 20, fiber: 5, allulose: 10 }), 20);
});

test("keto: the rule reaches the result, item and total", () => {
  const out = recipe.finalize!(label("available", { label: "read", label_carbs_g: 26, label_sugar_alcohols_g: 23, sugar_alcohol_name: "Maltit" }), {}) as any;
  assert.equal(out.items[0].net_carbs_g, 14.5);
  assert.equal(out.total.net_carbs_g, 14.5);
  assert.equal(out.from_label, true);
});

test("keto: a hidden number is never called read", () => {
  const hidden = recipe.finalize!(label("available", { label: "unreadable", net_carbs_g: 3 }), {}) as any;
  assert.equal(hidden.items[0].label, "unreadable");
  assert.equal(hidden.from_label, false);
  // „read“ ohne abgelesenen Wert, aber mit geschätzten Kohlenhydraten.
  const claimed = recipe.finalize!(label("available", { label: "read", net_carbs_g: 3 }), {}) as any;
  assert.equal(claimed.items[0].label, "unreadable");
  assert.equal(claimed.from_label, false);
  // Echte Null bleibt gelesen (Olivenöl).
  const zero = recipe.finalize!(label("available", { label: "read", net_carbs_g: 0 }), {}) as any;
  assert.equal(zero.items[0].label, "read");
  assert.equal(zero.from_label, true);
});

test("keto: plate and package in one photo stay apart", () => {
  const meal = label("available", { label: "read", label_carbs_g: 9 });
  meal.items.push({ ...meal.items[0], name: "Salat", label: "none", label_carbs_g: 0, net_carbs_g: 4 } as (typeof meal.items)[number]);
  const out = recipe.finalize!(meal, {}) as any;
  assert.equal(out.from_label, false);
  assert.equal(out.items[0].net_carbs_g, 9);
  assert.equal(out.total.net_carbs_g, 13);
});

test("keto: unclear label counts as EU label, never as the lower value", () => {
  const out = recipe.finalize!(label("none", { label_carbs_g: 9 }), {}) as any;
  assert.equal(out.items[0].net_carbs_g, 9);
  assert.equal(out.label_kind, "available");
});

test("keto: estimates from a photo stay as the model gave them", () => {
  const meal = { ...label("none", { label: "none", label_carbs_g: 9 }), from_label: false };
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
  for (const field of ["label", "portion_from", "label_erythritol_g", "label_allulose_g"]) assert.ok(props.items.items.required.includes(field), field);
  assert.match(system, /only an ingredient list/);
  assert.match(system, /per serving/);
  assert.doesNotMatch(system, /such as erythritol count as 0/);
  assert.match(system, /fasting, extreme restriction or skipping meals/);
});

test("keto: answers come in all eight languages", () => {
  const names = { de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish" };
  for (const [code, name] of Object.entries(names)) assert.match(recipe.system(code), new RegExp(`in ${name}`), code);
});

test("keto: without a limit neither budget nor style reach the prompt", () => {
  const text = recipe.userText({ avoid: "nuts" }, "de");
  assert.doesNotMatch(text, /budget|keto\./);
  assert.match(text, /nuts/);
});
