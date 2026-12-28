import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/cards.ts";
import { recipe as coins } from "../src/recipes/coins.ts";

test("cards recipe: id matches the app's recipe id and asks for alternatives when unsure", () => {
  assert.equal(recipe.id, "cards");
  const system = recipe.system("de");
  assert.match(system, /"high" only if name, set and number are clearly readable/);
  assert.match(system, /alternatives: when identification_confidence is not "high"/);
  assert.match(system, /Never claim a card is genuine for certain/);
});

test("cards and coins recipes: no amounts of money in free texts", () => {
  assert.match(recipe.system("de"), /Never mention an amount of money in note, summary, flaws or authenticity/);
  assert.match(coins.system("de"), /Never mention an amount of money in note, condition texts or authenticity/);
});

test("cards recipe: user text names the market currency and the collector's note", () => {
  const text = recipe.userText({ region: "DE", description: "vom Flohmarkt" } as never, "de");
  assert.match(text, /EUR/);
  assert.match(text, /vom Flohmarkt/);
});
