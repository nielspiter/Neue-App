import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/repair.ts";
import { cleanContext } from "../src/index.ts";

test("repair: the two quick answers (scope, timing) survive cleaning and reach the prompt", () => {
  const ctx = cleanContext({
    housing: "rents the home (tenant)",
    scope: "several rooms or the whole home",
    timing: "needed immediately, also evenings or weekends (emergency service surcharge likely)",
    region: "DE",
  });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /several rooms/);
  assert.match(text, /emergency/);
  assert.match(text, /assumptions/);
});

test("repair: without quick answers nothing about scope or timing is added", () => {
  const text = recipe.userText(cleanContext({ region: "DE" }), "de");
  assert.doesNotMatch(text, /Size of the job|When it must be done/);
});
