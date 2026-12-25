import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/preiswacht.ts";

test("preiswacht: Schema passt zur App (TagReading)", () => {
  const props = Object.keys((recipe.schema as { properties: Record<string, unknown> }).properties).sort();
  assert.deepEqual(props, ["brand", "confidence", "currency", "is_offer", "note", "old_price", "price", "product", "shop", "url"]);
  assert.equal(recipe.id, "preiswacht");
});

test("preiswacht: Anweisung nennt Sprache und verbietet Raten", () => {
  const sys = recipe.system("de");
  assert.match(sys, /German/);
  assert.match(sys, /never guess/);
  assert.match(recipe.userText({ description: "Regal 3" }, "de"), /Regal 3/);
});
