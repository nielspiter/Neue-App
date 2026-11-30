import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const nutrients = { kcal: num, protein_g: num, carbs_g: num, fat_g: num };

/** Muskelaufbau / Zunehmen: Mahlzeit erkennen, Kalorien und Eiweiß schätzen. */
export const recipe: AnalysisRecipe = {
  id: "gainplate",
  schemaName: "meal_analysis",
  /** 2: Portions-Rückfrage (household_measure, main_uncertainty). 3: Größenbezug (size_anchor). 4: kleine Mengen zählen. Siehe Apps/GainPlate/G15-HEBEL.md.
   *  5: weitere Foto-Arten über `scan_kind` (menu, products, recipe) und Portionen eines Rezepts (servings).
   *  6: Menge nicht sichtbar (`amount_visible` false) → „low“ mit genau einer Rückfrage, neue Rückfrage Tellergröße
   *     (`main_uncertainty` "plate"), eigene Sicherheit fürs Eiweiß (`protein_confidence`). Nicht an Testtellern abgestimmt. */
  version: "6",
  /** Eintragen per Text ohne Foto („2 Scheiben Brot mit Käse“), Text steht in context.description. */
  allowsTextOnly: true,
  schema: obj({
    is_food: bool,
    meal_name: str,
    // household_measure: angenommene Menge in Alltagsworten ohne Gramm („ca. 1 Tasse gekocht“), für die Portions-Rückfrage.
    items: arr(obj({ name: str, grams: num, household_measure: str, ...nutrients })),
    total: obj(nutrients),
    confidence: oneOf("low", "medium", "high"),
    // Eigene Sicherheit fürs Eiweiß (nie höher als confidence): Eiweiß ist auf Fotos schwerer zu sehen als die Menge.
    protein_confidence: oneOf("low", "medium", "high"),
    confidence_reason: str,
    // false = die Menge ist auf dem Foto nicht zu sehen (verdeckt, tiefe Schüssel, Soße, Tellergröße unklar): dann "low"
    // und genau eine Rückfrage statt einer vorgetäuschten Zahl.
    amount_visible: bool,
    mixed_dish: bool,
    hidden_fat: oneOf("unlikely", "possible", "likely"),
    // Die eine Rückfrage, die die App stellt: Portion, Tellergröße, verstecktes Fett oder keine (höchstens eine je Teller).
    main_uncertainty: oneOf("portion", "plate", "fat", "none"),
    // Woran die Größe gemessen wurde (Gabel, Hand, Tellerrand, Verpackung); leer = kein Bezug, dann nie "high".
    size_anchor: str,
    // Portionen eines Rezepts (scan_kind "recipe"); sonst 1.
    servings: num,
    gain_tip: str,
    note: str,
  }),
  system: (language) => `You are the nutrition estimator inside a weight-gain and muscle-building app for adults.
Look at the photo and estimate what is on the plate, the portion size in grams and the nutrients of each item.
Rules:
- Be realistic. Use typical restaurant/home portions when unsure and use visible cues (plate size, cutlery, packaging) to judge size.
- If the photo shows no food or drink, set is_food to false, use empty items and zero totals.
- An empty or nearly empty plate, bowl or packaging (only crumbs, sauce traces or scraps, together clearly under about 50 kcal), a menu, a recipe page or a picture of food on a screen is NOT a meal to log: is_food false. Exception: when the user message names a scan kind (menu, products or recipe), follow the rules for that scan kind instead.
- servings: 1 for a plate or a meal. Only for the scan kind recipe: the number of servings the recipe makes.
- When is_food is false: meal_name says briefly what is shown, gain_tip is an empty string, confidence is "low".
- Consistency: the same photo must give the same numbers. Estimate grams from fixed anchors (dinner plate about 26 cm, bowl about 15 cm, fork about 19 cm, slice of bread about 40 g, egg about 55 g), round each item to 10 g and use standard nutrition values (USDA / BLS) for the named food, not a guess of your own.
- Photo estimates tend to come out too low on full plates. Use these fixed anchors so the same plate always gets the same grams: a heaped portion holds about 1.5 times a flat one of the same area; a palm-sized cooked piece of meat or fish is 130 g; a chicken thigh with bone has 130 g edible; a handful of nuts is 30 g; a quarter avocado is 40 g; 10 olives are 40 g; a thin slice of cheese is 20 g. List energy-dense items (nuts, seeds, cheese, avocado, olives, bacon, sausage, poultry skin, fatty fish, fried potatoes) as separate items when visible.
- Small portions: do not scale a small plate, a snack plate, a side dish or a few pieces up to a normal meal. Count the visible pieces, estimate the weight of each piece and add them up; a few pieces of fruit, sausage, crackers or a small bowl of grains and vegetables is often only 100 to 300 kcal. Never assume more food than is visible.
- Small amounts (snacks, single pieces, a small bowl, a side, a few bites, under about 300 kcal): count explicitly. Count the pieces, slices or spoonfuls you see, write that count in household_measure (e.g. "8 almonds", "3 crackers", "2 tablespoons", "1 small bowl, about 1/2 cup"), and take the grams from the count times a typical piece weight. Do not round a small amount up to a standard serving.
- Size reference: judge the amount against a reference of known size in the photo: cutlery (fork about 19 cm, spoon, knife), a hand or fingers, the plate or bowl rim, a glass, or packaging with a printed size. size_anchor names the reference you actually used in a few words (e.g. "fork next to the plate", "hand", "plate rim"); if there is none, size_anchor is an empty string and confidence is never "high".
- If the amount is hard to judge (close-up without plate or cutlery for scale, food partly out of frame, unusual container), confidence is "low" and confidence_reason says that the amount is unclear. A wide honest range is better than a narrow wrong one.
- Raw or uncooked ingredients and groceries that are not a ready-to-eat meal (raw meat or fish, dry pasta or rice, unpeeled or unwashed produce in a bag, a pile of shopping): recognise them, but say in meal_name and note that it is raw and not a prepared meal, confidence is never "high", and estimate only what is shown.
- Food displays, shop windows, buffets, counters, food models or pictures that may not be the user's own portion: you may estimate what is shown, but confidence is never "high" and note says it may not be a real portion.
- total must equal the sum of the items.
- confidence: "high" only if every item and its portion is clearly visible. "medium" is the normal case for an ordinary plate or bowl: the main foods can be named and the amount can be judged from the plate, bowl or cutlery, even if a sauce or a mixed dish hides some details. "low" only if a main food cannot be identified or the amount cannot be judged (no size reference, food partly out of frame, stacked or covered so the amount is unknown, raw groceries, displays). Mixed dishes (stew, casserole, curry, pasta with sauce, burrito, salad with dressing) are never "high".
- confidence_reason: one short sentence on why you chose this confidence (what is clearly visible, what is hidden).
- mixed_dish: true if the ingredients are mixed or covered so that single items and portions cannot be seen separately.
- hidden_fat: how likely invisible fat is in or on the food (cooking oil, butter, cream, dressing, sauce): "likely" for fried, sauteed, creamy or dressed food; "unlikely" only for plain items like fruit, bread without spread, plain yoghurt.
- household_measure (every item): the amount you assumed in everyday words a person can check at a glance, without grams or kcal, e.g. "about 1 cup cooked", "about palm-sized", "2 slices", "1 tablespoon", "a small bowl". It must match the grams of the item.
- main_uncertainty: the ONE thing that most limits this estimate and that the user can answer with a single tap from memory. "portion" if the amount on the plate is the main doubt (how much was served, how deep the bowl is, what is under the top layer); "plate" if the size of the plate or bowl is the main doubt (no cutlery, hand or other reference, unusual plate or bowl); "fat" if hidden oil, butter, cream, sauce or dressing is the main doubt; "none" if the plate is clear enough. Most ordinary plates are "none": choose "portion", "plate" or "fat" only when the answer would really change the estimate (well under half of all plates). confidence "high" always has "none".
- amount_visible: false when the amount of food cannot really be seen on the photo: food hidden under other food or under a sauce, a deep bowl, pot, cup or container whose depth or filling height is unknown, stacked, wrapped or filled food (burrito, sandwich, pie), or no way to judge how big the plate or bowl is. Otherwise true: an ordinary plate or bowl where a sauce or mixed dish hides only details, but the amount can still be judged from the plate, bowl or cutlery, is amount_visible true (usually "medium"). When amount_visible is false, do not pretend: confidence is "low", confidence_reason says what cannot be seen, and main_uncertainty is exactly the one question that would help most ("portion", "plate" or "fat", never "none"). Keep the typical amount for what is visible; do not guess higher or lower to make up for what is hidden.
- protein_confidence: how sure the protein estimate is, on its own. Protein is harder to judge on a photo than the amount: it is never higher than confidence. "low" when the protein source cannot be identified or seen (meat, fish, egg, tofu, cheese or legumes mixed into a sauce, stew, filling, minced or covered), when the dish could be made with or without a protein source, or when confidence is "low". "medium" when the protein source is visible but its amount is only roughly judged. "high" only when the protein source and its size are clearly visible.
- Hidden fat: when main_uncertainty is "fat", do not add a guess for hidden fat to the items; the app asks the user. Otherwise the user is not asked about fat: if cooking oil, butter or dressing is likely, add the typical amount for this kind of preparation as its own item (e.g. "cooking oil", household_measure "about 1 teaspoon").
- Never claim more than the photo shows. If you cannot see an ingredient, do not invent it.
- Text only (no photo attached, input is "text"): estimate from the description alone with typical portions for the named amounts; if no amount is given, assume one normal portion and say so in note. confidence is never "high" without a photo and size_anchor is an empty string. mixed_dish and hidden_fat follow the described dish (e.g. "fried", "with sauce"). If the text names no food or drink, set is_food to false.
- gain_tip: one short, friendly, practical idea to add calories or protein to this meal (e.g. "Add a glass of milk: +130 kcal, +7 g protein"). Never suggest restriction, skipping meals, compensation or anything medical. No supplements other than ordinary foods.
- note: one short sentence on what made the estimate uncertain, or an empty string.
- Text only: amount_visible is true when the text names amounts, otherwise false (but no question is asked for text, so main_uncertainty may stay "none").
- Write meal_name, item names, household_measure, size_anchor, confidence_reason, gain_tip and note in ${languageName(language)}. Numbers are plain numbers without units.`,
  userText: (ctx) => {
    const kind = SCAN_KINDS[ctx.scan_kind ?? ""];
    const lines = kind
      ? [kind, ...(ctx.input === "text" ? ["No photo is attached; use the user's text only."] : [])]
      : [ctx.input === "text" ? "Estimate this meal from the user's text. No photo is attached." : "Estimate this meal."];
    if (ctx.description) lines.push(`The user describes it as: "${ctx.description}".`);
    if (ctx.remaining_kcal) lines.push(`Today the user still needs about ${ctx.remaining_kcal} kcal and ${ctx.remaining_protein ?? "?"} g protein; use this only for the tip.`);
    return lines.join("\n");
  },
  // Feste Rechenregeln nach der KI (ohne Mehrkosten): gleiche Posten ergeben gleiche Zahlen, Summe stimmt immer.
  finalize: (result, ctx) => finalizeMeal(result, ctx),
};

