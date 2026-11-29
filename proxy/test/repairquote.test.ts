import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, LINE_KINDS } from "../src/recipes/repairquote.ts";
import { cleanContext } from "../src/index.ts";

test("repairquote: repair, estimate and area reach the prompt", () => {
  const ctx = cleanContext({ repair: "Dripping kitchen tap (plumbing)", estimate: "120–260 EUR", area: "big city", region: "DE" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /Dripping kitchen tap/);
  assert.match(text, /120–260 EUR/);
  assert.match(text, /big city/);
});

test("repairquote: schema knows every line kind and the rules forbid judging the business", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.lines.items.properties.kind.enum, [...LINE_KINDS]);
  assert.match(recipe.system("de"), /never accuse the business/);
  assert.match(recipe.system("de"), /German|Deutsch/);
});
