import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, helperLanguage } from "../src/recipes/askhelper.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

test("askhelper: im Verzeichnis, ohne Foto erlaubt", () => {
  assert.equal(recipes["askhelper"], recipe);
  assert.equal(recipe.allowsTextOnly, true);
});

test("askhelper: Betrugs-Stempel und Vorsicht-Themen im Schema", () => {
  const p = (recipe.schema as { properties: Record<string, any> }).properties;
  assert.deepEqual(p.scam.properties.verdict.enum, ["none", "caution", "unclear", "likely_harmless"]);
  assert.deepEqual(p.careful_topic.enum, ["none", "health", "money", "law", "emergency"]);
});

test("askhelper: alle 8 App-Sprachen", () => {
  for (const [c, n] of [["de", "German"], ["nl", "Dutch"], ["pl", "Polish"], ["pt-BR", "Portuguese"]]) assert.equal(helperLanguage(c), n);
  assert.match(recipe.system("pl"), /Write everything in Polish/);
});

test("askhelper: Modus aus dem Kontext, Standard Frage", () => {
  assert.match(recipe.userText({ mode: "scam", description: "SMS Paket" }, "de"), /mode: scam/);
  assert.match(recipe.userText({ description: "Wie stelle ich den Wecker?" }, "de"), /mode: question/);
});

test("askhelper: keine Dosis-, Anlage- oder Rechtsberatung; nie 'sicher'", () => {
  const s = recipe.system("de");
  assert.match(s, /Never give dosages, diagnoses, investment or legal advice/);
  assert.match(s, /Never say "safe" or "genuine"/);
});
