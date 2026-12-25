import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, STYLES, TOOLS, ROOM_KINDS, CHANGE_KINDS } from "../src/recipes/interior.ts";
import { cleanContext } from "../src/index.ts";

test("interior: context from the app reaches the prompt", () => {
  const ctx = cleanContext({ tool: "room", style: "japandi", budget: "500", room: "living room", housing: "rent", wish: "more calm" });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /japandi/);
  assert.match(text, /500 euros/);
  assert.match(text, /living room/);
  assert.match(text, /rents/);
  assert.match(text, /more calm/);
});

test("interior: unknown tool and style fall back safely", () => {
  const text = recipe.userText(cleanContext({ tool: "hack", style: "x" }), "en");
  assert.match(text, /whole room/);
  assert.match(text, /choose what suits/);
  assert.match(recipe.userText(cleanContext({ tool: "swap", swap_item: "sofa" }), "en"), /sofa/);
});

test("interior: schema lists the enums the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.room.properties.kind.enum, [...ROOM_KINDS]);
  assert.deepEqual(props.changes.items.properties.kind.enum, [...CHANGE_KINDS]);
  assert.equal(STYLES.length, 16);
  assert.equal(TOOLS.length, 5);
  assert.match(recipe.system("fr"), /French/);
  assert.match(recipe.system("de"), /windows/);
});

test("interior: every step names its place in the first photo", () => {
  const change = (recipe.schema as any).properties.changes.items;
  assert.ok(change.required.includes("spot"));
  assert.deepEqual(Object.keys(change.properties.spot.properties), ["x", "y"]);
  assert.match(recipe.system("de"), /percent of the photo/);
  assert.match(recipe.system("de"), /set x and y to -1/);
  assert.notEqual(recipe.version, "1");
});

test("interior: style from an inspiration photo uses the last photo only for style", () => {
  const text = recipe.userText(cleanContext({ tool: "room", style_source: "photo", style: "boho", budget: "500" }), "en");
  assert.match(text, /inspiration picture/);
  assert.match(text, /FIRST photo is the user's own space/);
  assert.doesNotMatch(text, /Style: boho/);
});
