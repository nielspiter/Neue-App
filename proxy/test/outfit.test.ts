import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/outfit.ts";

test("outfit: piece mode and wardrobe reach the model", () => {
  const text = recipe.userText({ mode: "piece", wardrobe: "Navy blazer, white sneakers", occasion: "work" }, "de");
  assert.match(text, /Mode: piece/);
  assert.match(text, /Navy blazer, white sneakers/);
  assert.match(text, /Occasion: work/);
});

test("outfit: defaults to outfit mode and forbids body comments", () => {
  assert.match(recipe.userText({}, "en"), /Mode: outfit/);
  assert.match(recipe.system("de"), /Never comment on the person's body/);
  assert.match(recipe.system("de"), /German/);
});

test("outfit: user corrections reach the model and win over the photo", () => {
  const text = recipe.userText({ corrections: "Piece 1 is: Jeans, bottom, dark blue" }, "en");
  assert.match(text, /My corrections .*Piece 1 is: Jeans/);
  assert.match(recipe.system("en"), /trust them over what you see/);
});

test("outfit: buy mode asks for a check against the wardrobe, never an order to buy", () => {
  const text = recipe.userText({ mode: "buy", wardrobe: "Black jeans, white sneakers" }, "de");
  assert.match(text, /Mode: buy/);
  assert.match(text, /Black jeans, white sneakers/);
  assert.match(recipe.system("de"), /buy_check: only in mode "buy"/);
  assert.match(recipe.system("de"), /the user decides/);
});

test("outfit: follow-up questions reach the model with the earlier result", () => {
  const text = recipe.userText({ question: "Was statt der Sneaker?", previous: "Ruhig und stimmig" }, "de");
  assert.match(text, /follow-up question: "Was statt der Sneaker\?"/);
  assert.match(text, /earlier result for this photo: Ruhig und stimmig/);
  assert.match(recipe.system("de"), /answer: only if the user asks a follow-up question/);
});

test("outfit: every app language reaches the model by name", () => {
  const names = { de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish" };
  for (const [code, name] of Object.entries(names)) assert.match(recipe.system(code), new RegExp(name));
});
