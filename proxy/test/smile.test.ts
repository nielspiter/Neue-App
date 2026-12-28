import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, SHADES, STAIN_KINDS } from "../src/recipes/smile.ts";

const system = recipe.system("de");

test("smile: schema lists the shades and stains the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.equal(SHADES.length, 16);
  assert.deepEqual(props.shade.properties.nearest.enum, [...SHADES]);
  assert.deepEqual(props.stains.items.properties.kind.enum, [...STAIN_KINDS]);
});

test("smile: white spots are a visible sign and a reason to see a dentist, without a diagnosis", () => {
  assert.ok((STAIN_KINDS as readonly string[]).includes("white_spots"));
  assert.match(system, /white_spots = chalky/);
  assert.match(system, /check_with_dentist\.suggested: .*white spots/);
  assert.match(system, /never diagnose/i);
});

test("smile: rules for braces, restorations and lipstick", () => {
  assert.match(system, /- Braces: .*never metal/);
  assert.match(system, /Crowns, veneers, visible fillings, bridges and dentures/);
  assert.match(system, /- Lipstick: /);
});

test("smile: never recommends whitening, because the age is unknown", () => {
  assert.match(system, /never recommend whitening, bleaching/);
  assert.match(system, /quitting before cleaning/);
});

test("smile: a remembered note reaches the prompt only through the user's own correction", () => {
  assert.doesNotMatch(recipe.userText({}, "de"), /crown/i);
});

test("smile: overexposed photos have their own value, and every older value stays valid for older apps", () => {
  const lighting = (recipe.schema as any).properties.photo.properties.lighting.enum;
  for (const old of ["daylight", "too_dark", "too_warm", "too_cool", "flash", "mixed"]) assert.ok(lighting.includes(old), old);
  assert.ok(lighting.includes("too_bright"));
  assert.match(system, /too_bright \(overexposed: /);
  assert.match(system, /bright window in the background alone is not too_bright/);
});
