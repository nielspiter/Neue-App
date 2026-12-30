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
  assert.equal(recipe.version, "7");
});

test("letter: kein geratenes Briefdatum, kein Schuldanerkenntnis, Kündigung mit Beratung", () => {
  const system = recipe.system("de");
  assert.match(system, /leave letter_date "" and never guess it/);
  assert.match(system, /never write anything that acknowledges the debt/);
  assert.match(system, /dismissal by an employer: level "lawyer", topic "labour"/);
});

test("letter: Warnzeichen verdrängen weder Frist noch Antwort, und eine unleserliche IBAN ist keines", () => {
  const system = recipe.system("de");
  assert.match(system, /If scam_signs is not empty, still report every deadline, step and remedy/);
  assert.match(system, /never agrees to pay/);
  assert.match(system, /wrong check digit is NOT a sign/);
  assert.match(system, /never list the same observation twice/);
  assert.doesNotMatch(system, /scam_signs is not empty: needed false/);
});

test("letter: schwarze Balken sind gewollt, nie Lücke, nie Betrugszeichen, und die App fragt bei Datum, Frist und Betrag", () => {
  const system = recipe.system("de");
  assert.deepEqual((recipe.schema as any).properties.covered.items.enum, ["letter_date", "deadline", "amount"]);
  assert.ok((recipe.schema as any).required.includes("covered"));
  assert.match(system, /These bars are intentional/);
  assert.match(system, /covered, not missing/);
  assert.match(system, /never list a bar or anything under it in scam_signs/);
  assert.match(system, /never treat a bar as a reason to call a deadline certain or uncertain/);
  assert.match(system, /never guess what is under it/);
  assert.match(system, /under a black bar is NOT missing/);
});

test("letter: umschriebene Kündigungen meldet die KI eigens, im Zweifel als möglich", () => {
  const system = recipe.system("de");
  assert.deepEqual((recipe.schema as any).properties.termination.enum, ["none", "possible", "yes"]);
  assert.match(system, /choose "possible" rather than "none" in doubt/);
});

test("letter: PIN, Rückruf und falsche Vorladung sind Warnzeichen, das Ende eines Zeitraums rechnet nur die App", () => {
  const system = recipe.system("de");
  for (const word of ["PIN", "password", "card details", "call back", "summons"]) assert.match(system, new RegExp(`"${word}"`));
  assert.match(system, /never calculate the end of a period yourself/);
  assert.doesNotMatch(system, /best estimate/);
});

test("letter: Kündigung vom Vermieter und ohne das Wort wird benannt", () => {
  const system = recipe.system("de");
  assert.match(system, /termination or eviction by a landlord: level "lawyer", topic "tenancy"/);
  assert.match(system, /when the letter avoids the word/);
});

test("letter: Ankündigung ist keine Kündigung, Zahl-QR kein Zeichen, schon Erhobenes kein Rechtsmittel", () => {
  const system = recipe.system("de");
  assert.match(system, /announcement \(German "Ankündigung"[^)]*\)[^.]*is NOT a termination/);
  assert.match(system, /payment QR code on an ordinary bill \(GiroCode, Swiss QR bill\)[^;]*is NOT a sign/);
  assert.match(system, /not an earlier sentence about a remedy that was already filed/);
});

test("letter: ein Link ist nie die Aufgabe und wird immer beim Namen genannt", () => {
  const system = recipe.system("de");
  assert.match(system, /Never make opening a link or scanning a code the task/);
  assert.match(system, /Never write "open the link" or "scan the QR code" as a step, in subject or in in_one_sentence/);
  assert.match(system, /If the printed web address is not the real page of the sender, always say so/);
  assert.match(system, /each of these sentences contains the literal word "link" or "QR code"/);
  assert.match(system, /list every link or QR code that asks to sign in/);
});
