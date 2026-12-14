import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe as identify } from "../src/recipes/pflanzen.ts";
import { recipe as doctor } from "../src/recipes/pflanzen-doktor.ts";
import { cleanContext } from "../src/index.ts";

test("pflanzen: places from the app reach the prompt, household never leaves the phone", () => {
  const ctx = cleanContext({ places: "indoor,walks", region: "DE" });
  const text = identify.userText(ctx, "de");
  assert.match(text, /indoor,walks/);
  assert.match(text, /DE/);
  assert.doesNotMatch(identify.userText(ctx, "de"), /cat|dog|kids/);
});

test("pflanzen: honest rules (no fungi, no edibility, toxicity per group, ask for one more photo)", () => {
  const system = identify.system("de");
  assert.match(system, /is_fungus/);
  assert.match(system, /Never say a plant is edible/);
  assert.match(system, /Never rate a plant "safe" unless you are sure/);
  assert.match(system, /need_more/);
  const tox = (identify.schema as any).properties.toxicity.properties;
  for (const group of ["humans", "dogs", "cats"]) assert.deepEqual(tox[group].enum, ["safe", "mild", "toxic", "unknown"]);
});

test("pflanzen-doktor: recheck days, causes with check, no pesticide dosages", () => {
  const props = (doctor.schema as any).properties;
  assert.deepEqual(props.causes.items.properties.likelihood.enum, ["high", "medium", "low"]);
  assert.ok(props.recheck_days);
  assert.match(doctor.system("en"), /Do not give dosages/);
});
