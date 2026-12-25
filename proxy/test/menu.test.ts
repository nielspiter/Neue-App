import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/menu.ts";
import { cleanContext } from "../src/index.ts";

test("menu: every top dish has a short name for the button and the plate", () => {
  const top = (recipe.schema as any).properties.top.items;
  assert.equal(top.properties.short_name.type, "string");
  assert.ok(top.required.includes("short_name"));
  assert.match(recipe.system("de"), /short_name: .*\n?.*at most 18 characters/);
});

test("menu: allergies reach the prompt and the staff question stays mandatory", () => {
  const text = recipe.userText(cleanContext({ goal: "lighter", restrictions: "tree nut allergy", allergies: "tree nut allergy" }), "de");
  assert.match(text, /Goal: lighter/);
  assert.match(text, /staff must be asked every time\): tree nut allergy/);
  const system = recipe.system("de");
  assert.match(system, /Never claim or imply that a dish is safe for an allergy/);
  const required = (recipe.schema as any).required;
  assert.ok(required.includes("allergy_question") && required.includes("allergy_question_translation"));
});
