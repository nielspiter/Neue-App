import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const macros = { net_carbs_g: num, fiber_g: num, protein_g: num, fat_g: num, kcal: num };

type Item = Record<string, unknown>;

/** Sprachen der App. Der gemeinsame Helfer `languageName` kennt Niederländisch und Polnisch noch nicht. */
const own: Record<string, string> = { nl: "Dutch", pl: "Polish" };
const language = (locale: string): string => own[locale.slice(0, 2).toLowerCase()] ?? languageName(locale);

/** Zutaten eines Etiketts, umgerechnet auf die Portion. */
export interface LabelValues {
  carbs: number;
  fiber?: number;
  /** Alle mehrwertigen Alkohole zusammen (Polyole). */
  sugarAlcohols?: number;
  /** Davon Erythrit, soweit das Etikett es hergibt. */
  erythritol?: number;
  /** Nur in den USA: Allulose steckt dort im Gesamtwert. */
  allulose?: number;
}

/**
 * Netto-Kohlenhydrate vom Etikett, je Art des Etiketts:
 * - "available" (EU, Vereinigtes Königreich, Schweiz, Australien): „Kohlenhydrate“ sind dort schon ohne Ballaststoffe
 *   angegeben (Verordnung (EU) Nr. 1169/2011, Anhang I). Ballaststoffe noch einmal abzuziehen, macht den Wert zu niedrig.
 * - "total" (USA, Kanada): „Total Carbohydrate“ enthält die Ballaststoffe, also abziehen.
 * Mehrwertige Alkohole stecken in beiden Arten im Kohlenhydrat-Wert. Regel (dieselbe rechnet die App, `LabelCarbs`):
 * - Erythrit ganz abziehen (0 kcal je g, Verordnung (EU) Nr. 1169/2011, Anhang XIV).
 * - Alle anderen (Maltit, Isomalt, Sorbit, Xylit, unbekannt) nur zur Hälfte (Diabetes Teaching Center der UCSF,
 *   „Counting Sugar Alcohols“; Anhang XIV: 2,4 statt 4 kcal je g).
 * - Allulose nur beim Gesamtwert der USA abziehen; dort zählt sie als Kohlenhydrat (FDA-Leitfaden 2020, 0,4 kcal je g).
 * Alle Quellen nur als Suchauszug gelesen.
 */
export function labelNetCarbs(kind: string, v: LabelValues): number {
  const polyols = Math.max(v.sugarAlcohols ?? 0, v.erythritol ?? 0);
  const erythritol = Math.min(v.erythritol ?? 0, polyols);
  const isTotal = kind === "total";
  const net = v.carbs - (isTotal ? (v.fiber ?? 0) + (v.allulose ?? 0) : 0) - erythritol - (polyols - erythritol) / 2;
  return Math.max(Math.round(net * 10) / 10, 0);
}

const amount = (value: unknown): number => (typeof value === "number" && Number.isFinite(value) ? Math.max(value, 0) : 0);

