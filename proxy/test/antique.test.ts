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

test("antique: protected species, weapons and banned symbols are flagged, without selling advice or legal claims", () => {
  const schema = recipe.schema as any;
  assert.deepEqual(schema.properties.clarify_before_sale.items.enum, ["protected_species", "weapon", "banned_symbol", "cultural_property"]);
  assert.ok(schema.required.includes("clarify_before_sale"));
  const text = recipe.system("de");
  assert.match(text, /Never state or imply that owning or selling it is allowed or forbidden/);
  assert.match(text, /ask the responsible authority before any sale/);
  assert.match(text, /crocodile or snake leather/);
  assert.match(text, /possible excavation finds/);
  assert.match(text, /set selling\.best_channel to "keep"/);
  assert.match(text, /including answer/);
  assert.match(text, /on every try: 1, 2, 3, 5, 10,/);
});
