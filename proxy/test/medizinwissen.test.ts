import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, finalizeStudyCards } from "../src/recipes/medizinwissen.ts";

test("medizinwissen: Patientendaten führen zu keiner Karte", () => {
  const out = finalizeStudyCards({ is_study_material: true, refusal: "patient_data", cards: [{ front: "a", back: "b" }], questions: [{}] }) as any;
  assert.equal(out.is_study_material, false);
  assert.deepEqual([out.cards.length, out.questions.length], [0, 0]);
});

test("medizinwissen: Ergänzung ohne Vorlage ist immer zu prüfen", () => {
  const out = finalizeStudyCards({ is_study_material: true, refusal: "none", cards: [{ front: "FeNa?", back: "<1 %", source_photo: 2, from_material: false, certainty: "sure" }], questions: [] }) as any;
  assert.equal(out.cards[0].certainty, "check");
});

test("medizinwissen: Fragen brauchen genau 5 Antworten und gültige Lösung", () => {
  const ok = { options: ["a", "b", "c", "d", "e"], correct_index: 2, source_photo: 1, from_material: true, certainty: "sure", wrong_explanations: ["x"] };
  const out = finalizeStudyCards({ is_study_material: true, refusal: "none", cards: [], questions: [ok, { ...ok, correct_index: 7 }, { ...ok, options: ["a"] }] }) as any;
  assert.equal(out.questions.length, 1);
  assert.equal(out.questions[0].wrong_explanations.length, 5);
});

test("medizinwissen: fehlende Quelle wird markiert", () => {
  const out = finalizeStudyCards({ is_study_material: true, refusal: "none", cards: [{ front: "a", back: "b", certainty: "sure" }], questions: [] }) as any;
  assert.deepEqual([out.cards[0].source_photo, out.cards[0].certainty], [1, "check"]);
});

test("medizinwissen: Rezept-ID und Nachschritt", () => {
  assert.equal(recipe.id, "medizinwissen");
  assert.equal(typeof recipe.finalize, "function");
  assert.match(recipe.system("de"), /never a diagnosis/);
});

test("medizinwissen: Karten in der Sprache der Vorlage, Notiz kommt an, Fragen mit Zitat", () => {
  assert.match(recipe.system("de"), /language of the material/);
  const text = recipe.userText({ description: 'Physikum "Niere"', level: "medicine" }, "de");
  assert.match(text, /Physikum 'Niere'/);
  assert.match(text, /Level: medicine/);
  const schema = JSON.stringify((recipe.schema as any).properties.questions);
  assert.match(schema, /source_quote/);
});