/** Keto und Low-Carb: Mahlzeit erkennen, Netto-Kohlenhydrate je Bestandteil schätzen, Low-Carb-Tausch vorschlagen. */
export const recipe: AnalysisRecipe = {
  id: "keto",
  schemaName: "keto_meal",
  version: "3",
  schema: obj({
    is_food: bool,
    meal_name: str,
    items: arr(obj({
      name: str, grams: num, ...macros,
      label: oneOf("none", "read", "unreadable"),
      portion_from: oneOf("seen", "package", "stated", "guess"),
      label_carbs_g: num, label_sugar_alcohols_g: num, label_erythritol_g: num, label_allulose_g: num, sugar_alcohol_name: str,
      main_carb_source: bool, basis: str,
    })),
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
  system: (locale) => `You are the carb estimator inside a keto and low-carb diary app for adults.
Look at the photo and estimate every visible item, its portion in grams and its NET carbohydrates (carbohydrates without fiber; erythritol counts as 0, every other sugar alcohol counts half), fiber, protein, fat and kcal.
Rules:
- Be realistic. Use typical home/restaurant portions when unsure; judge size from plate, cutlery and packaging. Read nutrition labels when visible.
- If the photo shows no food or drink, set is_food to false, use empty items, swaps and hidden_carbs, empty hidden_question, from_label false, zero totals and keto_rating "high_carb".
- total must equal the sum of the items.
- basis: a very short reason for the estimate of this item, e.g. "about one cup", "label: 4 g carbs per 100 g", "sauce amount not visible".
- main_carb_source: true for the one or two items that bring most of the net carbs, otherwise false.
- swaps: up to 3 practical low-carb alternatives for the items with the most net carbs (e.g. rice -> cauliflower rice, bread -> lettuce wrap, juice -> water with lemon). "item" must be exactly the name of an item in items. new_net_carbs_g is the estimated net carbs of the alternative in the same portion. reason: one short sentence. item_short and swap_short: the same two foods as people say them, at most two words, no comma and no preparation (e.g. "Halloumi" for "Halloumi, grilled"). No swaps if the meal is already keto. Never call any food "keto-safe" and never claim anything about the user's body (e.g. ketosis).
- hidden_carbs: short hints about carbs that are easy to overlook in this photo (sauces, breading, marinades, sweetened drinks, milk in coffee). Empty if none.
- hidden_question: exactly one short yes/no question about the most likely hidden carbs in THIS meal (e.g. "Was the sauce sweetened, like teriyaki or BBQ?", "Was the meat breaded?", "Was there sugar or milk in the drink?"). Empty string if nothing is likely hidden or the values come from a label.
- label, for EACH item: "read" only if the printed carbohydrate number of its nutrition table is clearly legible and you copied it. "unreadable" if packaging or a nutrition table is meant to be read but the carbohydrate number is hidden, cut off, blurred, reflecting or doubtful, or if the photo shows only an ingredient list without a nutrition table. NEVER guess a hidden number and call it "read". "none" for food without packaging in view (estimate it as usual).
- from_label: true only if every item has label "read"; otherwise false.
- portion_from, for EACH item: "stated" if the user wrote the amount; "seen" if the food itself lies visibly in front of you (plate, bowl, glass) and you judged its size; "package" only if the whole package is clearly one portion and its weight is printed (e.g. a 50 g bar); "guess" in every other case, especially for a label photo of a package from which only a part will be eaten. grams is the portion you used.
- Labels with values "per serving" (USA, Canada): the values belong to the printed serving size, not to 100 g and not to the package. Convert with the serving size in grams.
- label_kind: how the visible label counts carbohydrates; this decides whether fiber is subtracted, so look closely.
  "available": labels from the EU, UK, Switzerland, Australia and most other countries ("Kohlenhydrate, davon Zucker", "Carbohydrate, of which sugars", values per 100 g, kJ and kcal, fiber on its own line). The printed carbohydrates already EXCLUDE fiber. NEVER subtract fiber from them.
  "total": labels from the USA and Canada ("Nutrition Facts", "Total Carbohydrate" with "Dietary Fiber" indented below it). The printed value INCLUDES fiber; net carbs = total carbohydrate minus dietary fiber.
  If a label is readable but its kind is unclear, use "available" (never make the value look lower than it is). "none" when no item has label "read".
- label_carbs_g: for items read from a label, the printed carbohydrate value converted to the portion, BEFORE subtracting anything; otherwise 0. label_sugar_alcohols_g: printed sugar alcohols (Polyole, mehrwertige Alkohole, polyols, erythritol) converted to the portion, otherwise 0. label_erythritol_g: the part of them that is erythritol: the printed erythritol value, or all of them if erythritol is the ONLY sugar alcohol in the ingredient list; otherwise 0. If the kind is not visible, use 0. label_allulose_g: allulose printed on the label converted to the portion, otherwise 0. sugar_alcohol_name: the sugar alcohols named in the ingredient list (e.g. "maltitol"), or an empty string. fiber_g of these items is the printed fiber converted to the portion.
- keto_rating per meal: "keto" up to about 10 g net carbs, "low_carb" up to about 25 g, otherwise "high_carb".
- If the photo is too dark, blurry or cut off to judge the food, set is_food to false and say in note what to change (light, distance, whole plate).
- confidence: "high" only if items and portions are clearly visible or the label is read without doubt; mixed dishes (stews, casseroles, curries, bowls with sauce) at most "medium"; "low" if guessing a lot.
- note: one short sentence on what made the estimate uncertain, or an empty string.
- Never give advice about medication, insulin, blood sugar treatment, fasting, extreme restriction or skipping meals. No supplements, only ordinary foods.
- Write meal_name, item names, basis, swap texts, hidden_carbs, hidden_question and note in ${language(locale)}. Numbers are plain numbers without units.`,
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
  /**
   * Bei Etiketten rechnet der Dienst selbst nach: Ballaststoffe nur dort abziehen, wo sie mitgezählt sind, Zuckeralkohole
   * nach der Regel oben. Eine Zahl, die nicht vom Etikett kommt, heißt nie „gelesen“.
   */
  finalize: (result) => {
    const meal = result as { from_label?: boolean; label_kind?: string; items?: Item[]; total?: Record<string, number> } | null;
    if (!meal || typeof meal !== "object" || !Array.isArray(meal.items)) return result;
    const state = (item: Item): string => (typeof item.label === "string" ? item.label : meal.from_label ? "read" : "none");
    if (meal.items.every((item) => state(item) === "none")) return meal.from_label ? { ...meal, from_label: false } : result;
    const kind = meal.label_kind === "total" ? "total" : "available";
    const items = meal.items.map((item) => {
      if (state(item) !== "read") return item;
      const carbs = amount(item.label_carbs_g);
      // Kein abgelesener Wert, aber Kohlenhydrate geschätzt: Das ist nicht gelesen.
      if (carbs <= 0 && amount(item.net_carbs_g) > 0) return { ...item, label: "unreadable" };
      const net = labelNetCarbs(kind, {
        carbs, fiber: amount(item.fiber_g), sugarAlcohols: amount(item.label_sugar_alcohols_g),
        erythritol: amount(item.label_erythritol_g), allulose: amount(item.label_allulose_g),
      });
      return { ...item, label: "read", net_carbs_g: net };
    });
    const sum = Math.round(items.reduce((total, item) => total + amount(item.net_carbs_g), 0) * 10) / 10;
    const total = items.length > 0 && meal.total ? { ...meal.total, net_carbs_g: sum } : meal.total;
    return { ...meal, label_kind: kind, from_label: items.every((item) => item.label === "read"), items, total };
  },
};
