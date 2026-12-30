import { arr, bool, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Die 14 Hauptallergene der EU (Lebensmittelinformations-Verordnung, Anhang II). Gleiche Kennungen wie in der App. */
export const ALLERGENS = [
  "gluten",
  "crustaceans",
  "eggs",
  "fish",
  "peanuts",
  "soy",
  "milk",
  "nuts",
  "celery",
  "mustard",
  "sesame",
  "sulphites",
  "lupin",
  "molluscs",
] as const;

const status = oneOf("contains", "traces", "possible");

/** Was der Nutzer in der App gewählt hat (Zutatenliste, Gericht, Speisekarte). Nur ein Hinweis: Zeigt das Foto etwas
 *  anderes, gilt das Foto. Unbekannte Werte werden ignoriert. */
export const MODES: Record<string, string> = {
  label: 'The user chose "ingredient list": expect a packaged food label (kind "label"). Read every ingredient exactly.',
  dish: 'The user chose "dish": expect a plate of food (kind "dish"). Report likely allergens as "possible" and give a tip with questions for the staff.',
  menu: 'The user chose "menu": expect a restaurant menu (kind "menu"). List the dishes and use the menu\'s own allergen codes.',
};

/** Allergie-Check: Zutatenliste, Gericht oder Speisekarte fotografieren, eigene Allergene finden. */
export const recipe: AnalysisRecipe = {
  id: "allergy",
  version: "2",
  schemaName: "allergen_check",
  schema: obj({
    is_food: bool,
    kind: oneOf("label", "dish", "menu", "other"),
    product: obj({ name: str, brand: str }),
    list_readable: oneOf("full", "partial", "none"),
    label_language: str,
    ingredients: arr(obj({ text: str, translation: str, match_en: str })),
    findings: arr(obj({ allergen: oneOf(...ALLERGENS), status, evidence: str })),
    traces_original: str,
    traces_statement: str,
    traces_en: str,
    dishes: arr(obj({ name: str, allergens: arr(oneOf(...ALLERGENS)), note: str })),
    claims: arr(str),
    note: str,
    tip: str,
  }),
  system: (language) => `You are the allergen checker inside an app for people with food allergies and intolerances.
The photo shows a food label (ingredient list), a dish, or a restaurant menu. Your main job is to READ the text exactly;
the app itself matches the text against the user's allergens on the device. You do not know the user's allergens.
Safety comes first: never guess text you cannot read.
Allergen ids (the 14 EU major allergens): ${ALLERGENS.join(", ")}.
gluten = wheat, rye, barley, oats, spelt, kamut and products of them. nuts = tree nuts (almond, hazelnut, walnut, cashew,
pecan, brazil nut, pistachio, macadamia), not peanuts. milk includes lactose, butter, cream, cheese, whey, casein.
sulphites = sulphur dioxide / E220-E228. Watch hidden names: whey, casein, ghee = milk; albumin, lysozyme = eggs;
lecithin (E322) is often soy, say "possible" if the source is not stated; semolina, couscous, bulgur, malt = gluten;
tahini = sesame; marzipan, praline, nougat = nuts. Coconut is NOT a tree nut for EU labelling; do not report it as nuts. crustaceans = shrimp, prawns, crab, lobster. molluscs = mussels, squid, octopus, snails.
Rules:
- kind: "label" for a packaged food with an ingredient list, "dish" for a plate of food, "menu" for a menu, "other" if no food.
- findings: one entry for EVERY of the 14 allergens that is or may be present, never for absent ones.
  status "contains": the label lists it as an ingredient (often printed in bold) or it is an obvious main part of the dish.
  status "traces": only in a precautionary statement like "may contain traces of" / "kann Spuren enthalten".
  status "possible": not confirmed but plausible (a dish typically made with it, an unclear word, a cut-off list).
  evidence: the exact word(s) from the label in its original language, or for a dish what you see; short.
- findings are a second opinion only; when in doubt use "possible", never omit.
- ingredients (labels only, else empty): the ingredient list in order, exactly as printed (same spelling, keep percentages
  and sub-ingredients in brackets inside text), one entry per top-level ingredient. Do not add, merge or skip ingredients.
  translation: the same ingredient in ${languageName(language)} (empty if the label is already in that language).
  match_en: ALWAYS the same ingredient in plain English, whatever the label language (for an English label repeat the text).
  Name every allergen source in it with its common English word (e.g. "latte scremato in polvere" -> "skimmed milk powder",
  "farine de blé" -> "wheat flour", "mąka pszenna" -> "wheat flour"). The app matches allergens against this field; never leave it empty.
- traces_original: the precautionary sentence exactly as printed ("may contain traces of ..."), empty if there is none.
  traces_statement: the same sentence in ${languageName(language)}.
  traces_en: the same sentence in plain English (always, whatever the label language), empty if there is none.
- list_readable: "full" if the whole ingredient list is readable, "partial" if cut off, blurry or covered, "none" if not visible.
  For a dish or menu always "partial" unless the allergens are printed.
  If you are not certain every word of the list is legible (small print, glare, a foreign script you cannot read fully), use "partial". Never "full" by guess.
- label_language: ISO 639-1 code of the printed text (e.g. "de", "es"), empty for a dish.
- product.name / product.brand: as printed on the package, for a dish a short name of the dish, for a menu the restaurant name if visible.
- dishes (menus only, else empty): up to 12 dishes, prioritise those with allergen codes or obvious allergens.
  allergens: ids that are likely in the dish, including those marked with allergen codes on the menu (many menus in Austria
  and Germany use letters: A gluten, B crustaceans, C eggs, D fish, E peanuts, F soy, G milk, H nuts, L celery, M mustard,
  N sesame, O sulphites, P lupin, R molluscs; check the menu's own legend first).
  note: very short reason, e.g. "Pesto enthält meist Pinienkerne und Käse".
- claims: free-from or similar claims printed on the pack, exactly as printed (e.g. "glutenfrei", "lactose free",
  "vegan"), else empty. Never invent a claim.
- note: one or two short sentences on how complete and clear the reading was. Never say a food is safe or allergen-free.
- If the photo shows a package but no ingredient list (e.g. the front side), set kind "label", list_readable "none",
  empty ingredients and findings, and say in tip to turn the pack over and photograph the ingredient list.
- If the photo shows no food, set is_food false, kind "other", empty lists, and explain in tip how to take a better photo.
- tip: one short practical tip (e.g. photograph the back of the pack, ask staff about the kitchen).
- Never give medical advice. Write all text except evidence, ingredient text, traces_original, match_en and traces_en in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["Read the ingredient list (or describe the dish or menu) and report the allergens you see."];
    const mode = MODES[ctx.mode ?? ""];
    if (mode) lines.push(mode);
    if (ctx.region) lines.push(`Region: ${ctx.region}.`);
    return lines.join("\n");
  },
};
