import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, wortfangLanguage, WORTFANG_LANGUAGES } from "../src/recipes/wortfang.ts";
import { cleanContext } from "../src/index.ts";

test("wortfang: Lern- und Muttersprache aus der App erreichen den Nutzertext", () => {
  const ctx = cleanContext({ target_language: "it", native_language: "de", level: "beginner", region: "DE" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /TARGET language \(to learn\): Italian/);
  assert.match(text, /NATIVE language .*: German/);
  assert.match(text, /beginner/);
});

test("wortfang: alle 8 Sprachen haben einen Namen, Unbekanntes fällt zurück", () => {
  for (const code of WORTFANG_LANGUAGES) assert.notEqual(wortfangLanguage(code, "en"), undefined);
  assert.equal(wortfangLanguage("pl", "en"), "Polish");
  assert.equal(wortfangLanguage("nl-BE", "en"), "Dutch");
  assert.equal(wortfangLanguage("xx", "it"), "Italian");
  assert.equal(wortfangLanguage(undefined, "en"), "English");
});

test("wortfang: Schema passt zur App (Felder je Wort, Stufe, Text-Zeilen)", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(Object.keys(props.items.items.properties),
    ["lemma", "article", "plural", "gender", "example", "example_translation", "translation", "confidence", "note",
      "x", "y", "w", "h", "alt_article", "alt_lemma", "alt_translation"]);
  assert.deepEqual(props.items.items.properties.x, { type: "number" });
  assert.deepEqual(props.items.items.properties.w, { type: "number" });
  assert.deepEqual(props.items.items.properties.gender.enum, ["m", "f", "n", ""]);
  assert.deepEqual(props.items.items.properties.confidence.enum, ["high", "medium", "low"]);
  assert.deepEqual(props.kind.enum, ["objects", "text", "unusable"]);
  assert.deepEqual(Object.keys(props.lines.items.properties), ["original", "translation"]);
  // Feste Anweisung hängt nicht von der Lernsprache ab (Zwischenspeicher je Rezept und iPhone-Sprache).
  assert.equal(recipe.system("de"), recipe.system("de"));
  assert.match(recipe.system("de"), /Polish has no articles/);
});
