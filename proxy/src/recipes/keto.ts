import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const macros = { net_carbs_g: num, fiber_g: num, protein_g: num, fat_g: num, kcal: num };

type Item = Record<string, unknown> & { net_carbs_g?: number; label_carbs_g?: number; label_sugar_alcohols_g?: number; fiber_g?: number };

/**
 * Netto-Kohlenhydrate vom Etikett, je Art des Etiketts:
 * - "available" (EU, Vereinigtes Königreich, Schweiz, Australien): „Kohlenhydrate“ sind dort schon ohne Ballaststoffe
 *   angegeben (Verordnung (EU) Nr. 1169/2011, Anhang I). Ballaststoffe noch einmal abzuziehen, macht den Wert zu niedrig.
 * - "total" (USA, Kanada): „Total Carbohydrate“ enthält die Ballaststoffe, also abziehen.
 * Mehrwertige Alkohole stecken in beiden Arten im Kohlenhydrat-Wert.
 */
export function labelNetCarbs(kind: string, carbs: number, fiber: number, sugarAlcohols: number): number {
  const net = carbs - (kind === "total" ? fiber : 0) - sugarAlcohols;
  return Math.max(Math.round(net * 10) / 10, 0);
}

const amount = (value: unknown): number => (typeof value === "number" && Number.isFinite(value) ? Math.max(value, 0) : 0);

