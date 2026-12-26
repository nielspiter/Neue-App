import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/declutter.ts";

test("declutter: zones and items carry their position in the photo", () => {
  const props = (recipe.schema as any).properties;
  for (const list of [props.zones, props.items]) {
    for (const key of ["left", "top", "width", "height"]) {
      assert.equal(list.items.properties[key].type, "integer");
      assert.ok(list.items.required.includes(key));
    }
  }
  assert.match(recipe.system("de"), /Zones must not overlap/);
});

test("declutter: the after photo asks for changes, not for a rating", () => {
  const text = recipe.userText({ phase: "after", space_name: "Schrank", session_minutes: "5" }, "de");
  assert.match(text, /AFTER photo/);
  assert.match(text, /Schrank/);
  assert.match(text, /about 5 minutes/);
});
