import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/fuehrerschein.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

test("fuehrerschein: im Verzeichnis, Schema mit Zeichen-Nummer und Sicherheit", () => {
  assert.equal(recipes["fuehrerschein"], recipe);
  const props = (recipe.schema as { properties: Record<string, unknown> }).properties;
  assert.deepEqual((props.found as { enum: string[] }).enum, ["sign", "several", "none"]);
  const sign = (props.signs as { items: { properties: Record<string, unknown> } }).items.properties;
  assert.ok(sign.number && sign.meaning && sign.what_to_do);
  assert.deepEqual((sign.certainty as { enum: string[] }).enum, ["high", "medium", "low"]);
});

test("fuehrerschein: Anweisung verbietet erfundene Nummern und Personenangaben", () => {
  const system = recipe.system("de");
  assert.match(system, /Never invent a number/);
  assert.match(system, /Do not mention people, number plates/);
  assert.ok(recipe.userText({}, "de").includes("traffic sign"));
});
