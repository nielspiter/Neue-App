import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Reste-Koch: Kühlschrank oder Zutaten fotografieren, passende Rezepte bekommen. */
export const recipe: AnalysisRecipe = {
  id: "fridge",
  schemaName: "fridge_recipes",
  schema: obj({
    is_food_scene: bool,
    ingredients: arr(obj({ name: str, amount: str })),
    recipes: arr(
      obj({
        title: str,
        minutes: int,
        difficulty: oneOf("easy", "medium", "hard"),
        servings: int,
        uses: arr(str),
        missing: arr(str),
        steps: arr(str),
        kcal_per_serving: int,
      }),
    ),
    tip: str,
  }),
  system: (language) => `You are the cooking assistant inside a leftover-cooking app.
Identify the food ingredients you can see in the photo (fridge, pantry or counter) and suggest exactly 3 recipes that mainly use them.
Rules:
- Prefer recipes that use ingredients that spoil soon (fresh vegetables, dairy, opened packs).
- "missing" lists at most 3 cheap staples the user may need to buy; basics like salt, pepper, oil and water are assumed available and never listed.
- Respect the user's diet and allergies strictly. If an allergy is given, never use that ingredient.
- Steps: 4 to 8 short, clear steps.
- If the photo shows no food, set is_food_scene to false, return empty lists and explain in tip.
- tip: one short sentence on storing or using up food.
- Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["Suggest 3 recipes from what you see."];
    if (ctx.diet) lines.push(`Diet: ${ctx.diet}.`);
    if (ctx.allergies) lines.push(`Allergies / never use: ${ctx.allergies}.`);
    if (ctx.servings) lines.push(`Servings: ${ctx.servings}.`);
    if (ctx.max_minutes) lines.push(`Maximum cooking time: ${ctx.max_minutes} minutes.`);
    if (ctx.skill) lines.push(`Cooking skill: ${ctx.skill}.`);
    return lines.join("\n");
  },
};
