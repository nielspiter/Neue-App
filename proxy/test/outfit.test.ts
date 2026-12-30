import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, WARDROBE_KEYS } from "../src/recipes/outfit.ts";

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

test("outfit: the user's own sentence wins over the chosen occasion and comes back for later checks", () => {
  const text = recipe.userText({ occasion: "casual", description: "Hochzeit im Garten" }, "de");
  assert.match(text, /my own sentence below wins/);
  assert.match(text, /I add: "Hochzeit im Garten"/);
  assert.match(recipe.system("de"), /own added sentence comes first/);
  assert.deepEqual(recipe.finalize!({ is_clothing: true }, { description: "Hochzeit im Garten" }), { is_clothing: true, user_sentence: "Hochzeit im Garten" });
  assert.deepEqual(recipe.finalize!({ is_clothing: true }, {}), { is_clothing: true });
});

test("outfit: the note arrives as its own field, even with three corrected pieces", () => {
  const text = recipe.userText({ corrections: "Piece 1 is: A; Piece 2 is: B; Piece 3 is: C", note: "Es ist für eine Hochzeit" }, "de");
  assert.match(text, /My corrections .*Piece 3 is: C/);
  assert.match(text, /"Es ist für eine Hochzeit"/);
});

test("outfit: a long closet arrives in several fields as one list", () => {
  const text = recipe.userText({ wardrobe: "Jeans, Hemd", wardrobe_b: "Hellblaues Hemd", wardrobe_c: "Mantel" }, "de");
  assert.match(text, /My wardrobe \(combine only with these\): Jeans, Hemd, Hellblaues Hemd, Mantel\./);
  for (const key of WARDROBE_KEYS) assert.match(key, /^[a-z_]{1,40}$/, "der Vermittler verwirft andere Schlüssel");
});

test("outfit: without a rating nothing judging gets through", () => {
  const raw = {
    rated: false, items: [{ name: "Gelbe Regenjacke" }], strengths: ["süß"], improvements: [{ tip: "x", swap_from: "", swap_to: "" }],
    pairings: [{ owned_piece: "x", idea: "y" }], answer: "Das steht dem Kind", rating: { verdict: "Gelbe Regenjacke", summary: "Toll", colors_why: "a", coherence_why: "b", occasion_why: "c" },
  };
  const out = recipe.finalize!(raw, {}) as typeof raw;
  assert.equal(out.items.length, 1);
  assert.deepEqual([out.strengths, out.improvements, out.pairings, out.answer], [[], [], [], ""]);
  assert.deepEqual([out.rating.summary, out.rating.colors_why, out.rating.coherence_why, out.rating.occasion_why], ["", "", "", ""]);
  assert.match(recipe.system("de"), /set rated to false/);
});

test("outfit: several people, children and questions about the body have clear rules in every language", () => {
  for (const code of ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]) {
    const system = recipe.system(code);
    assert.match(system, /only the clothes of one person/);
    assert.match(system, /ask in note for a photo with only one person/);
    assert.match(system, /child or teenager, do not rate the outfit/);
    assert.match(system, /Never state or guess an age/);
    assert.match(system, /look slimmer/);
    assert.match(system, /you only talk about clothes/);
  }
});

test("outfit: several people without a main subject are told apart from a photo without clothes", () => {
  const schema = recipe.schema as { properties: Record<string, unknown>; required: string[] };
  assert.ok(schema.properties.several_people);
  assert.ok(schema.required.includes("several_people"));
  assert.match(recipe.system("de"), /is_clothing false and several_people true/);
});

test("outfit: a follow-up question carries earlier corrections and notes", () => {
  const text = recipe.userText({ question: "Welche Schuhe?", corrections: "The piece you called Hemd is: Bluse, top, Weiß", note: "Es ist eine Hochzeit" }, "de");
  assert.match(text, /follow-up question: "Welche Schuhe\?"/);
  assert.match(text, /The piece you called Hemd is: Bluse/);
  assert.match(text, /"Es ist eine Hochzeit"/);
});
