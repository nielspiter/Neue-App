import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe } from "../src/recipes/menu.ts";
import { cleanContext } from "../src/index.ts";

test("menu: every top dish has a short name for the button and the plate", () => {
  const top = (recipe.schema as any).properties.top.items;
  assert.equal(top.properties.short_name.type, "string");
  assert.ok(top.required.includes("short_name"));
  assert.match(recipe.system("de"), /short_name: .*\n?.*at most 18 characters/);
});

test("menu: allergies reach the prompt and the staff question stays mandatory", () => {
  const text = recipe.userText(cleanContext({ goal: "lighter", restrictions: "tree nut allergy", allergies: "tree nut allergy" }), "de");
  assert.match(text, /Goal: lighter/);
  assert.match(text, /staff must be asked every time\): tree nut allergy/);
  const system = recipe.system("de");
  assert.match(system, /Never claim or imply that a dish is safe for an allergy/);
  const required = (recipe.schema as any).required;
  assert.ok(required.includes("allergy_question") && required.includes("allergy_question_translation"));
});

test("menu: dislikes reach the prompt, are strict for the main ingredient and reported back for the app", () => {
  const text = recipe.userText(cleanContext({ goal: "lighter", dislikes: "Pilze, Oliven" }), "de");
  assert.match(text, /Dislikes \(strict, never as main ingredient of a top dish\): Pilze, Oliven/);
  const top = (recipe.schema as any).properties.top.items;
  assert.equal(top.properties.main_dislikes.type, "array");
  assert.ok(top.required.includes("main_dislikes"));
  const system = recipe.system("de");
  assert.match(system, /never put a dish into "top" whose main or name-giving ingredient/);
  assert.match(system, /"clash" if .*restriction or allergy .* or its main ingredient is disliked/);
  assert.doesNotMatch(system, /exactly 3 dishes/, "three dishes must never force a dish that does not fit");
});

test("menu: a long list of allergies and dislikes is not cut off", () => {
  const all = Array.from({ length: 10 }, (_, i) => `Zutat ${i} ${"x".repeat(31)}`).join(", ");
  const context = cleanContext({ restrictions: all, allergies: all, dislikes: all });
  assert.equal(context.restrictions, all);
  assert.equal(context.allergies, all);
  assert.equal(context.dislikes, all);
});

test("menu: printed codes and their legend are read, never guessed", () => {
  const properties = (recipe.schema as any).properties;
  const top = properties.top.items;
  const fit = properties.dish_fits.items;
  for (const item of [top, fit]) {
    assert.equal(item.properties.codes.type, "array");
    assert.equal(item.properties.description.type, "string");
    assert.ok(item.required.includes("codes") && item.required.includes("description"));
  }
  assert.deepEqual(Object.keys(properties.legend.items.properties), ["code", "meaning"]);
  assert.ok((recipe.schema as any).required.includes("legend"));
  const system = recipe.system("de");
  assert.match(system, /If there is no legend, return an empty list\. Never fill in a meaning from memory/);
  assert.match(system, /A missing code never means that a dish is free of an allergen/);
  assert.equal(recipe.detail, "high", "kleine Schrift braucht das Bild in voller Auflösung");
});

test("menu: a note for this visit reaches the prompt and an allergy in it counts like one", () => {
  const text = recipe.userText(cleanContext({ goal: "lighter", description: "Nur Vorspeisen, keine Kiwi (Allergie)" }), "de");
  assert.match(text, /Note from the user for this visit: "Nur Vorspeisen, keine Kiwi \(Allergie\)"/);
  assert.match(text, /names an allergy or intolerance, treat that exactly like the allergies/);
  assert.match(text, /never loosens a restriction or an allergy/);
  assert.doesNotMatch(recipe.userText(cleanContext({ goal: "lighter" }), "de"), /Note from the user/);
});

test("menu: hidden animal ingredients have their own group", () => {
  const top = (recipe.schema as any).properties.top.items;
  assert.ok(top.properties.contains.items.enum.includes("animal_derived"));
  const system = recipe.system("de");
  for (const word of ["gelatine", "lard", "broth", "fish sauce", "animal rennet"]) assert.ok(system.includes(word), word);
});

test("menu: the question reports which allergies it names", () => {
  const names = (recipe.schema as any).properties.allergy_question_names;
  assert.equal(names.type, "array");
  assert.ok(names.items.enum.includes("tree_nuts") && !names.items.enum.includes("animal_derived"));
});

test("menu: all eight app languages get answers in their own language", () => {
  const expected: Record<string, string> = {
    de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
  };
  for (const [code, name] of Object.entries(expected)) assert.match(recipe.system(code), new RegExp(`full name in ${name}\\.`), code);
});

test("menu: a version the menu offers stays in the choice, but never for an allergy", () => {
  const system = recipe.system("de");
  assert.match(system, /offers the dish in a vegetarian or vegan version/);
  assert.match(system, /order_phrase must then ask for exactly that version\. This never applies to an allergy\./);
});

test("menu: the note is reported for the app but its wording never comes back", () => {
  const schema = recipe.schema as any;
  assert.ok(schema.required.includes("note_check"));
  // Die App legt Antworten auf dem iPhone ab: Der Wortlaut der Notiz gehört nicht hinein.
  assert.ok(!("user_note" in schema.properties) && !schema.required.includes("user_note"));
  assert.doesNotMatch(recipe.system("de"), /user_note/);
  assert.equal(recipe.finalize, undefined);
  const check = schema.properties.note_check;
  assert.deepEqual(check.required, ["health", "needs", "other", "pregnant"]);
  for (const id of ["tree_nuts", "gluten", "dairy", "pork", "vegetarian", "vegan"]) assert.ok(check.properties.needs.items.enum.includes(id), id);
  const system = recipe.system("de");
  assert.match(system, /someone else at the table/);
  assert.match(system, /"keine Allergien", "not pregnant" name nothing/);
  assert.match(system, /otherwise "unsure"/);
  const text = recipe.userText(cleanContext({ description: "Meine Tochter hat eine Nussallergie" }), "de");
  assert.match(text, /someone else at the table\. Report it in note_check/);
});
