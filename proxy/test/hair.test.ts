import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/hair.ts";

const props = (recipe.schema as any).properties;

test("hair: Aufnahmebedingungen werden immer beurteilt, auch beim ersten Foto", () => {
  assert.deepEqual(props.capture.enum, ["good", "partly", "poor"]);
  // Gleiche Werte wie CaptureIssue in Apps/Haarbild/Sources/Models.swift.
  assert.deepEqual(props.capture_issues.items.enum, ["wet", "styled", "covered", "uneven_light", "harsh_light", "dark", "blurry", "angle", "distance"]);
  assert.ok((recipe.schema as any).required.includes("capture") && (recipe.schema as any).required.includes("capture_issues"));
  const first = recipe.userText({ photos: "hairline" }, "de");
  assert.doesNotMatch(first, /earlier check/);
  assert.match(recipe.system("de"), /capture: always judge[^\n]*also when has_previous is not given/);
});

test("hair: eingetippte Beschwerden führen zur Praxis, ohne Mittel zu nennen", () => {
  const line = recipe.system("de").split("\n").find((l) => l.includes("Set see_doctor=true")) ?? "";
  for (const word of ["pain", "burning", "strong itching", "scars", "sudden", "round", "in their own words"]) assert.ok(line.includes(word), word);
  assert.match(recipe.system("de"), /Never name or recommend medicines/);
});

test("hair: Stufe immer als Spanne, nur mit Ansatz keine hohe Stufe", () => {
  assert.match(recipe.system("en"), /stage_high = stage_low \+ 1/);
  assert.match(recipe.system("en"), /only the hairline is visible, never go above Norwood 3/);
});
