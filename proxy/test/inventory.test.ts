import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, CATEGORIES, ROOMS, SHAPES } from "../src/recipes/inventory.ts";
import { cleanContext } from "../src/index.ts";

test("inventory: context from the app survives cleaning and reaches the prompt", () => {
  const ctx = cleanContext({ room: "living room", price_class: "mid-range", known_items: "Sofa, TV", region: "DE" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /living room/);
  assert.match(text, /mid-range/);
  assert.match(text, /Sofa, TV/);
  assert.match(text, /DE/);
});

test("inventory: schema lists the rooms and categories the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.room_guess.enum, [...ROOMS]);
  assert.deepEqual(props.items.items.properties.category.enum, [...CATEGORIES]);
  assert.match(recipe.system("de"), /Neuwert/);
  assert.match(recipe.system("de"), /Never guess a brand/);
  assert.match(recipe.system("en"), /English/);
  assert.match(recipe.system("de"), /Never list people/);
});

test("inventory: every item carries its place in the first photo", () => {
  const item = (recipe.schema as any).properties.items.items;
  for (const key of ["spot_x", "spot_y"]) {
    assert.equal(item.properties[key].type, "integer");
    assert.ok(item.required.includes(key));
  }
  assert.match(recipe.system("de"), /FIRST photo, as whole numbers from 0 to 1000/);
  assert.match(recipe.system("de"), /Both -1/);
});

test("inventory: every item names a picture for the model of the home", () => {
  const item = (recipe.schema as any).properties.items.items;
  assert.deepEqual(item.properties.shape.enum, [...SHAPES]);
  assert.ok(item.required.includes("shape"));
  const prompt = recipe.system("de");
  for (const shape of SHAPES) assert.ok(prompt.includes(`"${shape}"`), shape);
  assert.match(prompt, /never force a wrong one/);
});