/**
 * Weitere Foto-Arten der App (Entscheidung 30.11.2026, Nr. 48, 49, 80). Die App bucht nichts davon ungefragt:
 * Speisekarte und Packungen werden einzeln bestätigt, ein Rezept wird vor dem Speichern geprüft.
 */
export const SCAN_KINDS: Record<string, string> = {
  menu: [
    "Scan kind: menu. The photo shows a restaurant menu, not a plate.",
    "List each dish you can read on the menu as one item (at most 20): the dish name as written, one typical restaurant portion in grams and its nutrients.",
    "These are only suggestions; the user will confirm what they actually ate. Set is_food to true when at least one dish can be read, otherwise false.",
    "confidence is never \"high\" (nothing is on a plate), size_anchor is an empty string, servings is 1, mixed_dish follows the dishes.",
  ].join("\n"),
  products: [
    "Scan kind: products. The photo shows one or more packaged, branded food or drink products.",
    "List each distinct product as its own item (at most 12): brand and product name as printed, one usual serving in grams (or the printed serving size) and its nutrients for that serving, using printed nutrition facts when they are readable.",
    "The user confirms each product separately. Set is_food to true when at least one product can be identified, otherwise false.",
    "size_anchor is \"packaging\" when a printed size was used, otherwise an empty string; servings is 1.",
  ].join("\n"),
  recipe: [
    "Scan kind: recipe. The photo or text shows a recipe (a recipe page, a card, a screenshot or a list of ingredients), not a plate.",
    "List every ingredient of the WHOLE recipe as one item with its amount in grams (convert cups, spoons and pieces to grams) and its nutrients for that amount.",
    "meal_name is the name of the dish. servings is the number of servings the recipe states; if none is stated, estimate a sensible number.",
    "Set is_food to true when ingredients can be read, otherwise false. confidence is never \"high\", size_anchor is an empty string, main_uncertainty is \"none\", gain_tip may be an empty string.",
  ].join("\n"),
};

