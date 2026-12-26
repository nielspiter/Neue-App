import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, CAUSES, FINDING_KINDS } from "../src/recipes/mold.ts";
import { cleanContext } from "../src/index.ts";

test("mold: context from the app survives cleaning and reaches the prompt", () => {
  const ctx = cleanContext({ housing: "rents", sensitive: "small children", room: "bedroom", previous_area: "600", region: "DE" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /rents/);
  assert.match(text, /small children/);
  assert.match(text, /bedroom/);
  assert.match(text, /600 cm²/);
});

test("mold: schema lists all kinds and causes the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.finding.properties.kind.enum, [...FINDING_KINDS]);
  assert.deepEqual(props.causes.items.properties.cause.enum, [...CAUSES]);
  assert.match(recipe.system("de"), /0\.5 m²/);
  assert.match(recipe.system("en"), /English/);
});

test("mold: answers in all eight app languages and addresses people as the app does", () => {
  const names = { de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish" };
  for (const [code, name] of Object.entries(names)) assert.match(recipe.system(code), new RegExp(`Write all text in ${name}`), code);
  assert.match(recipe.system("de"), /informally with "du", never "Sie"/);
  assert.match(recipe.system("fr"), /formally with "vous"/);
  assert.match(recipe.system("pt"), /address the user formally/);
  assert.doesNotMatch(recipe.system("en"), /formally/);
});

test("mold: removal follows the UBA guidance on materials and fire", () => {
  const text = recipe.system("de");
  assert.match(text, /mouldy wallpaper and silicone joints are moistened, taken off/);
  assert.match(text, /no flame or hot appliance/);
  assert.match(text, /never mix chlorine products with acids/);
});

test("mold: never asks people to touch or smell the spot", () => {
  const text = recipe.system("de");
  assert.match(text, /Never tell them to touch, wipe, scratch or smell/);
  assert.doesNotMatch(text, /smells musty/);
  assert.match(text, /immediate_steps: 2 or 3 things/);
});

test("mold: a re-check without an old size does not mention one", () => {
  assert.doesNotMatch(recipe.userText({ room: "bedroom" }, "de"), /cm²/);
});
