import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/fridge.ts";

test("fridge: Mengen je genutzter Zutat im Schema und in der Anweisung", () => {
  const schema = recipe.schema as any;
  const item = schema.properties.recipes.items;
  assert.equal(item.properties.uses_amounts.type, "array");
  // Strenges Schema: Jedes Feld muss Pflicht sein, sonst lehnt der KI-Dienst es ab.
  assert.deepEqual([...item.required].sort(), Object.keys(item.properties).sort());
  const system = recipe.system("de");
  assert.match(system, /uses_amounts/);
  assert.match(system, /Name the quantity in the step/);
  assert.match(system, /Respect the user's diet and allergies strictly/);
});
