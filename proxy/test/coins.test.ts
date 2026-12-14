import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/coins.ts";

test("coins recipe: id matches the app's recipe id and asks for obverse and reverse", () => {
  assert.equal(recipe.id, "coins");
  const system = recipe.system("de");
  assert.match(system, /obverse/);
  assert.match(system, /reverse/);
  assert.match(system, /never compute a melt value in money/i);
  assert.match(system, /Never claim a coin is genuine/);
});

test("coins recipe: user text names the market currency and the collector's note", () => {
  const text = recipe.userText({ region: "DE", description: "aus Opas Dose" } as never, "de");
  assert.match(text, /EUR/);
  assert.match(text, /aus Opas Dose/);
});
