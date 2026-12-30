import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, finalizeMeal, proteinLevel, sceneSizeText } from "../src/recipes/gainplate.ts";

test("gainplate: finalize rechnet kcal aus Nährwerten und bildet die Summe", () => {
  const out = finalizeMeal({
    is_food: true,
    items: [
      { name: "Spaghetti", grams: 248, kcal: 380, protein_g: 13.6, carbs_g: 77.2, fat_g: 2.1 },
      { name: "Parmesan", grams: 14, kcal: 70, protein_g: 5, carbs_g: 0.4, fat_g: 4 },
    ],
    total: { kcal: 999, protein_g: 0, carbs_g: 0, fat_g: 0 },
    gain_tip: "x",
  }) as any;
  assert.equal(out.items[0].grams, 250);
  assert.equal(out.items[0].kcal, 380); // 4*14 + 4*77 + 9*2 = 382 → 380
  assert.equal(out.items[1].kcal, 55); // 4*5 + 0 + 9*4 = 56 → 55
  assert.equal(out.total.kcal, 435);
  assert.equal(out.total.protein_g, 19);
});

test("gainplate: Alkohol behält die kcal der KI", () => {
  const out = finalizeMeal({ is_food: true, items: [{ name: "Bier", grams: 500, kcal: 213, protein_g: 2, carbs_g: 16, fat_g: 0 }], total: {} }) as any;
  assert.equal(out.items[0].kcal, 215);
});

test("gainplate: kein Essen ergibt null und keinen Tipp", () => {
  const out = finalizeMeal({ is_food: false, items: [{ name: "a", grams: 1, kcal: 1, protein_g: 0, carbs_g: 0, fat_g: 0 }], total: { kcal: 35 }, gain_tip: "Iss mehr" }) as any;
  assert.deepEqual(out.items, []);
  assert.equal(out.total.kcal, 0);
  assert.equal(out.gain_tip, "");
  assert.ok(recipe.allowsTextOnly);
});

test("gainplate: Anweisung zählt kleine Portionen nach Stücken und kennzeichnet Rohes", () => {
  const text = recipe.system("de");
  assert.match(text, /do not scale a small plate/);
  assert.match(text, /Count the visible pieces/);
  assert.match(text, /not a prepared meal, confidence is never "high"/);
  assert.match(text, /amount is hard to judge/);
  assert.match(text, /Food displays, shop windows/);
  assert.match(text, /"medium" is the normal case/);
});

test("gainplate: Schema hat Alltagsmenge je Posten und die eine Rückfrage", () => {
  const schema = recipe.schema as any;
  assert.deepEqual(schema.properties.main_uncertainty.enum, ["portion", "plate", "fat", "none"]);
  assert.ok(schema.required.includes("main_uncertainty"));
  assert.equal(schema.properties.items.items.properties.household_measure.type, "string");
  assert.ok(schema.properties.items.items.required.includes("household_measure"));
  // Bestehende Felder bleiben, ältere App-Fassungen lesen die Antwort weiter.
  for (const key of ["is_food", "meal_name", "items", "total", "confidence", "hidden_fat", "mixed_dish"]) {
    assert.ok(schema.required.includes(key), key);
  }
  const text = recipe.system("de");
  assert.match(text, /main_uncertainty: the ONE thing/);
  assert.match(text, /Most ordinary plates are "none"/);
  assert.match(text, /household_measure \(every item\)/);
  assert.match(text, /total always includes the usual fat, also when main_uncertainty is "fat"/);
});