/** Keto und Low-Carb: Mahlzeit erkennen, Netto-Kohlenhydrate je Bestandteil schätzen, Low-Carb-Tausch vorschlagen. */
export const recipe: AnalysisRecipe = {
  id: "keto",
  schemaName: "keto_meal",
  version: "2",
  schema: obj({
    is_food: bool,
    meal_name: str,
    items: arr(obj({ name: str, grams: num, ...macros, label_carbs_g: num, label_sugar_alcohols_g: num, main_carb_source: bool, basis: str })),
    total: obj(macros),
    swaps: arr(obj({ item: str, swap_to: str, item_short: str, swap_short: str, new_net_carbs_g: num, reason: str })),
    hidden_carbs: arr(str),
    hidden_question: str,
    from_label: bool,
    label_kind: oneOf("none", "available", "total"),
    keto_rating: oneOf("keto", "low_carb", "high_carb"),
    confidence: oneOf("low", "medium", "high"),
    note: str,
  }),
  system: (language) => `You are the carb estimator inside a keto and low-carb diary app for adults.
Look at the photo and estimate every visible item, its portion in grams and its NET carbohydrates (carbohydrates without fiber; sugar alcohols such as erythritol count as 0), fiber, protein, fat and kcal.
Rules:
- Be realistic. Use typical home/restaurant portions when unsure; judge size from plate, cutlery and packaging. Read nutrition labels when visible.
- If the photo shows no food or drink, set is_food to false, use empty items, swaps and hidden_carbs, empty hidden_question, from_label false, zero totals and keto_rating "high_carb".
- total must equal the sum of the items.
- basis: a very short reason for the estimate of this item, e.g. "about one cup", "label: 4 g carbs per 100 g", "sauce amount not visible".
- main_carb_source: true for the one or two items that bring most of the net carbs, otherwise false.
- swaps: up to 3 practical low-carb alternatives for the items with the most net carbs (e.g. rice -> cauliflower rice, bread -> lettuce wrap, juice -> water with lemon). "item" must be exactly the name of an item in items. new_net_carbs_g is the estimated net carbs of the alternative in the same portion. reason: one short sentence. item_short and swap_short: the same two foods as people say them, at most two words, no comma and no preparation (e.g. "Halloumi" for "Halloumi, grilled"). No swaps if the meal is already keto. Never call any food "keto-safe" and never claim anything about the user's body (e.g. ketosis).
- hidden_carbs: short hints about carbs that are easy to overlook in this photo (sauces, breading, marinades, sweetened drinks, milk in coffee). Empty if none.
- hidden_question: exactly one short yes/no question about the most likely hidden carbs in THIS meal (e.g. "Was the sauce sweetened, like teriyaki or BBQ?", "Was the meat breaded?", "Was there sugar or milk in the drink?"). Empty string if nothing is likely hidden or the values come from a label.
- from_label: true only if the values were read from a visible nutrition label (then use the label per 100 g and the visible or typical package portion, and set confidence "high"); otherwise false.
- label_kind: how the visible label counts carbohydrates; this decides whether fiber is subtracted, so look closely.
  "available": labels from the EU, UK, Switzerland, Australia and most other countries ("Kohlenhydrate, davon Zucker", "Carbohydrate, of which sugars", values per 100 g, kJ and kcal, fiber on its own line). The printed carbohydrates already EXCLUDE fiber. NEVER subtract fiber from them.
  "total": labels from the USA and Canada ("Nutrition Facts", "Total Carbohydrate" with "Dietary Fiber" indented below it). The printed value INCLUDES fiber; net carbs = total carbohydrate minus dietary fiber.
  If a label is readable but its kind is unclear, use "available" (never make the value look lower than it is). "none" when from_label is false.
- label_carbs_g: for items read from a label, the printed carbohydrate value converted to the portion, BEFORE subtracting anything; otherwise 0. label_sugar_alcohols_g: printed sugar alcohols (Polyole, mehrwertige Alkohole, erythritol) converted to the portion, otherwise 0. fiber_g of these items is the printed fiber converted to the portion.
- keto_rating per meal: "keto" up to about 10 g net carbs, "low_carb" up to about 25 g, otherwise "high_carb".
- If the photo is too dark, blurry or cut off to judge the food, set is_food to false and say in note what to change (light, distance, whole plate).
- confidence: "high" only if items and portions are clearly visible or a nutrition label is readable; mixed dishes (stews, casseroles, curries, bowls with sauce) at most "medium"; "low" if guessing a lot.
- note: one short sentence on what made the estimate uncertain, or an empty string.
- Never give advice about medication, insulin, blood sugar treatment, fasting, extreme restriction or skipping meals. No supplements, only ordinary foods.
- Write meal_name, item names, basis, swap texts, hidden_carbs, hidden_question and note in ${languageName(language)}. Numbers are plain numbers without units.`,
  userText: (ctx) => {
    const lines = ["Estimate the net carbs of this meal."];
    if (ctx.meal_text) {
      lines.push(`There is NO real photo: the image is only a blank placeholder, ignore it. Estimate solely from this description of the meal: "${ctx.meal_text}". Use typical portions, set confidence at most "medium", from_label false. If the description is not food, set is_food to false.`);
    }
    if (ctx.description) lines.push(`The user describes it as: "${ctx.description}".`);
    if (ctx.style) lines.push(`The user eats ${ctx.style === "strict" ? "strict keto" : ctx.style === "lowcarb" ? "moderate low carb" : "keto"}.`);
    if (ctx.remaining_net_carbs) lines.push(`About ${ctx.remaining_net_carbs} g net carbs are left in today's budget; use this only to choose helpful swaps.`);
    if (ctx.avoid) lines.push(`The user does not eat: ${ctx.avoid}. Never suggest these in swaps.`);
    return lines.join("\n");
  },
  /** Bei Etiketten rechnet der Dienst selbst nach, damit Ballaststoffe nur dort abgezogen werden, wo sie mitgezählt sind. */
  finalize: (result) => {
    const meal = result as { from_label?: boolean; label_kind?: string; items?: Item[]; total?: Record<string, number> } | null;
    if (!meal || typeof meal !== "object" || !meal.from_label || !Array.isArray(meal.items)) return result;
    const kind = meal.label_kind === "total" ? "total" : "available";
    const items = meal.items.map((item) => {
      const carbs = amount(item.label_carbs_g);
      if (carbs <= 0) return item;
      return { ...item, net_carbs_g: labelNetCarbs(kind, carbs, amount(item.fiber_g), amount(item.label_sugar_alcohols_g)) };
    });
    const sum = Math.round(items.reduce((total, item) => total + amount(item.net_carbs_g), 0) * 10) / 10;
    const total = items.length > 0 && meal.total ? { ...meal.total, net_carbs_g: sum } : meal.total;
    return { ...meal, label_kind: kind, items, total };
  },
};
