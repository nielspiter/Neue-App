import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, RECEIPT_CATEGORIES } from "../src/recipes/receipt.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

test("receipt: im Verzeichnis, Pflichtfelder vorhanden", () => {
  assert.equal(recipes["receipt"], recipe);
  const props = (recipe.schema as { properties: Record<string, unknown> }).properties;
  for (const key of ["is_receipt", "merchant", "date", "total", "currency", "category", "items", "confidence"]) assert.ok(props[key], key);
  assert.deepEqual((props.category as { enum: string[] }).enum, [...RECEIPT_CATEGORIES]);
});

test("receipt: Anweisung verbietet erfundene Beträge und Daten", () => {
  const system = recipe.system("de");
  assert.match(system, /never guess an amount/);
  assert.match(system, /Never invent a date/);
});

test("receipt: Posten auf Wunsch weglassen", () => {
  assert.match(recipe.userText({ region: "DE", items: "no" }, "de"), /empty list/);
  assert.doesNotMatch(recipe.userText({ region: "DE" }, "de"), /empty list/);
});