test("gainplate: finalize ordnet die Rückfrage ein", () => {
  const high = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "Gabel", main_uncertainty: "portion", items: [{ name: "Apfel", grams: 150, protein_g: 0, carbs_g: 20, fat_g: 0 }], total: {} }) as any;
  assert.equal(high.main_uncertainty, "none");
  assert.equal(high.items[0].household_measure, "");
  const odd = finalizeMeal({ is_food: true, confidence: "medium", main_uncertainty: "sauce", items: [], total: {} }) as any;
  assert.equal("main_uncertainty" in odd, false);
  const kept = finalizeMeal({ is_food: true, confidence: "medium", main_uncertainty: "portion", items: [{ name: "Reis", grams: 180, household_measure: "ca. 1 Tasse gekocht", protein_g: 4, carbs_g: 50, fat_g: 0 }], total: {} }) as any;
  assert.equal(kept.main_uncertainty, "portion");
  assert.equal(kept.items[0].household_measure, "ca. 1 Tasse gekocht");
  const none = finalizeMeal({ is_food: false, main_uncertainty: "fat", items: [], total: {} }) as any;
  assert.equal(none.main_uncertainty, "none");
});

test("gainplate: Größenbezug benennen, ohne Bezug nie hoch", () => {
  const schema = recipe.schema as any;
  assert.equal(schema.properties.size_anchor.type, "string");
  assert.ok(schema.required.includes("size_anchor"));
  const text = recipe.system("en");
  assert.match(text, /Size reference: judge the amount against a reference of known size/);
  assert.match(text, /if there is none, size_anchor is an empty string and confidence is never "high"/);
  const noAnchor = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "  ", main_uncertainty: "none", items: [], total: {} }) as any;
  assert.equal(noAnchor.confidence, "medium");
  assert.equal(noAnchor.size_anchor, "");
  const missing = finalizeMeal({ is_food: true, confidence: "high", items: [], total: {} }) as any;
  assert.equal(missing.confidence, "medium");
  const anchored = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "Gabel neben dem Teller", main_uncertainty: "fat", items: [], total: {} }) as any;
  assert.equal(anchored.confidence, "high");
  assert.equal(anchored.main_uncertainty, "none");
  assert.equal(anchored.size_anchor, "Gabel neben dem Teller");
});

test("gainplate: kleine Mengen werden ausdrücklich gezählt", () => {
  const text = recipe.system("de");
  assert.match(text, /Small amounts \(snacks, single pieces, a small bowl/);
  assert.match(text, /write that count in household_measure/);
  assert.match(text, /Do not round a small amount up to a standard serving/);
});

test("gainplate: weitere Foto-Arten (Speisekarte, Packungen, Rezept) über scan_kind", () => {
  const menu = recipe.userText({ scan_kind: "menu" }, "de");
  assert.match(menu, /Scan kind: menu/);
  assert.match(menu, /only suggestions/);
  const products = recipe.userText({ scan_kind: "products" }, "de");
  assert.match(products, /each distinct product as its own item/);
  const text = recipe.userText({ scan_kind: "recipe", input: "text", description: "Chili für 4" }, "de");
  assert.match(text, /WHOLE recipe/);
  assert.match(text, /No photo is attached/);
  assert.match(text, /Chili für 4/);
  // Ohne Art bleibt der Teller wie bisher.
  assert.match(recipe.userText({}, "de"), /^Estimate this meal\./);
  assert.match(recipe.userText({ scan_kind: "unbekannt" }, "de"), /^Estimate this meal\./);
  assert.match(recipe.system("de"), /follow the rules for that scan kind/);
  const schema = recipe.schema as any;
  assert.ok(schema.required.includes("servings"));
});

test("gainplate: Portionen nur beim Rezept, begrenzt auf 1 bis 20", () => {
  const item = { name: "Reis", grams: 300, kcal: 0, protein_g: 7, carbs_g: 80, fat_g: 1 };
  const plate = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, servings: 4 }, {}) as any;
  assert.equal(plate.servings, 1);
  const recipeOut = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, servings: 4.4 }, { scan_kind: "recipe" }) as any;
  assert.equal(recipeOut.servings, 4);
  const big = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, servings: 80 }, { scan_kind: "recipe" }) as any;
  assert.equal(big.servings, 20);
  const none = finalizeMeal({ is_food: true, items: [{ ...item }], total: {} }, { scan_kind: "recipe" }) as any;
  assert.equal(none.servings, 1);
  const menu = finalizeMeal({ is_food: true, items: [{ ...item }], total: {}, confidence: "high", size_anchor: "Teller" }, { scan_kind: "menu" }) as any;
  assert.equal(menu.confidence, "medium");
});

