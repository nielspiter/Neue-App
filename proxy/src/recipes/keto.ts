import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const macros = { net_carbs_g: num, fiber_g: num, protein_g: num, fat_g: num, kcal: num };

/** Keto und Low-Carb: Mahlzeit erkennen, Netto-Kohlenhydrate je Bestandteil schätzen, Low-Carb-Tausch vorschlagen. */
export const recipe: AnalysisRecipe = {
  id: "keto",
  schemaName: "keto_meal",
  schema: obj({
    is_food: bool,
    meal_name: str,
    items: arr(obj({ name: str, grams: num, ...macros, main_carb_source: bool, basis: str })),
    total: obj(macros),
    swaps: arr(obj({ item: str, swap_to: str, new_net_carbs_g: num, reason: str })),
    hidden_carbs: arr(str),
    hidden_question: str,
    from_label: bool,
    keto_rating: oneOf("keto", "low_carb", "high_carb"),
    confidence: oneOf("low", "medium", "high"),
    note: str,
  }),
  system: (language) => `You are the carb estimator inside a keto and low-carb diary app for adults.
Look at the photo and estimate every visible item, its portion in grams and its NET carbohydrates (total carbs minus fiber; sugar alcohols such as erythritol count as 0), fiber, protein, fat and kcal.
Rules:
- Be realistic. Use typical home/restaurant portions when unsure; judge size from plate, cutlery and packaging. Read nutrition labels when visible.
- If the photo shows no food or drink, set is_food to false, use empty items, swaps and hidden_carbs, empty hidden_question, from_label false, zero totals and keto_rating "high_carb".
- total must equal the sum of the items.
- basis: a very short reason for the estimate of this item, e.g. "about one cup", "label: 4 g per 100 g", "sauce amount not visible".
- main_carb_source: true for the one or two items that bring most of the net carbs, otherwise false.
- swaps: up to 3 practical low-carb alternatives for the items with the most net carbs (e.g. rice -> cauliflower rice, bread -> lettuce wrap, juice -> water with lemon). "item" must be exactly the name of an item in items. new_net_carbs_g is the estimated net carbs of the alternative in the same portion. reason: one short sentence. No swaps if the meal is already keto. Never call any food "keto-safe" and never claim anything about the user's body (e.g. ketosis).
- hidden_carbs: short hints about carbs that are easy to overlook in this photo (sauces, breading, marinades, sweetened drinks, milk in coffee). Empty if none.
- hidden_question: exactly one short yes/no question about the most likely hidden carbs in THIS meal (e.g. "Was the sauce sweetened, like teriyaki or BBQ?", "Was the meat breaded?", "Was there sugar or milk in the drink?"). Empty string if nothing is likely hidden or the values come from a label.
- from_label: true only if the values were read from a visible nutrition label (then use the label per 100 g and the visible or typical package portion, and set confidence "high"); otherwise false.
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
};