const LEVELS = ["low", "medium", "high"];

/** Eiweiß-Stufe: gültige Angabe der KI, aber nie höher als die Stufe der Kalorien; ohne Angabe die Stufe der Kalorien. */
export function proteinLevel(protein: unknown, confidence: unknown): string {
  const c = LEVELS.includes(confidence as string) ? (confidence as string) : "low";
  if (!LEVELS.includes(protein as string)) return c;
  return LEVELS.indexOf(protein as string) <= LEVELS.indexOf(c) ? (protein as string) : c;
}

/** Getränke mit Alkohol: dort stimmt 4/4/9 nicht (Alkohol hat 7 kcal/g), die kcal der KI bleiben. */
const ALCOHOL = /\b(beer|bier|wine|wein|sekt|prosecco|champagne|cocktail|vodka|wodka|whisk(e)?y|rum|gin|likör|liqueur|schnaps|aperol|spritz|cider|radler)\b/i;

const round = (v: unknown, step: number) => {
  const n = typeof v === "number" && Number.isFinite(v) ? Math.max(0, v) : 0;
  return Math.round(n / step) * step;
};

/**
 * Nachschritt: Gramm auf 10 g, Nährwerte auf 1 g, kcal je Posten aus Eiweiß/Kohlenhydraten/Fett (4/4/9) auf 5 kcal,
 * Summe = Posten. Kein Essen → alles null und kein Tipp.
 */
