import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, SOURCES, SEAL_KINDS } from "../src/recipes/halal.ts";
import { cleanContext } from "../src/index.ts";

test("halal: only the region reaches the prompt, never the personal profile", () => {
  const ctx = cleanContext({ region: "DE" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /Region of the user: DE/);
  assert.doesNotMatch(text, /follows/);
});

test("halal: schema lists all sources and seal kinds the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.ingredients.items.properties.source.enum, [...SOURCES]);
  assert.deepEqual(props.seals.items.properties.kind.enum, [...SEAL_KINDS]);
  assert.deepEqual(props.readable.enum, ["full", "partial", "unreadable"]);
});

test("halal: the AI never gives a religious verdict", () => {
  const system = recipe.system("de");
  assert.match(system, /never to judge/);
  assert.match(system, /Never write that a product "is halal"/);
  assert.match(system, /German/);
  assert.match(recipe.system("en"), /English/);
});
