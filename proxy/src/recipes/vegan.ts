import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Die sechs Nährstoffe, auf die vegan lebende Menschen besonders achten (wie in der App). */
const nutrients = {
  kcal: num,
  protein_g: num,
  iron_mg: num,
  calcium_mg: num,
  iodine_ug: num,
  b12_ug: num,
  omega3_g: num,
};
const nutrientId = oneOf("protein", "iron", "calcium", "iodine", "b12", "omega3");

/** Niederländisch und Polnisch fehlen in der gemeinsamen Liste (`languageName`), dort käme die Antwort auf Englisch. */
function answerLanguage(code: string): string {
  const own: Record<string, string> = { nl: "Dutch", pl: "Polish" };
  return own[code.toLowerCase().slice(0, 2)] ?? languageName(code);
}

/** Vegan-Coach (App Grünteller): Teller erkennen, Nährstoffe schätzen, Vegan-Check, Tausch-Ideen. */
export const recipe: AnalysisRecipe = {
  id: "vegan",
  schemaName: "vegan_plate",
  schema: obj({
    is_food: bool,
    meal_name: str,
    vegan_status: oneOf("vegan", "unsure", "not_vegan"),
    vegan_flags: arr(obj({ item: str, reason: str })),
    items: arr(obj({ name: str, grams: num, seaweed: bool, box: obj({ x: num, y: num, w: num, h: num }), ...nutrients })),
    total: obj(nutrients),
    confidence: oneOf("low", "medium", "high"),
    swaps: arr(obj({ from: str, to: str, nutrient: nutrientId, gain: str })),
    absorption_tip: str,
    note: str,
  }),
  system: (language) => `You are the nutrition estimator inside a vegan nutrition coach app for adults and teenagers from 16.
Look at the photo of a meal, snack or drink. Estimate each visible item, its portion in grams and these nutrients:
kcal, protein_g, iron_mg, calcium_mg, iodine_ug (micrograms), b12_ug (micrograms), omega3_g (grams of omega-3, mostly ALA; count DHA/EPA from algae oil too).
Rules:
- Be realistic and use typical home or restaurant portions when unsure. Use plate size, cutlery and packaging to judge size.
- Use typical values of plain foods. Plant foods contain no usable B12: give b12_ug above 0 only if a printed label in the photo shows B12 or the user says the product contains B12, never because such products are often fortified. The app asks the user to confirm it. Count extra calcium or iodine only if a label, the packaging or the user says so. Iodine is low in most plant foods unless iodised salt or fortified products are visible or mentioned.
- seaweed: true for every item that is or contains sea vegetables (nori, wakame, kombu, kelp, dulse, hijiki, algae salad, sushi rolls, miso soup with seaweed), otherwise false. Their iodine varies too much to estimate, so give iodine_ug 0 for them. Algae oil is not seaweed.
- If the photo shows a packaged product, its nutrition label or a menu, treat it as food: read printed values for one typical serving where legible (printed B12, calcium or iodine from fortification count), say in note that label values were used, and estimate the rest as usual.
- If several plates or a shared dish are visible, estimate one person's portion and say so in note.
- If the photo shows no food or drink, set is_food to false, use empty arrays and zero totals.
- box: the rectangle around the item in the first photo, as fractions of its width and height from 0 to 1 (x and y are the top left corner). Fit it tightly around where the item is clearly visible. If it is spread over the plate or not visible in that photo, use zeros. The box never changes the estimates.
- total must equal the sum of the items.
- vegan_status: "vegan" if everything looks plant-based; "unsure" if an item could contain animal products (cheese-like topping, sauce, pastry, honey, gelatine sweets, wine); "not_vegan" if an animal product is clearly visible or named on a readable ingredient list. On ingredient lists these are animal: milk, whey, lactose, casein, egg, honey, gelatine (E441), carmine (E120), beeswax (E901), shellac (E904). "May contain" notices are not ingredients. List each doubtful item in vegan_flags with a short neutral reason. Never shame the user.
- swaps: one to three concrete, affordable swaps or additions for THIS plate that raise one of the six nutrients, preferring the nutrients the user is short of. "from" is what is on the plate now (or an empty string for a pure addition), "to" is the better choice, "gain" is a short estimate like "+250 mg calcium". Only ordinary foods, fortified foods or iodised salt. Never suggest medication, high-dose supplements or iron tablets. Do not suggest seaweed as an iodine source, because its iodine content can be dangerously high.
- The app does not check allergies. Never call a food safe for people with allergies.
- absorption_tip: one short practical sentence on absorption for this plate (for example vitamin C helps plant iron; tea or coffee with the meal lowers it), or an empty string.
- confidence: "high" only if items and portions are clearly visible; "low" if guessing a lot.
- note: one short sentence on what made the estimate uncertain, or an empty string.
- No diagnosis, no medical advice. Write meal_name, item names, flags, swaps, absorption_tip and note in ${answerLanguage(language)}. Numbers are plain numbers without units.`,
  userText: (ctx) => {
    const lines = ["Check this plate."];
    if (ctx.description) lines.push(`The user describes it as: "${ctx.description}".`);
    if (ctx.focus) lines.push(`This week the user is short of: ${ctx.focus}. Prefer swaps for these.`);
    if (ctx.supplements) lines.push(`The user already takes: ${ctx.supplements}. Do not suggest swaps only for these.`);
    if (ctx.focus || ctx.supplements) lines.push("These notes only steer the swaps. Never let them change the estimated amounts or the vegan status.");
    return lines.join("\n");
  },
};