test("gainplate: Fassung 6 (Menge nicht sichtbar, Tellergröße, Eiweiß-Sicherheit)", () => {
  const schema = recipe.schema as any;
  assert.equal(schema.properties.amount_visible.type, "boolean");
  assert.ok(schema.required.includes("amount_visible"));
  assert.deepEqual(schema.properties.protein_confidence.enum, ["low", "medium", "high"]);
  assert.ok(schema.required.includes("protein_confidence"));
  const text = recipe.system("de");
  assert.match(text, /amount_visible: false when the amount of food cannot really be seen/);
  assert.match(text, /deep bowl/);
  assert.match(text, /do not pretend: confidence is "low"/);
  assert.match(text, /exactly the one question that would help most/);
  assert.match(text, /"plate" if the size of the plate or bowl is the main doubt/);
  assert.match(text, /protein_confidence: how sure the protein estimate is, on its own/);
  assert.match(text, /it is never higher than confidence/);
});

test("gainplate: Menge nicht sichtbar → niedrig mit genau einer Rückfrage", () => {
  const item = { name: "Eintopf", grams: 400, protein_g: 20, carbs_g: 40, fat_g: 15 };
  // KI sagt „mittel“, aber die Menge ist nicht zu sehen: niedrig, und ohne eigene Wahl die Portionsfrage.
  const hidden = finalizeMeal({ is_food: true, confidence: "medium", amount_visible: false, main_uncertainty: "none", items: [{ ...item }], total: {} }) as any;
  assert.equal(hidden.confidence, "low");
  assert.equal(hidden.main_uncertainty, "portion");
  // Die Wahl der KI (Tellergröße, Fett) bleibt die eine Frage.
  const plate = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "", amount_visible: false, main_uncertainty: "plate", items: [{ ...item }], total: {} }) as any;
  assert.equal(plate.confidence, "low");
  assert.equal(plate.main_uncertainty, "plate");
  const fat = finalizeMeal({ is_food: true, confidence: "medium", amount_visible: false, main_uncertainty: "fat", items: [{ ...item }], total: {} }) as any;
  assert.equal(fat.main_uncertainty, "fat");
  // „low“ ohne Frage bekommt auch bei sichtbarer Menge die Portionsfrage (eine, nie keine).
  const low = finalizeMeal({ is_food: true, confidence: "low", amount_visible: true, main_uncertainty: "none", items: [{ ...item }], total: {} }) as any;
  assert.equal(low.main_uncertainty, "portion");
  // Sichtbare Menge: nichts ändert sich.
  const visible = finalizeMeal({ is_food: true, confidence: "medium", amount_visible: true, main_uncertainty: "none", items: [{ ...item }], total: {} }) as any;
  assert.equal(visible.confidence, "medium");
  assert.equal(visible.main_uncertainty, "none");
  // Ältere Antworten ohne das Feld: wie bisher.
  const older = finalizeMeal({ is_food: true, confidence: "medium", items: [{ ...item }], total: {} }) as any;
  assert.equal(older.confidence, "medium");
  // Text und weitere Foto-Arten: keine Rückfrage erzwungen.
  const text = finalizeMeal({ is_food: true, confidence: "medium", amount_visible: false, main_uncertainty: "none", items: [{ ...item }], total: {} }, { input: "text" }) as any;
  assert.equal(text.confidence, "medium");
  assert.equal(text.main_uncertainty, "none");
  const menu = finalizeMeal({ is_food: true, confidence: "low", amount_visible: false, main_uncertainty: "none", items: [{ ...item }], total: {} }, { scan_kind: "menu" }) as any;
  assert.equal(menu.main_uncertainty, "none");
});

