import assert from "node:assert/strict";
import test from "node:test";
import { languageName } from "../src/recipes/types.ts";

test("Alle acht App-Sprachen werden der KI mit Namen genannt, nicht als Englisch", () => {
  const erwartet: Record<string, string> = {
    de: "German", en: "English", fr: "French", es: "Spanish",
    it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
  };
  for (const [code, name] of Object.entries(erwartet)) {
    assert.equal(languageName(code), name);
    assert.equal(languageName(`${code}-XX`), name);
  }
  assert.equal(languageName("xx"), "English");
});
