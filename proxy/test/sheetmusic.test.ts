import { test } from "node:test";
import assert from "node:assert/strict";
import { BAR_FLOWS, recipe, TEMPO_UNITS } from "../src/recipes/sheetmusic.ts";

const schema = recipe.schema as any;

test("sheetmusic: tempo_unit is a required enum with the note values the app knows", () => {
  assert.deepEqual(schema.properties.tempo_unit.enum, [...TEMPO_UNITS]);
  assert.ok(schema.required.includes("tempo_unit"));
  // Namen wie `TempoUnit` in Apps/Notenpult/Sources/Models.swift.
  assert.deepEqual(TEMPO_UNITS.filter((u) => u !== "unknown"), ["eighth", "quarter", "dotted_quarter", "half", "dotted_half"]);
});

test("sheetmusic: bar_flow says whether the printed bars are played once and in order", () => {
  assert.deepEqual(schema.properties.bar_flow.enum, [...BAR_FLOWS]);
  assert.ok(schema.required.includes("bar_flow"));
  // Werte wie `SheetMusicAnalysis.isStraight` in Apps/Notenpult/Sources/Models.swift.
  assert.deepEqual([...BAR_FLOWS], ["straight", "not_straight", "unknown"]);
  const text = recipe.system("de");
  for (const word of ["repeat sign", "volta", "D.C.", "D.S.", "Coda", "pickup", "change of time signature", "multi-bar rest"]) {
    assert.ok(text.includes(word), word);
  }
});

test("sheetmusic: fields read by earlier app versions are all still there with the same type", () => {
  const types = Object.fromEntries(Object.entries(schema.properties).map(([k, v]: [string, any]) => [k, v.type]));
  for (const key of ["title", "composer", "instrument", "key", "time_signature", "tempo_marking", "first_step", "missing_photo", "note", "answer"]) {
    assert.equal(types[key], "string", key);
  }
  for (const key of ["tempo_bpm", "total_bars", "pages_seen"]) assert.equal(types[key], "integer", key);
  assert.deepEqual(
    Object.keys(schema.properties.sections.items.properties),
    ["from_bar", "to_bar", "label", "difficulty", "start_bpm", "tip", "page", "y_top", "y_bottom"],
  );
});

test("sheetmusic: prompt explains the note value and forbids converting a printed number", () => {
  const text = recipe.system("de");
  assert.match(text, /tempo_unit/);
  assert.match(text, /dotted_quarter" in 6\/8/);
  assert.match(text, /Never convert a printed number/);
  assert.match(recipe.system("fr"), /French/);
});

test("sheetmusic: instrument, level and the user's sentence reach the prompt", () => {
  const text = recipe.userText({ instrument: "violin", level: "beginner", description: "Vorspiel am 20. März" }, "de");
  assert.match(text, /violin/);
  assert.match(text, /beginner/);
  assert.match(text, /20\. März/);
});
