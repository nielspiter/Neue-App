import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, EXPENSE_CATEGORIES, DOCUMENT_KINDS } from "../src/recipes/pendelplan.ts";
import { cleanContext } from "../src/index.ts";

test("pendelplan: context from the app reaches the prompt", () => {
  const ctx = cleanContext({ today: "2026-12-14", region: "DE", children: "Leo, Mia", description: "Elternbrief 2b" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /2026-12-14/);
  assert.match(text, /Leo, Mia/);
  assert.match(text, /Elternbrief 2b/);
});

test("pendelplan: schema lists categories and kinds the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.expense.properties.category.enum, [...EXPENSE_CATEGORIES]);
  assert.deepEqual(props.document_kind.enum, [...DOCUMENT_KINDS]);
  assert.ok(props.events.items.properties.quote);
  assert.match(recipe.system("de"), /German/);
  assert.match(recipe.system("de"), /never judge/);
});
