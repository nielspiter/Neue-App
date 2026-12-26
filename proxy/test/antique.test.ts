import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/antique.ts";
import { languageName } from "../src/recipes/types.ts";

test("antique: damage spots and rarity are part of the schema and never invented", () => {
  const schema = recipe.schema as any;
  assert.deepEqual(Object.keys(schema.properties.damage_spots.items.properties), ["label", "x", "y"]);
  assert.deepEqual(schema.properties.rarity.enum, ["common", "uncommon", "rare", "unknown"]);
  assert.ok(schema.required.includes("damage_spots") && schema.required.includes("rarity"));
  const text = recipe.system("de");
  assert.match(text, /Never invent a position/);
  assert.match(text, /Use "unknown" whenever/);
});

test("antique: the stand price never reaches the prompt", () => {
  const text = recipe.userText({ flea_market: "yes", asking_price: "45", region: "DE" } as any, "de");
  assert.doesNotMatch(text, /45/);
});

test("answers in all eight app languages", () => {
  assert.deepEqual(["de", "en", "fr", "es", "it", "pt", "nl", "pl"].map(languageName),
    ["German", "English", "French", "Spanish", "Italian", "Portuguese", "Dutch", "Polish"]);
});
