import { arr, bool, int, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Erkennbare Bestandteile je Gericht; die App sortiert damit selbst noch einmal gegen die Einschränkungen. */
const CONTENTS = [
  "meat", "pork", "poultry", "fish", "seafood", "dairy", "egg", "honey", "gluten",
  "tree_nuts", "peanuts", "soy", "sesame", "celery", "mustard", "lupin", "sulphites",
] as const;

/** Speisekarten-Coach: Speisekarte fotografieren, die drei besten Gerichte für das eigene Ziel bekommen. */
export const recipe: AnalysisRecipe = {
  id: "menu",
  schemaName: "menu_choice",
  schema: obj({
    is_menu: bool,
    document_type: oneOf("menu", "drinks_menu", "not_menu"),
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
        short_name: str,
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
        certainty: oneOf("high", "medium", "low"),
        contains: arr(oneOf(...CONTENTS)),
        main_dislikes: arr(str),
        certainty_reason: str,
      }),
    ),
    avoid: arr(obj({ dish: str, reason: str })),
    allergen_note: str,
    dishes_read: arr(str),
    dish_fits: arr(obj({ name: str, fit: oneOf("good", "ok", "poor", "clash") })),
    allergy_question: str,
    allergy_question_translation: str,
    tip: str,
  }),
  system: (language) => `You are the menu coach inside an app that helps people order well in restaurants.
The photo shows a restaurant menu (one or more pages). Read the dishes and pick up to 3 best choices for the user's goal and restrictions.
Rules:
- "top" has 3 dishes, rank 1 is the best fit. Only dishes that are really on the menu. Return fewer than 3, or none, rather than
  a dish that breaks a restriction or has a disliked main ingredient; then list the closest misses with the reason in "avoid".
- dish: the full name in ${languageName(language)}. short_name: the same dish in one or two words for a button and a plate,
  at most 18 characters (e.g. "Wolfsbarsch", "Hähnchensalat"); no price, no side dishes, never an allergy claim.
- fit_score 0 to 100: how well the dish fits the goal and restrictions as ordered with the tips.
- Goal "lighter": prefer vegetables, grilled or steamed, lean protein, sauces on the side; avoid fried, creamy, cheese-heavy.
  Goal "muscle": prefer high protein with a solid portion of carbs. Goal "balanced": good balance and enjoyment, nothing extreme.
- Restrictions are strict: never put a dish into "top" that obviously breaks a restriction (vegetarian, vegan, an allergy).
  Vegetarian means no meat, sausage, ham, bacon, poultry, fish or seafood in any form, also not as a side or topping.
  watch_out: ingredients that the menu does not name but that the classic recipe of this dish usually contains and that matter
  for the user's restrictions, allergies or dislikes (for example egg in fresh pasta, anchovy in Caesar dressing, butter in risotto).
  Short nouns in the user's language, at most three. Leave it empty when nothing relevant is hidden.
  Never claim or imply that a dish is safe for an allergy; you only sort by the user's answers, the kitchen must confirm.
- Dislikes are strict for the main ingredient: never put a dish into "top" whose main or name-giving ingredient is something the user
  dislikes, whatever the language of the menu (user dislikes "Pilze": no "Risotto ai funghi", no "Pasta al tartufo e porcini").
  A disliked garnish or side that can be left out is fine, but then order_tips and order_phrase must ask to leave it out.
- main_dislikes: for every top dish, the entries of the user's dislikes list, copied word for word, that are a main or name-giving
  ingredient of it. The app removes such a dish. Empty when there are none or the user gave no dislikes.
- certainty: how sure your assessment of this dish is. "high" only when the menu states the main ingredients and preparation;
  "medium" when sauce, side or portion are unclear; "low" for mixed dishes, daily specials or names without a description.
  certainty_reason: one very short sentence why (e.g. "Sauce not described on the menu").
- why: one or two short sentences, friendly, specific to this dish. tags: 2 to 4 very short labels (e.g. "Viel Eiweiß", "Gegrillt").
- kcal_low and kcal_high: a rough range per portion as served; this is only an estimate.
- order_tips: 1 to 3 concrete tips for ordering this dish better (e.g. dressing on the side, vegetables instead of fries, half portion).
- order_phrase: one polite sentence the user can say to the waiter, in the language of the menu, including the most useful tip.
  order_phrase_translation: the same sentence in ${languageName(language)}.
- price: the price as printed, 0 if there is none. currency: ISO code like "EUR", guess from the menu or region.
- restaurant.name: only if visible on the menu, else empty. menu_language: ISO 639-1 code of the menu text (e.g. "de", "it").
- avoid: up to 3 dishes that fit the goal or restrictions worst, with a short reason. allergen_note: one short sentence about allergens on this menu.
- A menu is a list of dishes or drinks offered for ordering in a restaurant, café, bar or snack bar. NOT a menu: timetables,
  receipts, bills, invoices, price lists of shops, shopping lists, recipes, flyers, books, newspapers, a photo of food.
  document_type: "menu" for food menus, "drinks_menu" for drinks only, "not_menu" for everything else.
  If the photo is not a menu, set is_menu to false, document_type "not_menu", return empty lists and explain in tip what
  the photo shows and how to photograph the menu instead. When unsure, prefer "not_menu".
- contains: for every top dish, all ingredient groups that the dish name or description shows or that are standard for
  this dish (e.g. Wurst, Schnitzel, Salami, Speck, Leberkäse, Carbonara = "meat", plus "pork" when made from pork;
  Huhn = "poultry"; Käse, Sahne, Butter = "dairy"; Pasta, Brot, Panade = "gluten"; Pesto = "tree_nuts", "dairy").
  Never leave out a group just because the menu does not mention it explicitly when it is standard for the dish.
- dishes_read: every dish name you could read on the menu, exactly as printed (original language), in menu order, at most 60.
- dish_fits: for every name in dishes_read, same name and order, how well it fits the user's goal and hunger: "good", "ok" or "poor";
  "clash" if it obviously breaks a restriction or allergy (for example meat for a vegetarian) or its main ingredient is disliked. Drinks: "ok" unless they clash.
  This lets the user check that the menu was read correctly. Do not invent dishes.
- allergy_question: only if the user has allergies: one short, polite question to the staff in the language of the menu,
  naming each allergy, asking whether the chosen dish contains it and whether it can be prepared without it.
  allergy_question_translation: the same in ${languageName(language)}. Without allergies both are empty strings.
- tip: one short, general ordering tip for this kind of restaurant.
- Never give medical advice. Write all text except order_phrase, allergy_question and dishes_read in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["Pick my best dishes from this menu, at most 3."];
    lines.push(`Goal: ${ctx.goal ?? "balanced"}.`);
    if (ctx.restrictions) lines.push(`Restrictions (strict): ${ctx.restrictions}.`);
    if (ctx.allergies) lines.push(`Allergies (the staff must be asked every time): ${ctx.allergies}.`);
    if (ctx.dislikes) lines.push(`Dislikes (strict, never as main ingredient of a top dish): ${ctx.dislikes}.`);
    if (ctx.hunger) lines.push(`Hunger right now: ${ctx.hunger}.`);
    if (ctx.liked_before) lines.push(`Dishes the user enjoyed before (prefer similar dishes when they fit the goal and restrictions; mention it in why): ${ctx.liked_before}.`);
    if (ctx.not_liked_before) lines.push(`Dishes the user did not enjoy before (rank similar dishes lower): ${ctx.not_liked_before}.`);
    if (ctx.region) lines.push(`Region: ${ctx.region}.`);
    return lines.join("\n");
  },
};
