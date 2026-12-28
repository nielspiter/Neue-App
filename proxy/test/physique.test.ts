import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, physiqueLanguage } from "../src/recipes/physique.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

test("physique: im Verzeichnis", () => {
  assert.equal(recipes["physique"], recipe);
});

test("physique: alle 8 App-Sprachen", () => {
  const names = { de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish" };
  for (const [code, name] of Object.entries(names)) {
    assert.ok(physiqueLanguage(code).startsWith(name), `${code}: ${physiqueLanguage(code)}`);
    assert.ok(recipe.system(code).includes(`Write all texts in ${name}`), code);
  }
});

test("physique: Schutzregeln stehen in der Anweisung", () => {
  const s = recipe.system("de");
  assert.match(s, /could be under 18 set issue "looks_underage"/);
  assert.match(s, /Never rate attractiveness/);
  assert.match(s, /Never recommend crash diets/);
  assert.match(s, /wellbeing_flag=true/);
  assert.match(s, /No diagnosis/);
  assert.match(s, /Never promise results/);
});

test("physique: Körperfett nur als Spanne, mindestens 4 Punkte breit", () => {
  assert.match(recipe.system("de"), /high - low at least 4/);
  const p = (recipe.schema as { properties: Record<string, any> }).properties;
  assert.deepEqual(Object.keys(p.body_fat.properties), ["low", "high"]);
});

test("physique: nur Angaben aus dem Datenblatt, frühere Werte nie", () => {
  const text = recipe.userText({ sex: "female", age: "34", height_cm: "170", weight_kg: "64.5", goal: "g", experience: "beginner",
    hide_body_fat: "yes", description: "weites Shirt", previous_body_fat: "24-28", previous_days_ago: "14" }, "de");
  for (const part of ["sex: female", "age: 34", "height: 170 cm", "weight: 64.5 kg", "hide_body_fat=yes", "weites Shirt"]) assert.ok(text.includes(part), part);
  assert.ok(!text.includes("24-28"));
  assert.ok(!/previous/i.test(text));
});

test("physique: bei erkennbarer Schwangerschaft keine Schätzung (F6)", () => {
  const p = (recipe.schema as { properties: Record<string, any> }).properties;
  assert.ok(p.issue.enum.includes("pregnancy"));
  assert.match(recipe.system("de"), /pregnant or to have given birth recently, set issue "pregnancy", usable=false/);
  // Die eigene Angabe im Fragebogen bleibt auf dem iPhone: Selbst wenn sie käme, stünde sie nicht in der Anfrage.
  assert.ok(!/pregnan|expecting/i.test(recipe.userText({ sex: "female", expecting: "yes", isExpecting: "yes" }, "de")));
});

test("physique: der Kopf ist vor dem Senden verdeckt, das ist kein Fehler (F8)", () => {
  assert.match(recipe.system("de"), /covers the head with a black area on the device before sending/);
  assert.match(recipe.system("de"), /judge by body proportions and build; when in doubt choose this/);
});
