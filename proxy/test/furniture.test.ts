import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, CHANNELS, ATTRIBUTIONS } from "../src/recipes/furniture.ts";
import { cleanContext } from "../src/index.ts";

test("furniture: context from the app reaches the prompt", () => {
  const ctx = cleanContext({ description: "Stempel unter dem Stuhl", goal: "decide", skill: "some", preferred_channels: "kleinanzeigen", region: "AT" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /Stempel unter dem Stuhl/);
  assert.match(text, /hint, not as proof/);
  assert.match(text, /Austria/);
  assert.match(text, /EUR/);
});

test("furniture: schema lists the channels and attributions the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.channels.items.properties.channel.enum, [...CHANNELS]);
  assert.deepEqual(props.attribution.enum, [...ATTRIBUTIONS]);
  assert.ok(props.value.properties.as_is);
  assert.match(recipe.system("de"), /German/);
  assert.match(recipe.system("en"), /never call a piece a "designer piece"/i);
});

test("furniture: protected species, weapons and banned symbols are flagged, without selling advice or legal claims", () => {
  const schema = recipe.schema as any;
  assert.deepEqual(schema.properties.clarify_before_sale.items.enum, ["protected_species", "weapon", "banned_symbol", "cultural_property"]);
  assert.ok(schema.required.includes("clarify_before_sale"));
  const text = recipe.system("de");
  assert.match(text, /Never state or imply that owning or selling it is allowed or forbidden/);
  assert.match(text, /ask the responsible authority before any sale/);
  assert.match(text, /crocodile or snake leather/);
  assert.match(text, /possible excavation finds/);
  assert.match(text, /leave listing\.title and listing\.description empty/);
  assert.match(text, /on every try: 1, 2, 3, 5, 10,/);
});
