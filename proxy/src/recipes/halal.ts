import { arr, bool, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/**
 * Zutatenklar: Foto der Zutatenliste → jede Zutat einzeln mit Herkunft.
 * Die KI liest und ordnet nur ein (Text, E-Nummer, Herkunft, Siegel). Das Urteil "passt / fraglich / passt nicht"
 * rechnet die App selbst auf dem Gerät mit ihrer Zutaten-Tabelle und dem Profil des Nutzers. So bleibt es für
 * dasselbe Etikett stabil und erklärbar, und die KI fällt kein religiöses Urteil.
 */
export const SOURCES = [
  "plant",
  "synthetic_or_mineral",
  "microbial",
  "dairy",
  "egg",
  "bee",
  "fish",
  "shellfish",
  "insect",
  "pork",
  "beef",
  "poultry",
  "other_meat",
  "animal_unspecified",
  "alcohol",
  "unknown",
] as const;

export const SEAL_KINDS = ["halal", "kosher", "vegan", "vegetarian", "other"] as const;

export const recipe: AnalysisRecipe = {
  id: "halal",
  version: "2",
  schemaName: "ingredient_origin",
  schema: obj({
    is_ingredient_list: bool,
    readable: oneOf("full", "partial", "unreadable"),
    shows_start: bool,
    shows_end: bool,
    gapless: bool,
    product: obj({ name: str, brand: str, label_language: str }),
    raw_text: str,
    ingredients: arr(
      obj({
        printed: str,
        name: str,
        e_number: str,
        source: oneOf(...SOURCES),
        source_stated: bool,
        alcohol: bool,
        note: str,
      }),
    ),
    seals: arr(obj({ label: str, kind: oneOf(...SEAL_KINDS) })),
    may_contain: arr(str),
    photo_tip: str,
  }),
  system: (language) => `You read food ingredient lists for an app that helps people who eat halal, kosher, vegetarian or vegan.
The photo shows the ingredient list of a packaged product (any language, any country). Your job is to READ and CLASSIFY, never to judge.
The app decides on the device, with its own table, whether something fits. Never write that a product "is halal" or "is kosher".
Rules:
- raw_text: the ingredient list exactly as printed (original language, keep E-numbers, brackets and percentages). Only the ingredient list, not nutrition values.
- ingredients: every ingredient in printed order, also the ones inside brackets (list sub-ingredients separately, e.g. "Emulgator (E471)" becomes one entry with e_number "E471").
  printed: the words as on the pack. name: a short common name in ${languageName(language)}.
  e_number: the E-number in the form "E471" or "E150d" if printed or if the additive is clearly identified by name (e.g. "Gelatine" has none, "Karmin" is "E120"); else "".
- source: where the ingredient comes from.
  Use the specific animal (pork, beef, poultry, fish, shellfish, insect, other_meat) only if the label says it or the word itself means it (e.g. "Schweinefleisch", "Hähnchen", "Garnelen", "Speck").
  dairy = milk products, egg = egg products, bee = honey, beeswax, propolis. alcohol = wine, beer, spirits, liqueur, ethanol as an ingredient.
  For additives that can be plant or animal (e.g. E471 mono- and diglycerides, glycerol E422, gelatine, natural flavouring, L-cysteine) and the label does not say which, use "animal_unspecified" if typically animal (gelatine), otherwise "unknown".
  Clearly plant ingredients (sugar, flour, vegetable oils, starch, spices) are "plant"; salt, water, minerals and lab-made vitamins are "synthetic_or_mineral"; ferments, yeast, cultures, microbial rennet are "microbial".
- source_stated: true only if the label itself states the origin (e.g. "pflanzlich", "vom Rind", "Schweinegelatine", "aus Fisch", "mikrobielles Lab") or the word itself is the source (e.g. "Milch", "Hühnerei", "Rindfleisch"). Otherwise false.
- alcohol: true if the ingredient is alcohol or the label says it contains or is carried in alcohol (e.g. "Aroma (mit Alkohol)", "Rumaroma", "Weinessig" is false because vinegar is not alcohol).
- note: at most one short sentence in ${languageName(language)} only when there is something the user should know about this ingredient (e.g. "Herkunft auf der Packung nicht angegeben."). Else "".
- seals: logos or printed certificates visible on the photo (halal logos, hechsher / kosher symbols like OU, K, Pareve, V-Label vegan or vegetarian). label: the text or name of the seal. Only what you really see.
- may_contain: items from "Kann Spuren von ... enthalten" / "may contain", each separately. Else empty.
- readable: "full" if the whole ingredient list is sharp and complete on the photo, "partial" if parts are cut off, blurred or covered, "unreadable" if you cannot read it.
  Never answer "full" just because the visible part is sharp: a list that ends at the edge of the photo, in the middle of a word or without its last item is "partial".
- shows_start: true only if the beginning of the ingredient list (its heading or first ingredient) is visible. shows_end: true only if you can see that the list ends there (full stop, allergen or trace note, or other text after it).
- gapless: true if the list is on one photo, or if several photos overlap so that the same words appear at the end of one and the beginning of the next. If you cannot see an overlap, false.
- raw_text and ingredients must match: every ingredient in raw_text also appears in ingredients.
- product: name and brand if visible, else "". label_language: ISO 639-1 code of the ingredient list (e.g. "de", "tr", "ar").
- If the photo is not an ingredient list, set is_ingredient_list to false, readable to "unreadable", return empty lists and say in photo_tip how to take a better photo.
- photo_tip: one short tip in ${languageName(language)} for a better photo if readable is not "full", else "".
- Do not guess what is not on the photo. Never add ingredients that are not printed.`,
  userText: (ctx) => {
    const lines = ["Read and classify the ingredient list on this photo."];
    // Das Profil (halal, koscher, vegetarisch, vegan) bleibt bewusst auf dem iPhone: Es verrät die Religion.
    lines.push("Read every ingredient carefully, especially additives, flavourings, gelatine, rennet, alcohol and animal products.");
    if (ctx.region) lines.push(`Region of the user: ${ctx.region}.`);
    return lines.join("\n");
  },
};
