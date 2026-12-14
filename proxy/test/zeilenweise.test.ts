import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, SCRIPTS, EVENT_KINDS } from "../src/recipes/zeilenweise.ts";
import { cleanContext } from "../src/index.ts";

test("zeilenweise: schema lists all scripts and event kinds the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.script.enum, [...SCRIPTS]);
  assert.deepEqual(props.events.items.properties.kind.enum, [...EVENT_KINDS]);
  const line = props.lines.items.properties;
  for (const key of ["original", "modern", "translation", "legibility", "top", "bottom", "uncertain_words"]) assert.ok(line[key], key);
});

test("zeilenweise: prompt forbids invented names and targets the chosen language", () => {
  assert.match(recipe.system("de"), /Never invent names, dates or places/);
  assert.match(recipe.system("en"), /English/);
  const text = recipe.userText(cleanContext({ description: "Brief meiner Urgroßmutter" }), "de");
  assert.match(text, /Urgroßmutter/);
});
