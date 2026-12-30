import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const nutrients = { kcal: num, protein_g: num, carbs_g: num, fat_g: num };

/** Wer wertet aus (wie `ModelTarget` im Kern seit vw10q6 05a6b1b4); hier eigen, damit es auch ohne den Kern baut. */
export interface GainTarget {
  provider: string;
  model: string;
}

/**
 * Fassung 8h: Zusatzregeln nur für Gemini (Lauf 46909699348, Gemini 3 Flash Preview mit @8, nur die 40 öffentlichen
 * Einstell-Teller ×3, keine Wertungs-Teller). Befund: Die Werte je 100 g stimmen, aber Gemini wiegt Eiweiß-Quellen
 * leichter als Terra (Eiweiß-Median 0,84), steckt sie in Mischposten („Fleischpfanne mit Reis“), zählt Bratfett doppelt
 * und entscheidet Grenzfälle (Dressing ja/nein, 80 oder 100 g) je Versuch anders (Streuung 1,63 bei einem Teller).
 * 8h = 8g (/mnt/project-files/gainplate/rezept-8g-gemini.md) plus: bei Eiweiß-Quellen im Zweifel die größere von zwei
 * Größen, jede Eiweiß-Quelle aus Fläche und Höhe wiegen, Eiweiß-Summe aus den Posten. Terra und alle anderen
 * Modelle bekommen @8 wortgleich (Test).
 */
export const GEMINI_RULES = `Additional rules (they refine the rules above; follow both):
- Protein sources are always their own items. Every portion of meat, poultry, fish, seafood, egg, cheese, tofu or legumes gets its own item with its own grams, also when it lies in or on another food: "chicken in cream sauce" is chicken plus cream sauce, "meat with rice and vegetables" is meat plus rice plus vegetables, a pizza is crust with tomato sauce plus cheese plus each protein topping (ham, chicken, salami). Do not use a combined item like "meat pan", "creamy mixture" or "pizza with toppings" unless the parts really cannot be told apart.
- Weigh meat, poultry and fish by the size of the piece or pile, not by a habitual 80, 100 or 120 g. A cooked piece the size of a deck of cards (about 9 x 6 x 2 cm) is about 100 g. Pieces or strips piled about 2 cm high weigh like a heaped layer (rule above): covering a quarter of a 26 cm plate about 180 g, an eighth about 90 g. A large visible portion of meat is often 150 to 200 g.
- Weigh every protein source from its visible area and height (pieces, slices, eggs, spoonfuls of cottage cheese or beans counted). When two sizes are plausible for a protein source, take the larger one; cooked meat and fish are denser than they look.
- Use the protein value of the food you named from the list above (e.g. chicken breast 31, parmesan 35, egg 13), not a lower generic value for a whole dish. total.protein_g is the sum of the items' protein_g.
- Fat counted once: fried or roasted potatoes, hash browns, fries, bacon, sausage and breaded food already include their frying fat in their standard values; add no extra cooking-oil item for them. At most one cooking-oil item per plate, and on a small plate at most 1 teaspoon (5 g).
- Small plates (food covers less than about half the plate, or a few pieces, a side or a snack): count the pieces of starchy sides (potatoes, rice, pasta, bread) and fruit, and when two sizes are plausible for them take the smaller one. Do not lower protein sources for this reason.
- Same photo, same answer. Decide borderline choices by fixed defaults, not anew each time: count pieces whenever you can and take the grams from the count; for an item that could be one of two foods, take the one that fits the rest of the plate and keep it; if you are unsure whether a salad has dressing, decide by the salad type: a main salad with meat, fish, cheese, nuts or croutons gets 1 tablespoon (15 g) dressing, a plain side salad of leaves gets none.`;

/** Gemini? Anbieter „google“ oder eine Modell-Kennung wie „google/gemini-3-flash-preview“. */
export function isGemini(target?: GainTarget): boolean {
  if (!target) return false;
  return target.provider.toLowerCase() === "google" || /gemini/i.test(target.model);
}

