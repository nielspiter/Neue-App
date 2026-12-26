import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/pregnancy.ts";
import { cleanContext } from "../src/index.ts";

test("pregnancy: answers in the language chosen in the app", () => {
  const text = recipe.userText(cleanContext({ week: "23+4 (trimester 2)", answer_language: "pl" }), "de");
  assert.match(text, /23\+4/);
  assert.match(text, /all text in Polish/);
  assert.match(recipe.system("nl"), /all text in Dutch/);
  assert.match(recipe.system("de"), /all text in German/);
});

test("pregnancy: short deciding question, never a promise", () => {
  const system = recipe.system("de");
  assert.match(system, /at most 8 words/);
  assert.match(system, /Never use the words "safe"/);
});