test("gainplate: Eiweiß-Sicherheit nie höher als die Kalorien", () => {
  assert.equal(proteinLevel("high", "medium"), "medium");
  assert.equal(proteinLevel("low", "high"), "low");
  assert.equal(proteinLevel("medium", "medium"), "medium");
  assert.equal(proteinLevel(undefined, "high"), "high");
  assert.equal(proteinLevel("sicher", "medium"), "medium");
  assert.equal(proteinLevel("high", undefined), "low");
  const out = finalizeMeal({ is_food: true, confidence: "medium", protein_confidence: "high", items: [], total: {} }) as any;
  assert.equal(out.protein_confidence, "medium");
  const lower = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "Gabel", protein_confidence: "low", items: [], total: {} }) as any;
  assert.equal(lower.protein_confidence, "low");
  // Wird die Stufe wegen fehlender Menge gesenkt, sinkt das Eiweiß mit.
  const hidden = finalizeMeal({ is_food: true, confidence: "medium", protein_confidence: "medium", amount_visible: false, items: [], total: {} }) as any;
  assert.equal(hidden.protein_confidence, "low");
});

test("gainplate: Fassung 7 (kleine Portionen: erst Gramm, Stückgewichte, Selbstprüfung, gezielte Rückfrage)", () => {
  const text = recipe.system("de");
  assert.match(text, /Grams first, kcal last/);
  assert.match(text, /Size of the plate or bowl/);
  assert.match(text, /a side or snack plate .* is about 20 cm/);
  assert.match(text, /Typical piece weights/);
  assert.match(text, /1 egg scrambled or fried 50 g/);
  assert.match(text, /Standard servings only for full servings/);
  assert.match(text, /Check small plates before you answer/);
  assert.match(text, /add cooking oil only for food that looks fried/);
  assert.match(text, /Unknown cooking oil on an ordinary plate is not a reason to ask/);
  assert.match(text, /is not a reason for "low"/);
  // Keine Korrekturzahl: die Regel für volle Teller bleibt.
  assert.match(text, /Full plates: when the food covers most of a dinner plate/);
});

test("gainplate: gemessene Bildgröße (scene_size) als Maßstab, nur beim Teller-Foto", () => {
  const ctx = { scene_size: 'Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt' };
  const user = recipe.userText(ctx, "de");
  assert.match(user, /^Estimate this meal\./);
  assert.match(user, /depth sensor: "Bild zeigt ca\. 38 × 29 cm, Kamera 41 cm entfernt"/);
  // Anführungszeichen und Zeilenumbrüche können die Anweisung nicht aufbrechen.
  assert.equal(sceneSizeText({ scene_size: 'a "b"\n c' }).includes('"a \'b\' c"'), true);
  // Ohne Angabe, bei Text und bei anderen Foto-Arten kein Hinweis.
  assert.doesNotMatch(recipe.userText({}, "de"), /depth sensor/);
  assert.equal(sceneSizeText({ scene_size: "  " }), "");
  assert.equal(sceneSizeText({ ...ctx, input: "text" }), "");
  assert.equal(sceneSizeText({ ...ctx, scan_kind: "menu" }), "");
  assert.match(recipe.system("en"), /Measured scene size: .*"plate" is never the main_uncertainty then/);
  // Mit Messung keine Frage nach der Tellergröße; ohne Messung bleibt sie.
  const item = { name: "Reis", grams: 150, protein_g: 4, carbs_g: 40, fat_g: 0 };
  const measured = finalizeMeal({ is_food: true, confidence: "medium", amount_visible: true, main_uncertainty: "plate", items: [{ ...item }], total: {} }, ctx) as any;
  assert.equal(measured.main_uncertainty, "none");
  const lowMeasured = finalizeMeal({ is_food: true, confidence: "low", amount_visible: true, main_uncertainty: "plate", items: [{ ...item }], total: {} }, ctx) as any;
  assert.equal(lowMeasured.main_uncertainty, "portion");
  const plain = finalizeMeal({ is_food: true, confidence: "medium", amount_visible: true, main_uncertainty: "plate", items: [{ ...item }], total: {} }, {}) as any;
  assert.equal(plain.main_uncertainty, "plate");
});

