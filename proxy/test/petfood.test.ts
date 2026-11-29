import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/petfood.ts";
import { cleanContext } from "../src/index.ts";

test("petfood: species, weight and 'already ate' reach the prompt", () => {
  const text = recipe.userText(cleanContext({ species: "cat", weight_kg: "4", ate_already: "yes" }), "de");
  assert.match(text, /Species: cat/);
  assert.match(text, /4 kg/);
  assert.match(text, /already have eaten/);
});

test("petfood: rules forbid doses and home remedies", () => {
  const system = recipe.system("de");
  assert.match(system, /never give\s+medication/);
  assert.match(system, /inducing vomiting/);
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.verdict.enum, ["fine", "caution", "dangerous", "unclear"]);
});
