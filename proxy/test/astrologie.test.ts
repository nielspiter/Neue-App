import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/astrologie.ts";
import { cleanContext } from "../src/index.ts";

test("astrologie: no birth data or diary text reaches the prompt", () => {
  const text = recipe.userText(cleanContext({ birth_date: "1995-06-15", place: "Wien", description: "secret" }), "de");
  assert.doesNotMatch(text, /1995|Wien|secret/);
});

test("astrologie: rules forbid faces, health and predictions", () => {
  const system = recipe.system("de");
  assert.match(system, /Never describe or identify people's faces/);
  assert.match(system, /no astrology, no predictions/);
  assert.match(system, /Never say anything about health/);
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.mood_guess.enum, ["low", "mixed", "good"]);
  assert.equal(recipe.id, "astrologie");
});
