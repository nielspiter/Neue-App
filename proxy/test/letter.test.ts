import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/letter.ts";
import { cleanContext } from "../src/index.ts";

test("letter: Erklärsprache, Land und Tag aus der App erreichen den Nutzertext", () => {
  const ctx = cleanContext({ country: "AT", today: "2026-12-22", explain_language: "Polish" });
  const text = recipe.userText(ctx, "pl");
  assert.match(text, /living in Austria/);
  assert.match(text, /Today is 2026-12-22/);
  assert.match(text, /Explanation language: Polish/);
  assert.match(recipe.userText({ explain_language: "simple_german" }, "de"), /Leichte Sprache/);
});

test("letter: jede Frist hat Wortlaut, Zeitraum und kurze Handlung", () => {
  const props = (recipe.schema as any).properties;
  const fields = ["date", "kind", "description", "is_estimated", "basis", "period_amount", "period_unit", "quote", "action"];
  assert.deepEqual(Object.keys(props.deadline.properties), fields);
  assert.deepEqual(Object.keys(props.other_deadlines.items.properties), fields);
  assert.deepEqual(props.deadline.required, fields);
});

test("letter: keine Rechtsberatung, keine umschriebenen Zitate, keine Behauptung zur Fristwahrung", () => {
  const system = recipe.system("de");
  assert.match(system, /do NOT give individual legal advice/);
  assert.match(system, /Never paraphrase or reconstruct a quote/);
  assert.match(system, /do not claim that it is on time/);
  assert.doesNotMatch(system, /fristgerecht/);
});

test("letter: Rechtsmittel bleiben, was im Brief steht, und Klagen werden nie vorgeschrieben", () => {
  const system = recipe.system("de");
  for (const word of ["Klage", "Berufung", "Revision", "Vorlageantrag", "Rechtsvorschlag", "Rekurs"]) assert.match(system, new RegExp(word));
  assert.match(system, /Never replace one remedy with another/);
  assert.match(system, /never draft it: needed false/);
  assert.equal(recipe.version, "3");
});

test("letter: kein geratenes Briefdatum, kein Schuldanerkenntnis, Kündigung mit Beratung", () => {
  const system = recipe.system("de");
  assert.match(system, /leave letter_date "" and never guess it/);
  assert.match(system, /never write anything that acknowledges the debt/);
  assert.match(system, /dismissal by an employer: level "lawyer", topic "labour"/);
  assert.match(system, /If scam_signs is not empty: needed false/);
});
