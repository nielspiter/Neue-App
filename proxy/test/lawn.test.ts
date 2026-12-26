import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/lawn.ts";

const CAUSE_KINDS = [
  "light", "compaction", "wet", "acid_soil", "nutrients", "drought", "heat",
  "mowing", "wear", "animals", "pests", "disease", "age", "other",
];

test("lawn: every cause carries a category the app can act on", () => {
  const cause = (recipe.schema as any).properties.problems.items.properties.causes.items;
  assert.deepEqual(cause.properties.kind.enum, CAUSE_KINDS);
  for (const field of ["name", "likelihood", "seen", "check", "kind"]) assert.ok(cause.required.includes(field), field);
  for (const kind of CAUSE_KINDS) assert.ok(recipe.system("de").includes(`"${kind}"`), kind);
});

test("lawn: the prompt still forbids amounts and chemicals", () => {
  const prompt = recipe.system("de");
  assert.match(prompt, /NEVER give amounts/);
  assert.match(prompt, /NEVER name or recommend any herbicide/);
});

test("lawn: marks point at a place in the photo with a kind the app can name", () => {
  const mark = (recipe.schema as any).properties.marks.items;
  assert.deepEqual(mark.properties.kind.enum, ["shade", "moss", "thin", "bare", "weeds", "yellow", "brown", "fungus"]);
  assert.deepEqual([...mark.required].sort(), ["kind", "x", "y"]);
  for (const kind of mark.properties.kind.enum) assert.ok(recipe.system("de").includes(`"${kind}"`), kind);
});
