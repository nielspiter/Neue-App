import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/pethealth.ts";
import { recipe as petfood } from "../src/recipes/petfood.ts";
import { cleanContext } from "../src/index.ts";

test("pethealth: the owner's note reaches the prompt whole, up to 300 characters", () => {
  const note = "x".repeat(292) + " Gift 99";
  assert.equal(note.length, 300);
  assert.ok(recipe.userText(cleanContext({ species: "dog", description: note }), "de").includes(note));
});

test("pethealth: an emergency in the note counts even without an animal in the photo", () => {
  const system = recipe.system("de");
  assert.match(system, /the note counts even without an animal in the photo/);
  assert.match(system, /If confidence is "low", never use "watch"/);
});

test("pethealth: finalize removes medicines and doses, keeps the urgency", () => {
  const out = recipe.finalize!({
    urgency: "today",
    until_vet: ["Gib 5 mg Prednisolon.", "Kühl und trocken halten.", "Trag eine Salbe auf."],
    possible_causes: [{ name: "Reizung", likelihood: "likely", explanation: "Oft durch Gras." }, { name: "Allergie", likelihood: "possible", explanation: "Cetirizin hilft." }],
    note: "Gib 3 Tropfen ins Ohr.",
  }, {}) as any;
  assert.deepEqual(out.until_vet, ["Kühl und trocken halten."]);
  assert.equal(out.possible_causes.length, 1);
  assert.equal(out.note, "");
  assert.equal(out.urgency, "today");
});

test("petfood: medicines are never fine, doses are removed", () => {
  assert.match(petfood.system("de"), /never "fine" for a medication/);
  const out = petfood.finalize!({ product: "Ibuprofen 400 mg", summary: "Gib höchstens 5 ml.", note: "Etikett gut lesbar." }, {}) as any;
  assert.equal(out.summary, "");
  assert.equal(out.product, "Ibuprofen 400 mg");
  assert.equal(out.note, "Etikett gut lesbar.");
});
