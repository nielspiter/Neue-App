import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/halal-frage.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

test("halal-frage: ohne Foto erlaubt, Antwortfeld vorhanden, im Verzeichnis", () => {
  assert.equal(recipe.allowsTextOnly, true);
  const props = (recipe.schema as { properties: Record<string, unknown> }).properties;
  assert.ok(props.answer);
  assert.deepEqual((props.needs as { enum: string[] }).enum, ["none", "maker", "photo"]);
  assert.equal(recipes["halal-frage"], recipe);
});

test("halal-frage: Nutzertext nennt nie eine Ernährungsweise", () => {
  const text = recipe.userText({ region: "DE", diets: "halal", strictness: "strict" }, "de").toLowerCase();
  assert.ok(text.includes("de"));
  for (const word of ["halal", "kosher", "koscher", "vegan", "vegetarian", "strict"]) assert.ok(!text.includes(word), word);
});

test("halal-frage: Anweisung verbietet religiöses Urteil", () => {
  const system = recipe.system("de");
  assert.match(system, /Never give a religious ruling/);
  assert.match(system, /do NOT know which diet/);
});
