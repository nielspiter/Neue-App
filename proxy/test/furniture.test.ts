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