test("gainplate: Gericht aus Link (recipe_link) schätzt eine Portion aus der Adresse, ohne die Seite zu öffnen", () => {
  const ctx = { scan_kind: "recipe_link", input: "text", description: "https://example.org/rezepte/spaghetti-carbonara" };
  const text = recipe.userText(ctx, "de");
  assert.match(text, /Scan kind: recipe link/);
  assert.match(text, /cannot open the link/);
  assert.match(text, /ONE typical serving/);
  assert.match(text, /No photo is attached/);
  assert.match(text, /spaghetti-carbonara/);
  // Kein Tiefensensor-Maßstab beim Link.
  assert.equal(sceneSizeText({ ...ctx, scene_size: "38 x 29 cm" }), "");
  const item = { name: "Spaghetti", grams: 250, kcal: 0, protein_g: 14, carbs_g: 75, fat_g: 3 };
  const out = finalizeMeal({ is_food: true, confidence: "high", size_anchor: "Link", main_uncertainty: "portion",
    items: [{ ...item }], total: {}, servings: 4 }, ctx) as any;
  assert.equal(out.confidence, "medium");
  assert.equal(out.main_uncertainty, "none");
  assert.equal(out.servings, 1);
  const low = finalizeMeal({ is_food: true, confidence: "low", main_uncertainty: "none", items: [{ ...item }], total: {} }, ctx) as any;
  assert.equal(low.confidence, "low");
  assert.equal(low.main_uncertainty, "none");
});

test("gainplate: Fassung 8 (Gewichtsprobe, Eiweiß nach Stückgröße, Portionsfrage nur bei unsichtbarer Menge)", () => {
  assert.equal(recipe.version, "9");
  const text = recipe.system("de");
  // Gewichtsprobe in beide Richtungen, keine Korrekturzahl.
  assert.match(text, /Weight check: add up the grams/);
  assert.match(text, /about 480 g, over half of it about 240 g, over a quarter about 120 g/);
  assert.match(text, /more than about 1\.3 times/);
  assert.match(text, /less than about 0\.75 times/);
  assert.match(text, /5\. Only then the nutrients/);
  assert.match(text, /about 1 g per cubic centimetre/);
  assert.match(text, /pork 27 g/);
  assert.match(text, /List every visible protein source as its own item/);
  assert.match(text, /hash browns, rösti or fried potato patties have about 200 kcal per 100 g/);
  // Portionsfrage nur, wenn die Menge nicht zu sehen ist; kleine Teller fragt die App selbst.
  assert.match(text, /"portion" only when the amount itself cannot be seen/);
  assert.match(text, /is NOT a reason for "portion"/);
  assert.match(text, /at most about one plate in five/);
  assert.match(text, /also when it is a small plate/);
  assert.doesNotMatch(text, /a small plate that is not "high" gets "portion"/);
});

test("gainplate: Fassung 8 streicht die Portionsfrage bei „mittel“ und sichtbarer Menge", () => {
  const item = { name: "Rührei", grams: 100, protein_g: 10, carbs_g: 1, fat_g: 11 };
  const base = { is_food: true, size_anchor: "Tellerrand", items: [{ ...item }], total: {} };
  const visible = finalizeMeal({ ...base, items: [{ ...item }], confidence: "medium", amount_visible: true, main_uncertainty: "portion" }) as any;
  assert.equal(visible.main_uncertainty, "none");
  assert.equal(visible.confidence, "medium");
  // Menge nicht zu sehen: Frage bleibt, Stufe „niedrig“.
  const hidden = finalizeMeal({ ...base, items: [{ ...item }], confidence: "medium", amount_visible: false, main_uncertainty: "portion" }) as any;
  assert.equal(hidden.main_uncertainty, "portion");
  assert.equal(hidden.confidence, "low");
  // „niedrig“ der KI behält die Frage.
  const low = finalizeMeal({ ...base, items: [{ ...item }], confidence: "low", amount_visible: true, main_uncertainty: "portion" }) as any;
  assert.equal(low.main_uncertainty, "portion");
  // Fett- und Tellerfrage bleiben unberührt.
  const fat = finalizeMeal({ ...base, items: [{ ...item }], confidence: "medium", amount_visible: true, main_uncertainty: "fat" }) as any;
  assert.equal(fat.main_uncertainty, "fat");
  const plate = finalizeMeal({ ...base, items: [{ ...item }], confidence: "medium", amount_visible: true, main_uncertainty: "plate" }) as any;
  assert.equal(plate.main_uncertainty, "plate");
  // „hoch“ ohne Größenbezug wird „mittel“ und verliert die Portionsfrage ebenfalls.
  const noAnchor = finalizeMeal({ ...base, size_anchor: "", items: [{ ...item }], confidence: "high", amount_visible: true, main_uncertainty: "portion" }) as any;
  assert.equal(noAnchor.confidence, "medium");
  assert.equal(noAnchor.main_uncertainty, "none");
  // Ältere Antworten ohne amount_visible und Text-Einträge: unverändert.
  const older = finalizeMeal({ ...base, items: [{ ...item }], confidence: "medium", main_uncertainty: "portion" }) as any;
  assert.equal(older.main_uncertainty, "portion");
  const text = finalizeMeal({ ...base, items: [{ ...item }], confidence: "medium", amount_visible: true, main_uncertainty: "portion" }, { input: "text" }) as any;
  assert.equal(text.main_uncertainty, "portion");
});