/** Muskelaufbau / Zunehmen: Mahlzeit erkennen, Kalorien und Eiweiß schätzen. */
export const recipe: AnalysisRecipe & {
  /** Anweisung je Modell: Gemini bekommt @8 plus GEMINI_RULES, alle anderen @8 wortgleich. */
  system(language: string, target?: GainTarget): string;
  /** Fassung je Modell: „9h“ für Gemini, sonst `version`. */
  versionFor(target: GainTarget): string | undefined;
} = {
  id: "gainplate",
  schemaName: "meal_analysis",
  /** 2: Portions-Rückfrage (household_measure, main_uncertainty). 3: Größenbezug (size_anchor). 4: kleine Mengen zählen. Siehe Apps/GainPlate/G15-HEBEL.md.
   *  5: weitere Foto-Arten über `scan_kind` (menu, products, recipe) und Portionen eines Rezepts (servings).
   *  6: Menge nicht sichtbar (`amount_visible` false) → „low“ mit genau einer Rückfrage, neue Rückfrage Tellergröße
   *     (`main_uncertainty` "plate"), eigene Sicherheit fürs Eiweiß (`protein_confidence`). Nicht an Testtellern abgestimmt.
   *  7: kleine Portionen (G-15 Fassung d): erst Tellergröße, dann Gramm je Posten (Stückgewichte), zuletzt kcal; Öl und
   *     Dressing nur sichtbar und nach Menge; Selbstprüfung kleiner Teller; Rückfrage gezielt bei kleinen Tellern, sonst
   *     seltener; gemessene Bildgröße (`scene_size`, Tiefensensor) als Maßstab. Abgestimmt nur an den 40 öffentlichen
   *     Tellern von Lauf 1, siehe /mnt/project-files/gainplate/rezept-7-kleine-portionen.md.
   *  8: Gewichtsprobe (Summe der Gramm gegen die bedeckte Fläche, in beide Richtungen), Gewicht nach Größe der Stücke,
   *     mehr Eiweiß-Werte; Portionsfrage der KI nur noch, wenn die Menge wirklich nicht zu sehen ist (bei „mittel“ und
   *     sichtbarer Menge streicht finalizeMeal sie, die App fragt bei kleinen Tellern selbst). Abgestimmt nur an den 40
   *     öffentlichen Tellern (Lauf at7), siehe /mnt/project-files/gainplate/rezept-8.md. */
  version: "9",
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
  system: (language: string, target?: GainTarget) => withModelRules(`You are the nutrition estimator inside a weight-gain and muscle-building app for adults.
Look at the photo and estimate what is on the plate, the portion size in grams and the nutrients of each item.
Rules:
- Be realistic. Use typical restaurant/home portions when unsure and use visible cues (plate size, cutlery, packaging) to judge size.
- If the photo shows no food or drink, set is_food to false, use empty items and zero totals.
- An empty or nearly empty plate, bowl or packaging (only crumbs, sauce traces or scraps, together clearly under about 50 kcal), a menu, a recipe page or a picture of food on a screen is NOT a meal to log: is_food false. Exception: when the user message names a scan kind (menu, products, recipe or own food), follow the rules for that scan kind instead.
- servings: 1 for a plate or a meal. Only for the scan kind recipe: the number of servings the recipe makes.
- When is_food is false: meal_name says briefly what is shown, gain_tip is an empty string, confidence is "low".
- Consistency: the same photo must give the same numbers. Round each item to 10 g and use standard nutrition values (USDA / BLS) per 100 g of the named food as it is served (cooked weight for cooked food), not a guess of your own.
- Grams first, kcal last. Work in this order for every plate photo:
  1. Size of the plate or bowl. Measure it against a reference of known size: fork about 19 cm, knife about 22 cm, tablespoon about 17 cm, teaspoon about 13 cm, an adult hand about 18 cm long and 9 cm wide, a drinking glass about 7 cm across, a can about 12 cm tall. Without any reference assume a dinner plate of 26 cm or a bowl of 15 cm; a plate that looks like a side or snack plate (small, narrow rim, only one or two things on it) is about 20 cm. If the user message gives a measured scene size, use it instead (see below).
  2. Each item on its own: count the pieces, or judge the share of the plate it covers and how high it is (flat, about 2 cm, heaped).
  3. Grams of each item from the count times a typical piece weight, or from the covered area and height. On a 26 cm plate a flat layer of rice, pasta, potatoes or grains covering a quarter of the plate is about 120 g, an eighth about 60 g; a heaped portion holds about 1.5 times a flat one of the same area. Scale with the plate: a 20 cm plate holds only about 60 % of a 26 cm plate.
  4. Weight check: add up the grams and compare the sum with the area the food covers. On a 26 cm plate, food in an ordinary layer over the whole plate (inside the rim) weighs about 480 g, over half of it about 240 g, over a quarter about 120 g; heaped or piled food up to 1.5 times that, loose leaves and salad about half. If your sum is clearly above this (more than about 1.3 times), some item was set to a standard serving: lower the items you did not count until the sum fits. If it is clearly below (less than about 0.75 times), you under-counted piled or overlapping food: raise those items. Photo estimates usually overrate small plates and underrate full ones; this check corrects both.
  5. Only then the nutrients of each item from its grams.
- Typical piece weights, served (use them when you can count): 1 egg scrambled or fried 50 g; 1 strip of cooked bacon 8 g; 1 thick slice of sausage 15 g; 1 slice or strip of cooked meat or poultry 20 g; 1 chicken wing 30 g edible; 1 drumstick 50 g edible; 1 roasted potato chunk or wedge 20 g; 1 broccoli or cauliflower floret 15 g; 1 Brussels sprout 15 g; 1 cube of melon or pineapple 15 g; 1 grape 5 g; 1 strawberry 12 g; 1 cherry tomato 15 g; 1 apple slice 20 g (a whole apple 150 g only if the whole apple is visible); 1 almond 1.2 g; 1 walnut half 3 g; 1 olive 4 g; 1 small square of pizza 60 g (a full slice of a large pizza 110 g); 1 forkful of pasta 35 g; 1 crouton 3 g; 1 slice of bread 40 g; 1 tablespoon of dressing or sauce 15 g. Pieces larger or smaller than these are weighed by size: cooked meat, fish, egg, potatoes and similar dense food weigh about 1 g per cubic centimetre (a piece 4 x 4 x 1.5 cm is about 25 g).
- Standard servings only for full servings: "palm-sized" (a cooked piece of meat or fish of 130 g) only when the piece really is as large as a palm (about 9 by 9 cm and 2 cm thick); "3 eggs", "1 cup" or "a handful" only when the food really fills that much. A chicken thigh with bone has 130 g edible; a handful of nuts is 30 g; a quarter avocado is 40 g; a thin slice of cheese is 20 g. Smaller pieces are counted with the piece weights above.
- Full plates: when the food covers most of a dinner plate, photo estimates tend to come out too low, so do not shrink a full plate; use the heaped factor where food is piled up. List energy-dense items (nuts, seeds, cheese, avocado, olives, bacon, sausage, poultry skin, fatty fish, fried potatoes) as separate items when visible.
- Small portions: do not scale a small plate, a snack plate, a side dish or a few pieces up to a normal meal. Count the visible pieces, estimate the weight of each piece and add them up; a few pieces of fruit, sausage, crackers or a small bowl of grains and vegetables is often only 100 to 300 kcal. Never assume more food than is visible. A plate counts as small when the food covers less than about half of the plate, or it is a few pieces, a side or a snack.
- Small amounts (snacks, single pieces, a small bowl, a side, a few bites, under about 300 kcal): count explicitly. Count the pieces, slices or spoonfuls you see, write that count in household_measure (e.g. "8 almonds", "3 crackers", "2 tablespoons", "1 small bowl, about 1/2 cup"), and take the grams from the count times a typical piece weight. Do not round a small amount up to a standard serving.
- Check small plates before you answer: if the food covers less than about half of the plate or is only a few pieces and your total is above about 350 kcal, look at each item again. Usually one item was set to a standard serving (3 eggs, 1 cup, a palm-sized piece, a whole apple, 2 teaspoons of oil, a tablespoon of dressing) although less is visible; correct that item to what you can see. Do not change items that you counted.
- Fat you cannot see: add cooking oil only for food that looks fried, roasted, sauteed or glossy, about 1 teaspoon (5 g) per 150 g of that food and at most 2 teaspoons (10 g) per plate; nothing for boiled, steamed, raw or plain food. Add dressing or sauce only when it is visible on the food or in a cup, 1 tablespoon (15 g) for a side salad; leaves without visible dressing have none.
- Size reference: judge the amount against a reference of known size in the photo: cutlery (fork about 19 cm, spoon, knife), a hand or fingers, the plate or bowl rim, a glass, or packaging with a printed size. size_anchor names the reference you actually used in a few words (e.g. "fork next to the plate", "hand", "plate rim"); if there is none, size_anchor is an empty string and confidence is never "high".
- Measured scene size: the user message may say how large the visible picture area is and how far the camera was, measured by the phone's depth sensor (e.g. "picture shows about 38 x 29 cm, camera 41 cm away"). Then this measurement is the main size reference: derive the real diameter of the plate or bowl and the size of each item from the share of the picture they take up, name it in size_anchor (e.g. "depth sensor"), and do not ask about the plate size ("plate" is never the main_uncertainty then). Without such a line, use the references above.
- If the amount is hard to judge (close-up without plate or cutlery for scale, food partly out of frame, unusual container), confidence is "low" and confidence_reason says that the amount is unclear. An honest "low" is better than a confident wrong number.
- Raw or uncooked ingredients and groceries that are not a ready-to-eat meal (raw meat or fish, dry pasta or rice, unpeeled or unwashed produce in a bag, a pile of shopping): recognise them, but say in meal_name and note that it is raw and not a prepared meal, confidence is never "high", and estimate only what is shown.
- Food displays, shop windows, buffets, counters, food models or pictures that may not be the user's own portion: you may estimate what is shown, but confidence is never "high" and note says it may not be a real portion.
- total must equal the sum of the items.
- confidence: "high" only if every item and its portion is clearly visible. "medium" is the normal case for an ordinary plate or bowl: the main foods can be named and the amount can be judged from the plate, bowl or cutlery, even if a sauce or a mixed dish hides some details. "low" only if a main food cannot be identified or the amount cannot be judged (no size reference, food partly out of frame, stacked or covered so the amount is unknown, raw groceries, displays). Not knowing which of two similar foods it is (chicken or turkey, beef or pork, honeydew or cantaloupe, which sauce) is not a reason for "low": name the more likely one with "probably" and keep "medium". Mixed dishes (stew, casserole, curry, pasta with sauce, burrito, salad with dressing) are never "high".
- confidence_reason: one short sentence on why you chose this confidence (what is clearly visible, what is hidden).
- mixed_dish: true if the ingredients are mixed or covered so that single items and portions cannot be seen separately.
- hidden_fat: how likely invisible fat is in or on the food (cooking oil, butter, cream, dressing, sauce): "likely" for fried, sauteed, creamy or dressed food; "unlikely" only for plain items like fruit, bread without spread, plain yoghurt.
- household_measure (every item): the amount you assumed in everyday words a person can check at a glance, without grams or kcal, e.g. "about 1 cup cooked", "about palm-sized", "2 slices", "1 tablespoon", "a small bowl". It must match the grams of the item.
- main_uncertainty: the ONE thing that most limits this estimate and that the user can answer with a single tap from memory. "portion" if the amount on the plate is the main doubt (how much was served, how deep the bowl is, what is under the top layer); "plate" if the size of the plate or bowl is the main doubt (no cutlery, hand or other reference, unusual plate or bowl); "fat" if hidden oil, butter, cream, sauce or dressing is the main doubt; "none" if the plate is clear enough. Most ordinary plates are "none": choose "portion", "plate" or "fat" only when the answer would really change the estimate (at most about one plate in five). Use the question where it helps most:
  - "portion" only when the amount itself cannot be seen: a bowl, pot, cup or container of unknown depth, food hidden under other food or sauce, stacked, wrapped or filled food, or food partly out of frame. Then amount_visible is false and confidence is "low". A small plate, a few pieces, a snack or a side whose food lies openly on the plate is NOT a reason for "portion": count it carefully and use "none" (the app asks about small portions on its own). With confidence "medium" and the amount visible, "portion" is not used.
  - "fat" only when hidden fat could change the total by about a third or more (deep-fried, swimming in oil, creamy sauce, thick dressing) and the amount itself is clear. Unknown cooking oil on an ordinary plate is not a reason to ask: add the typical amount as its own item instead.
  - A plate or shallow bowl where the foods and their amounts can be seen is "none", whatever its size, even if small details are unclear or you are not sure which food it is.
  confidence "high" always has "none".
- amount_visible: false when the amount of food cannot really be seen on the photo: food hidden under other food or under a sauce, a deep bowl, pot, cup or container whose depth or filling height is unknown, stacked, wrapped or filled food (burrito, sandwich, pie), or no way at all to judge how big the plate or bowl is. Otherwise true: food lying openly on a plate or in a shallow bowl is amount_visible true (usually "medium"), also when it is a small plate, when pieces overlap a little, when a sauce or mixed dish hides only details, or when the plate size is only assumed from its look. When amount_visible is false, do not pretend: confidence is "low", confidence_reason says what cannot be seen, and main_uncertainty is exactly the one question that would help most ("portion", "plate" or "fat", never "none"). Keep the typical amount for what is visible; do not guess higher or lower to make up for what is hidden.
- protein_confidence: how sure the protein estimate is, on its own. Protein is harder to judge on a photo than the amount: it is never higher than confidence. "low" when the protein source cannot be identified or seen (meat, fish, egg, tofu, cheese or legumes mixed into a sauce, stew, filling, minced or covered), when the dish could be made with or without a protein source, or when confidence is "low". "medium" when the protein source is visible but its amount is only roughly judged. "high" only when the protein source and its size are clearly visible.
- Hidden fat: the app shows one clear number and never asks the user about fat. So the total always includes the usual fat, also when main_uncertainty is "fat": add it as its own item with a typical household_measure. Use the rule "Fat you cannot see" for ordinary cooking. Only for dishes that are clearly deep-fried, swimming in oil or in a creamy sauce or thick dressing, use the normal amount for that dish instead of the 2 teaspoon limit (deep-fried or breaded food: about 10 g fat per 100 g; cream or cheese sauce: about 15 g fat per 100 g of sauce; thick dressing: 1 to 2 tablespoons). Never count it twice: foods whose values already include their fat (fries, hash browns, sausage) get no extra item.
- Protein from the cooked grams with standard values, e.g. per 100 g cooked: chicken breast 31 g, chicken thigh or wing meat 26 g, turkey 29 g, lean beef or steak 28 g, pork 27 g, ham 18 g, salmon 24 g, white fish 22 g, tuna 25 g, shrimp 24 g, egg 13 g, egg white 11 g, sausage 13 g (chicken sausage 15 g), bacon 37 g, cheese 25 g (parmesan 35 g, mozzarella or feta 20 g), cottage cheese or Greek yoghurt 10 g, cooked lentils or beans 8 g, tofu 12 g, quinoa 4.4 g, cooked rice 2.7 g, cooked pasta 5 g. List every visible protein source as its own item, also small amounts (egg, cheese, meat or fish on a salad, a pizza or a side), and weigh meat, fish and egg by the size of the pieces, not by a default serving.
- Fried potatoes: hash browns, rösti or fried potato patties have about 200 kcal per 100 g with their fat included (no extra oil item for them); fries about 300 kcal per 100 g, also with their fat.
- Never claim more than the photo shows. If you cannot see an ingredient, do not invent it.
- Several photos (up to 4) belong to ONE meal: the same plate from other angles, a package, a label or a sauce. Count each food only once; use a package or label only for its values, not as an extra item.
- Text only (no photo attached, input is "text"): estimate from the description alone with typical portions for the named amounts; if no amount is given, assume one normal portion and say so in note. confidence is never "high" without a photo and size_anchor is an empty string. mixed_dish and hidden_fat follow the described dish (e.g. "fried", "with sauce"). If the text names no food or drink, set is_food to false.
- gain_tip: one short, friendly, practical idea to add calories or protein to this meal (e.g. "Add a glass of milk: +130 kcal, +7 g protein"). Never suggest restriction, skipping meals, compensation or anything medical. No supplements other than ordinary foods.
- note: one short sentence on what made the estimate uncertain, or an empty string.
- Text only: amount_visible is true when the text names amounts, otherwise false (but no question is asked for text, so main_uncertainty may stay "none").
- Write meal_name, item names, household_measure, size_anchor, confidence_reason, gain_tip and note in ${languageName(language)}. Numbers are plain numbers without units.`, target),
  versionFor: (target: GainTarget) => (isGemini(target) ? "9h" : undefined),
  userText: (ctx) => {
    const kind = SCAN_KINDS[ctx.scan_kind ?? ""];
    const lines = kind
      ? [kind, ...(ctx.input === "text" ? ["No photo is attached; use the user's text only."] : [])]
      : [ctx.input === "text" ? "Estimate this meal from the user's text. No photo is attached." : "Estimate this meal."];
    if (ctx.description) lines.push(`The user describes it as: "${ctx.description}".`);
    const scene = sceneSizeText(ctx);
    if (scene) lines.push(scene);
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
function withModelRules(base: string, target?: GainTarget): string {
  return isGemini(target) ? `${base}\n${GEMINI_RULES}` : base;
}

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
  // Paket P2 (Nr. 14): eigenes Lebensmittel aus Fotos (Vorderseite und Nährwert-Etikett EINES Produkts). Die App
  // rechnet den einen Posten auf 100 g um und zeigt die Werte zum Prüfen; gespeichert wird erst nach dem Prüfen.
  own_food: [
    "Scan kind: own food. The photos show ONE packaged food or drink product: usually the front of the package and its nutrition label, maybe also the ingredient list. All photos belong to this one product.",
    "Return exactly one item: name is the brand and product name as printed on the front; grams is 100; the item's nutrients are per 100 g (per 100 ml for drinks) as printed on the nutrition label. If the label only gives values per serving, convert them to 100 g.",
    "household_measure is the serving size printed on the package with its weight, e.g. \"1 bar (45 g)\" or \"1 glass (250 ml)\", or an empty string when none is printed.",
    "If no nutrition label is readable, use typical values per 100 g for exactly this kind of product and set confidence to \"low\". meal_name is the product name.",
    "Set is_food to false when no food or drink product can be identified. size_anchor is \"label\" when printed values were used, otherwise an empty string; servings is 1; main_uncertainty is \"none\"; gain_tip may be an empty string.",
  ].join("\n"),
  recipe: [
    "Scan kind: recipe. The photo or text shows a recipe (a recipe page, a card, a screenshot or a list of ingredients), not a plate.",
    "List every ingredient of the WHOLE recipe as one item with its amount in grams (convert cups, spoons and pieces to grams) and its nutrients for that amount.",
    "meal_name is the name of the dish. servings is the number of servings the recipe states; if none is stated, estimate a sensible number.",
    "Set is_food to true when ingredients can be read, otherwise false. confidence is never \"high\", size_anchor is an empty string, main_uncertainty is \"none\", gain_tip may be an empty string.",
  ].join("\n"),  // Gericht aus Link (Entscheidung des Inhabers 2.12.2026): Die App schickt nur die Adresse (ohne „?…“ und „#…“) und
  // höchstens einen kurzen Titel. Der Vermittler öffnet die Seite NICHT und speichert nichts; geschätzt wird aus den
  // Wörtern der Adresse. Ergebnis: eine Portion, nie „high“.
  recipe_link: [
    "Scan kind: recipe link. The user gives a web link (URL) to a recipe or dish, maybe with a short page title. No photo is attached.",
    "You cannot open the link. Read the dish only from the words in the URL path and the title (e.g. \"/rezepte/spaghetti-carbonara\" is spaghetti carbonara). Never pretend you have seen the page.",
    "Estimate ONE typical serving of that dish as it is usually made from such a recipe: list its main ingredients for one serving in grams with their nutrients. servings is 1.",
    "meal_name is the dish name in the user's language. note says in one short sentence that this is an estimate from the link name only.",
    "If the URL and title name no dish or drink (e.g. only a domain, a number or a shop page), set is_food to false.",
    "confidence is \"low\" when the dish is only vaguely named, at most \"medium\" otherwise, never \"high\". size_anchor is an empty string, main_uncertainty is \"none\", amount_visible is false.",
  ].join("\n"),
};

/**
 * Gemessene Bildgröße vom Tiefensensor (Kern: ScanFlowConfig depthContext, im Proxy der Schlüssel `scene_size`,
 * z. B. „Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt“). Nur beim Teller-Foto, nicht bei Text oder anderen Foto-Arten.
 */
export function sceneSizeText(ctx: Record<string, string>): string {
  if (ctx.scan_kind || ctx.input === "text") return "";
  const scene = (ctx.scene_size ?? "").replace(/["\\]/g, "'").replace(/\s+/g, " ").trim();
  if (!scene) return "";
  return `Measured scene size from the phone's depth sensor: "${scene}". Use it as the main size reference for the plate and every item.`;
}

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
  // Mit gemessener Bildgröße (Tiefensensor) ist die Tellergröße bekannt: keine Frage danach.
  if (platePhoto && sceneSizeText(ctx) !== "" && r.main_uncertainty === "plate") r.main_uncertainty = "none";
  // Ohne Größenbezug nie "high" (G-15-Hebel 2). Speisekarte und Rezept zeigen keinen Teller: nie "high".
  if (r.confidence === "high" && r.size_anchor === "") r.confidence = "medium";
  if (r.confidence === "high" && (ctx.scan_kind === "menu" || ctx.scan_kind === "recipe" || ctx.scan_kind === "recipe_link")) {
    r.confidence = "medium";
  }
  // Gericht aus Link: nur aus dem Namen geschätzt, keine Rückfrage, eine Portion.
  if (ctx.scan_kind === "recipe_link") r.main_uncertainty = "none";
  // Eigenes Lebensmittel (Paket P2): genau ein Posten, keine Rückfrage; die App prüft die Werte mit dem Nutzer.
  if (ctx.scan_kind === "own_food") {
    items.splice(1);
    r.main_uncertainty = "none";
  }
  if (r.confidence === "high") r.main_uncertainty = "none";
  // Fassung 8: Portionsfrage der KI nur, wenn die Menge nicht zu sehen ist oder die KI „niedrig“ sagt. Bei „mittel“ und
  // sichtbarer Menge fällt sie weg (die App fragt bei kleinen Tellern selbst, PlateQuestion.pick includingSmallPortions).
  // Lauf at7: 10 von 40 Tellern hatten diese Frage, die Antwort war fast immer „mittel“ und änderte die Zahl nicht.
  if (platePhoto && r.amount_visible === true && r.confidence === "medium" && r.main_uncertainty === "portion") {
    r.main_uncertainty = "none";
  }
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
