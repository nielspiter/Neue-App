import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/vegan.ts";
import { cleanContext } from "../src/index.ts";

const system = recipe.system("de");

test("vegan: animal additives, whey and lactose are named", () => {
  for (const word of ["E120", "E441", "E901", "E904", "whey", "lactose"]) assert.ok(system.includes(word), word);
});

test("vegan: B12 only from a label or the user, never by assumption", () => {
  assert.match(system, /b12_ug above 0 only if a printed label/);
  assert.match(system, /never because such products are often fortified/);
});

test("vegan: seaweed is marked per item and its iodine is not estimated", () => {
  const item = (recipe.schema as any).properties.items.items;
  assert.equal(item.properties.seaweed.type, "boolean");
  assert.ok(item.required.includes("seaweed"));
  assert.match(system, /iodine_ug 0 for them/);
  assert.match(system, /Algae oil is not seaweed/);
  assert.match(system, /Do not suggest seaweed as an iodine source/);
});

test("vegan: no allergy promise", () => {
  assert.match(system, /does not check allergies/);
});

test("vegan: answers in all eight languages of the app", () => {
  for (const [code, name] of [["de", "German"], ["en", "English"], ["fr", "French"], ["es", "Spanish"], ["it", "Italian"], ["pt", "Portuguese"], ["nl", "Dutch"], ["pl", "Polish"]]) {
    assert.ok(recipe.system(code).includes(name), code);
  }
});

test("vegan: without focus and supplements only the description reaches the prompt", () => {
  const text = recipe.userText(cleanContext({ description: "mit Hafermilch" }), "de");
  assert.match(text, /mit Hafermilch/);
  assert.doesNotMatch(text, /short of|already takes/);
});

test("vegan: older app versions still work", () => {
  const text = recipe.userText(cleanContext({ focus: "iodine", supplements: "b12" }), "de");
  assert.match(text, /short of: iodine/);
  assert.match(text, /already takes: b12/);
});
