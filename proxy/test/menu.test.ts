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

test("menu: dislikes reach the prompt, are strict for the main ingredient and reported back for the app", () => {
  const text = recipe.userText(cleanContext({ goal: "lighter", dislikes: "Pilze, Oliven" }), "de");
  assert.match(text, /Dislikes \(strict, never as main ingredient of a top dish\): Pilze, Oliven/);
  const top = (recipe.schema as any).properties.top.items;
  assert.equal(top.properties.main_dislikes.type, "array");
  assert.ok(top.required.includes("main_dislikes"));
  const system = recipe.system("de");
  assert.match(system, /never put a dish into "top" whose main or name-giving ingredient/);
  assert.match(system, /"clash" if .*restriction or allergy .* or its main ingredient is disliked/);
  assert.doesNotMatch(system, /exactly 3 dishes/, "three dishes must never force a dish that does not fit");
});

test("menu: a long list of allergies and dislikes is not cut off", () => {
  const all = Array.from({ length: 10 }, (_, i) => `Zutat ${i} ${"x".repeat(31)}`).join(", ");
  const context = cleanContext({ restrictions: all, allergies: all, dislikes: all });
  assert.equal(context.restrictions, all);
  assert.equal(context.allergies, all);
  assert.equal(context.dislikes, all);
});
