import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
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

test("lawn: poisonous plants carry a warning field without an all-clear", () => {
  const weed = (recipe.schema as any).properties.weeds.items;
  assert.deepEqual(weed.properties.toxic.enum, ["yes", "possible", "unknown"]);
  assert.ok(weed.required.includes("toxic"));
  const prompt = recipe.system("de");
  assert.match(prompt, /NEVER write that a plant or fungus is harmless, safe, non-toxic or edible/);
  assert.match(prompt, /NEVER identify mushrooms/);
});

test("lawn: yellow grass is not fed blindly", () => {
  assert.match(recipe.system("en"), /NEVER suggest feeding dry, drought-stressed or recently fed grass/);
});

test("lawn: poison is reported only in the toxic field, never in free text", () => {
  for (const language of ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]) {
    const prompt = recipe.system(language);
    assert.match(prompt, /write NOTHING about whether a plant or fungus is poisonous, edible, safe or dangerous/);
    assert.match(prompt, /The field toxic is the only place for it/);
  }
});

test("lawn: plants and causes carry codes the app has fixed texts for, old fields stay for older apps", () => {
  const props = (recipe.schema as any).properties;
  const weed = props.weeds.items;
  const cause = props.problems.items.properties.causes.items;
  for (const field of ["indicator", "solutions", "toxic", "signs", "measures"]) assert.ok(weed.required.includes(field), field);
  for (const field of ["name", "seen", "check", "kind", "evidence"]) assert.ok(cause.required.includes(field), field);
  const texts = readFileSync(new URL("../../Apps/Rasenrat/Resources/de.lproj/Localizable.strings", import.meta.url), "utf8");
  const lists: [string, string[]][] = [
    ["sign", weed.properties.signs.items.enum],
    ["measure", weed.properties.measures.items.enum],
    ["seen", cause.properties.evidence.items.enum],
    ["cause", cause.properties.kind.enum],
    ["check", cause.properties.kind.enum],
    ["place", props.place.enum.filter((place: string) => place !== "unclear")],
    ["problem", props.problems.items.properties.kind.enum.filter((kind: string) => kind !== "fungus")],
  ];
  for (const [group, codes] of lists) {
    for (const code of codes) assert.ok(texts.includes(`"${group}.${code}" = "`), `${group}.${code}`);
  }
  assert.ok((recipe.schema as any).required.includes("place"));
  const prompt = recipe.system("de");
  for (const code of [...weed.properties.signs.items.enum, ...weed.properties.measures.items.enum, ...cause.properties.evidence.items.enum, ...props.place.enum]) {
    assert.ok(prompt.includes(`"${code}"`), code);
    assert.doesNotMatch(code, /safe|harmless|edible/);
  }
});