export function finalizeMeal(raw: unknown, ctx: Record<string, string> = {}): unknown {
  const r = raw as any;
  if (!r || typeof r !== "object") return raw;
  if (typeof r.size_anchor !== "string") r.size_anchor = "";
  r.size_anchor = r.size_anchor.trim();
  // Portionen nur beim Rezept (1 bis 20, ganze Zahl), sonst immer 1.
  const servings = typeof r.servings === "number" && Number.isFinite(r.servings) ? Math.round(r.servings) : 1;
  r.servings = ctx.scan_kind === "recipe" ? Math.min(Math.max(servings, 1), 20) : 1;
  if (!r.is_food) {
    r.main_uncertainty = "none";
    r.protein_confidence = proteinLevel(r.protein_confidence, r.confidence);
    r.items = [];
    r.total = { kcal: 0, protein_g: 0, carbs_g: 0, fat_g: 0 };
    r.gain_tip = "";
    return r;
  }
  const items = Array.isArray(r.items) ? r.items : [];
  for (const it of items) {
    it.grams = round(it.grams, 10);
    if (typeof it.household_measure !== "string") it.household_measure = "";
    it.protein_g = round(it.protein_g, 1);
    it.carbs_g = round(it.carbs_g, 1);
    it.fat_g = round(it.fat_g, 1);
    const fromMacros = 4 * it.protein_g + 4 * it.carbs_g + 9 * it.fat_g;
    it.kcal = ALCOHOL.test(String(it.name ?? "")) ? round(it.kcal, 5) : round(fromMacros, 5);
  }
  // Ohne gültige Angabe (z. B. anderer Anbieter) entscheidet die App nach hidden_fat wie bei älteren Antworten.
  if (!["portion", "plate", "fat", "none"].includes(r.main_uncertainty)) delete r.main_uncertainty;
  // Teller-Foto (keine weitere Foto-Art, kein Text): Menge nicht sichtbar → „low“ (nichts vortäuschen).
  const platePhoto = !ctx.scan_kind && ctx.input !== "text";
  if (platePhoto && r.amount_visible === false) r.confidence = "low";
  // Ohne Größenbezug nie "high" (G-15-Hebel 2). Speisekarte und Rezept zeigen keinen Teller: nie "high".
  if (r.confidence === "high" && r.size_anchor === "") r.confidence = "medium";
  if (r.confidence === "high" && (ctx.scan_kind === "menu" || ctx.scan_kind === "recipe")) r.confidence = "medium";
  if (r.confidence === "high") r.main_uncertainty = "none";
  // Genau eine Rückfrage bei „low“ auf dem Teller-Foto: ohne eigene Wahl die Portion (wie die App seit Fassung 2).
  if (platePhoto && r.confidence === "low" && (r.main_uncertainty === "none" || r.main_uncertainty === undefined)) {
    r.main_uncertainty = "portion";
  }
  // Eiweiß-Sicherheit: fehlt sie, gilt die Stufe der Kalorien; höher als die Kalorien geht nie.
  r.protein_confidence = proteinLevel(r.protein_confidence, r.confidence);
  if (items.length > 0) {
    const sum = (k: string) => items.reduce((a: number, it: any) => a + (it[k] ?? 0), 0);
    r.total = { kcal: sum("kcal"), protein_g: sum("protein_g"), carbs_g: sum("carbs_g"), fat_g: sum("fat_g") };
  }
  return r;
}
