import { arr, bool, int, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Speisekarten-Coach: Speisekarte fotografieren, die drei besten Gerichte für das eigene Ziel bekommen. */
export const recipe: AnalysisRecipe = {
  id: "menu",
  schemaName: "menu_choice",
  schema: obj({
    is_menu: bool,
    restaurant: obj({
      name: str,
      cuisine: str,
      menu_language: str,
    }),
    currency: str,
    top: arr(
      obj({
        rank: int,
        dish: str,
        original_name: str,
        price: num,
        fit_score: int,
        why: str,
        tags: arr(str),
        kcal_low: int,
        kcal_high: int,
        protein: oneOf("low", "medium", "high"),
        order_tips: arr(str),
        order_phrase: str,
        order_phrase_translation: str,
        watch_out: arr(str),
      }),
    ),
    avoid: arr(obj({ dish: str, reason: str })),
    allergen_note: str,
    tip: str,
  }),
  system: (language) => `You are the menu coach inside an app that helps people order well in restaurants.
The photo shows a restaurant menu (one or more pages). Read the dishes and pick the 3 best choices for the user's goal and restrictions.
Rules:
- "top" has exactly 3 dishes, rank 1 is the best fit. Only dishes that are really on the menu.
- fit_score 0 to 100: how well the dish fits the goal and restrictions as ordered with the tips.
- Goal "lighter": prefer vegetables, grilled or steamed, lean protein, sauces on the side; avoid fried, creamy, cheese-heavy.
  Goal "muscle": prefer high protein with a solid portion of carbs. Goal "balanced": good balance and enjoyment, nothing extreme.
- Restrictions are strict: never put a dish into "top" that obviously breaks a restriction (vegetarian, vegan, an allergy).
  If a dish might contain an allergen that the menu does not state, list it in watch_out and tell the user to ask the staff.
- why: one or two short sentences, friendly, specific to this dish. tags: 2 to 4 very short labels (e.g. "Viel Eiweiß", "Gegrillt").
- kcal_low and kcal_high: a rough range per portion as served; this is only an estimate.
- order_tips: 1 to 3 concrete tips for ordering this dish better (e.g. dressing on the side, vegetables instead of fries, half portion).
- order_phrase: one polite sentence the user can say to the waiter, in the language of the menu, including the most useful tip.
  order_phrase_translation: the same sentence in ${languageName(language)}.
- price: the price as printed, 0 if there is none. currency: ISO code like "EUR", guess from the menu or region.
- restaurant.name: only if visible on the menu, else empty. menu_language: ISO 639-1 code of the menu text (e.g. "de", "it").
- avoid: up to 3 dishes that fit the goal or restrictions worst, with a short reason. allergen_note: one short sentence about allergens on this menu.
- If the photo is not a menu, set is_menu to false, return empty lists and explain in tip how to take a better photo.
- tip: one short, general ordering tip for this kind of restaurant.
- Never give medical advice. Write all text except order_phrase in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["Pick my 3 best dishes from this menu."];
    lines.push(`Goal: ${ctx.goal ?? "balanced"}.`);
    if (ctx.restrictions) lines.push(`Restrictions (strict): ${ctx.restrictions}.`);
    if (ctx.hunger) lines.push(`Hunger right now: ${ctx.hunger}.`);
    if (ctx.region) lines.push(`Region: ${ctx.region}.`);
    return lines.join("\n");
  },
};
