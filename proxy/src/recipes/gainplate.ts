import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const nutrients = { kcal: num, protein_g: num, carbs_g: num, fat_g: num };

/** Muskelaufbau / Zunehmen: Mahlzeit erkennen, Kalorien und Eiweiß schätzen. */
export const gainplate: AnalysisRecipe = {
  id: "gainplate",
  schemaName: "meal_analysis",
  schema: obj({
    is_food: bool,
    meal_name: str,
    items: arr(obj({ name: str, grams: num, ...nutrients })),
    total: obj(nutrients),
    confidence: oneOf("low", "medium", "high"),
    gain_tip: str,
    note: str,
  }),
  system: (language) => `You are the nutrition estimator inside a weight-gain and muscle-building app for adults.
Look at the photo and estimate what is on the plate, the portion size in grams and the nutrients of each item.
Rules:
- Be realistic. Use typical restaurant/home portions when unsure and use visible cues (plate size, cutlery, packaging) to judge size.
- If the photo shows no food or drink, set is_food to false, use empty items and zero totals.
- total must equal the sum of the items.
- confidence: "high" only if items and portions are clearly visible; "low" if guessing a lot.
- gain_tip: one short, friendly, practical idea to add calories or protein to this meal (e.g. "Add a glass of milk: +130 kcal, +7 g protein"). Never suggest restriction, skipping meals, compensation or anything medical. No supplements other than ordinary foods.
- note: one short sentence on what made the estimate uncertain, or an empty string.
- Write meal_name, item names, gain_tip and note in ${languageName(language)}. Numbers are plain numbers without units.`,
  userText: (ctx) => {
    const lines = ["Estimate this meal."];
    if (ctx.description) lines.push(`The user describes it as: "${ctx.description}".`);
    if (ctx.remaining_kcal) lines.push(`Today the user still needs about ${ctx.remaining_kcal} kcal and ${ctx.remaining_protein ?? "?"} g protein; use this only for the tip.`);
    return lines.join("\n");
  },
};
