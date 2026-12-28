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

test("pethealth: warnings and poisoning reasons stay, advice goes", () => {
  const keep = [
    "Gib keine Schmerzmittel für Menschen.", "Hat Schmerzmittel gefressen: Das kann die Nieren schädigen.", "Vergiftung durch Schmerzmittel", "2 Tropfen Blut im Urin.",
    "Löse kein Erbrechen aus.", "Never give human painkillers.", "Do not induce vomiting.", "Ne donnez jamais d’antidouleur.", "No le des analgésicos.",
    "Non dare mai antidolorifici.", "Geef nooit pijnstillers.", "Frisst gern Kohlenhydrate.",
    "Insulinpflichtige Tiere brauchen regelmäßig Futter.", "Advocate for your pet at the clinic.", "Insulin-dependent cats need regular meals.",
  ];
  const drop = [
    "Gib ihm Kohletabletten.", "Trag Zinkoxid auf.", "Mach Erbrechen mit Salz.", "Gib Aspirin, wenn es nicht besser wird.", "Zögere nicht Ibuprofen zu geben.",
    "Keine Salbe, sondern Aspirin.", "Bei Vergiftung hilft Aktivkohle.", "Gib nicht mehr als 5 mg.", "Induce vomiting with salt.", "Faites vomir le chien.", "Give 2 drops into the ear.",
    "Ibuprofen ist giftig, nutze lieber Metacam.", "Bei Vergiftung Aktivkohle bereithalten.", "Vergiftung: Aktivkohle bindet Gift.", "Hat Ibuprofen gefressen: Das kann die Nieren schädigen.",
    "Gib Insulin.", "Nutze Advocate gegen Flöhe.", "Apply Advocate monthly.", "Use Advocate for your dog’s fleas.",
    "Ne donnez jamais de paracétamol.", "No le des ibuprofeno.", "Non dare mai ibuprofene.", "Não dê paracetamol.", "Geef nooit ibuprofen.", "Nie podawaj ibuprofenu.",
  ];
  const out = recipe.finalize!({ until_vet: [...keep, ...drop] }, {}) as any;
  assert.deepEqual(out.until_vet, keep);
});

test("pethealth: the answer says whether the note describes an emergency", () => {
  const schema = recipe.schema as any;
  assert.deepEqual(schema.properties.note_emergency.enum, ["yes", "no", "unclear", "none"]);
  assert.ok(schema.required.includes("note_emergency"));
  assert.match(recipe.system("de"), /note_emergency: judge ONLY the owner's own words/);
});