test("8h: Gemini bekommt Zusatzregeln, Terra und andere @8 wortgleich", () => {
  const terra = { provider: "openai", model: "gpt-terra" };
  const gemini = { provider: "google", model: "gemini-3-flash-preview" };
  for (const language of ["de", "en"]) {
    assert.equal(recipe.system(language, terra), recipe.system(language));
    assert.equal(recipe.system(language, { provider: "anthropic", model: "x" }), recipe.system(language));
    const g = recipe.system(language, gemini);
    assert.ok(g.startsWith(recipe.system(language)));
    assert.match(g, /Protein sources are always their own items/);
    assert.match(g, /take the larger one/);
    assert.match(g, /Fat counted once/);
    assert.match(g, /Same photo, same answer/);
  }
  assert.equal(recipe.versionFor(gemini), "9h");
  assert.equal(recipe.versionFor({ provider: "openai", model: "google/gemini-3-flash-preview" }), "9h");
  assert.equal(recipe.versionFor(terra), undefined);
  assert.equal(recipe.version, "9");
});

test("gainplate: Paket P2 eigenes Lebensmittel aus Fotos (scan_kind own_food)", () => {
  const text = recipe.userText({ scan_kind: "own_food" }, "de");
  assert.match(text, /Scan kind: own food/);
  assert.match(text, /exactly one item/);
  assert.match(text, /grams is 100/);
  assert.match(text, /per 100 g/);
  assert.match(text, /household_measure is the serving size printed/);
  // Kein Tiefen-Text bei dieser Art.
  assert.doesNotMatch(recipe.userText({ scan_kind: "own_food", scene_size: "38 x 29" }, "de"), /depth sensor/);
  assert.match(recipe.system("de"), /recipe or own food\), follow the rules for that scan kind/);
  const two = finalizeMeal({
    is_food: true,
    confidence: "high",
    size_anchor: "label",
    main_uncertainty: "portion",
    items: [
      { name: "Proteinriegel Schoko", grams: 100, household_measure: "1 Riegel (45 g)", kcal: 0, protein_g: 33, carbs_g: 35, fat_g: 14 },
      { name: "Proteinriegel Schoko", grams: 100, household_measure: "", kcal: 0, protein_g: 33, carbs_g: 35, fat_g: 14 },
    ],
    total: {},
  }, { scan_kind: "own_food" }) as any;
  assert.equal(two.items.length, 1);
  assert.equal(two.items[0].grams, 100);
  assert.equal(two.items[0].household_measure, "1 Riegel (45 g)");
  assert.equal(two.main_uncertainty, "none");
  assert.equal(two.confidence, "high");
  assert.equal(two.total.kcal, two.items[0].kcal);
  assert.equal(two.servings, 1);
});
