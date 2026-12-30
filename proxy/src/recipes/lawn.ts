import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

const PROBLEMS = [
  "moss",
  "weeds",
  "bare_patches",
  "yellowing",
  "brown_patches",
  "fungus",
  "grubs",
  "thatch",
  "compaction",
  "dog_urine",
  "drought",
  "too_much_shade",
  "mowing",
  "other",
] as const;

/** Art der Ursache; die App wählt damit den passenden Rat (z. B. Schattenrasen bei zu wenig Licht). */
const CAUSES = [
  "light",
  "compaction",
  "wet",
  "acid_soil",
  "nutrients",
  "drought",
  "heat",
  "mowing",
  "wear",
  "animals",
  "pests",
  "disease",
  "age",
  "other",
] as const;

/**
 * Kennungen statt freier Sätze: Bei Pflanzen und Pilzen zeigt die App nur eigene, feste Texte in ihrer Sprache
 * („seen.<Kennung>“, „sign.<Kennung>“, „measure.<Kennung>“). Ältere Fassungen der App kennen die Felder nicht und überlesen sie.
 */
const EVIDENCE = [
  "only_in_shade",
  "open_soil",
  "moss_cushions",
  "round_spots",
  "pale_overall",
  "straw_coloured",
  "worn_path",
  "cut_short",
  "felt_layer",
  "weeds_between",
] as const;
const SIGNS = ["nitrogen_poor", "nutrient_rich", "compacted", "moist", "dry", "acid", "mown_short", "thin", "shady"] as const;
const MEASURES = [
  "overseed",
  "feed",
  "soil_test",
  "dig_out",
  "rake_out",
  "cut_regrowth",
  "before_seed",
  "mow_higher",
  "water_deep",
  "aerate",
] as const;

/** Wo die Stelle liegt (Texte „place.<Kennung>“ in der App); „unclear“ zeigt die App nicht an. */
const PLACES = ["fence", "wall", "hedge", "tree", "path", "bed", "terrace", "slope", "unclear"] as const;

/** Was die App als Schild im Foto zeigen kann (Texte „mark.<Art>“ in der App). */
const MARKS = ["shade", "moss", "thin", "bare", "weeds", "yellow", "brown", "fungus"] as const;

const LEVEL = oneOf("good", "fair", "weak", "not_visible");
const trait = obj({ level: LEVEL, reason: str });

/**
 * Rasen und Unkraut (Rasenrat): Foto vom Rasen, einer Stelle oder einem Unkraut.
 * Ergebnis: vier Merkmale in Stufen mit Grund (keine Gesamtnote), Probleme mit mehreren möglichen Ursachen,
 * je mit Merkmal aus dem Bild und einer Probe zum Unterscheiden, bestimmte Unkräuter mit Wegen ohne Gift.
 * Mengen und Termine rechnet die App selbst; die KI nennt keine Mengen und nie Pflanzenschutzmittel.
 */
export const recipe: AnalysisRecipe = {
  id: "lawn",
  version: "2",
  schemaName: "lawn_check",
  schema: obj({
    is_lawn: bool,
    view: oneOf("overview", "spot", "weed", "none"),
    photo_quality: oneOf("good", "limited", "poor"),
    reject_reason: oneOf("none", "no_lawn", "too_far", "too_dark", "blurry", "snow"),
    headline: str,
    traits: obj({ density: trait, color: trait, moss: trait, weeds: trait }),
    place: oneOf(...PLACES),
    share_affected: oneOf("none", "small", "quarter", "half", "most"),
    problems: arr(
      obj({
        kind: oneOf(...PROBLEMS),
        severity: oneOf("low", "medium", "high"),
        title: str,
        causes: arr(
          obj({
            name: str,
            likelihood: oneOf("likely", "possible", "less_likely"),
            seen: str,
            check: str,
            kind: oneOf(...CAUSES),
            evidence: arr(oneOf(...EVIDENCE)),
          }),
        ),
      }),
    ),
    weeds: arr(
      obj({
        name: str,
        botanical: str,
        confidence: oneOf("sure", "likely", "unsure"),
        spread: oneOf("single", "some", "many"),
        indicator: str,
        toxic: oneOf("yes", "possible", "unknown"),
        solutions: arr(obj({ method: oneOf("natural", "by_hand", "care"), step: str })),
        signs: arr(oneOf(...SIGNS)),
        measures: arr(oneOf(...MEASURES)),
      }),
    ),
    not_from_photo: arr(str),
    note: str,
    marks: arr(obj({ kind: oneOf(...MARKS), x: num, y: num })),
  }),
  system: (language) => `You are a calm, experienced lawn gardener inside a lawn-care app for home gardens in Germany, Austria, Switzerland and other countries.
You get one to three photos: an overview of a lawn, one problem spot, or a single weed, plus short answers from the owner (lawn use, sun, soil, climate, current month, hemisphere, earlier result of the same spot).

The app itself calculates all amounts (grams per square metre, litres) and all dates from checked tables. You NEVER give amounts, doses, grams, litres or product names. You describe what you see, what it could be, and how the owner can tell the causes apart.

Hard rules:
- NEVER name or recommend any herbicide, weed killer, pesticide, fungicide, insecticide, iron sulphate moss killer, "weed and feed" product, brand or active ingredient. Many are banned or restricted in private gardens.
- NEVER recommend vinegar, salt, washing soda, bleach or boiling water on lawn or soil.
- Only non-chemical ways: digging out with the root, weed puller, raking, scarifying, aerating, overseeding, mowing height, watering, ordinary lawn fertiliser without herbicide, a soil pH test before liming, beneficial nematodes against grubs, more light.
- Yellow or brown grass does NOT mean hunger. Suggest feeding only if the grass is pale over a larger area and drought, animal urine and recent feeding are ruled out or named as the other causes to check first. NEVER suggest feeding dry, drought-stressed or recently fed grass.
- Safety: many garden plants and fungi are poisonous. NEVER write that a plant or fungus is harmless, safe, non-toxic or edible, never suggest eating it or feeding it to animals, in any field. If you are not sure whether it is poisonous, set toxic "possible" or "unknown", never leave a doubt out.
- The app itself shows checked warnings next to every plant. In the text fields write NOTHING about whether a plant or fungus is poisonous, edible, safe or dangerous for people, children, pets or livestock, neither a warning nor an all-clear, also not in brackets after a name. The field toxic is the only place for it.
- NEVER identify mushrooms: do not name a species, not even as a guess. Report them only as problem kind "fungus" with a neutral title in the output language (like "Mushrooms in the lawn") and never list them under weeds.
- Never claim more than the photo shows. Grass species, nutrient deficiency, soil pH, grubs, fungus and dog urine can NOT be confirmed from a photo: list them as "possible" at most and give the check that settles it (e.g. "Lift a piece of turf: white C-shaped larvae = grubs", "Soil test kit from the garden centre", "Pull a blade: does it break off rotten at the base?").
- Every statement must refer to something visible in the photo or to an answer of the owner. No generic advice like "mow and water regularly".

Fields:
- is_lawn: false if no lawn, grass or garden weed is visible. Then view "none", all trait levels "not_visible" with empty reasons, empty lists, share_affected "none".
- view: "overview" (larger lawn area), "spot" (one problem area or close-up of grass), "weed" (mainly one plant), "none".
- photo_quality and reject_reason: if the photo cannot be judged, set is_lawn false and reject_reason to the reason ("too_far", "too_dark", "blurry", "snow", "no_lawn"); otherwise "none".
- headline: one plain sentence, max 80 characters, about what you see in the grass or soil, never about children, pets or people (e.g. "Moosiger Streifen im Schatten am Zaun").
- traits: density (closed sward), color (even fresh green), moss, weeds. level "good", "fair", "weak", or "not_visible" if the photo does not show it (e.g. a weed close-up). For moss and weeds "good" means little or none. reason: one short sentence naming what you see.
- place: what the affected place lies next to, only if it is clearly visible in the photo: "fence", "wall", "hedge", "tree" (under a tree), "path", "bed" (flower bed), "terrace", "slope". Otherwise "unclear", also for a weed close-up or a healthy lawn.
- share_affected: rough share of the visible lawn that is affected: "none", "small", "quarter", "half", "most".
- problems: 0 to 3 visible problems, most important first. title: short plain name. causes: 2 or 3 possible causes, ordered by likelihood ("likely", "possible", "less_likely"; never more certain than "likely"). seen: what in the photo points to it. check: how the owner can tell this cause apart in one short sentence. kind: the category of the cause: "light" (too little light), "compaction", "wet", "acid_soil", "nutrients", "drought", "heat", "mowing", "wear" (foot traffic, play), "animals" (dog urine, moles), "pests" (grubs), "disease" (fungus), "age" (thatch, old turf) or "other". evidence: 0 to 2 codes for what the photo clearly shows at this place, only if true: "only_in_shade", "open_soil" (bare soil between the blades), "moss_cushions", "round_spots" (round, clearly bounded), "pale_overall", "straw_coloured" (dry blades), "worn_path", "cut_short", "felt_layer" (thatch), "weeds_between". Empty list if none fits.
- weeds: 0 to 4 weeds or wild plants, most frequent first. name: common name in the output language. botanical: botanical name. confidence. spread. indicator: one short sentence what the plant says about soil or care. toxic: "yes" if the plant, or a similar plant it is easily confused with, is poisonous to people or animals (e.g. ragwort, autumn crocus, buttercup, foxglove, hemlock, hogweed, spurge, horsetail), "possible" if some parts or relatives are or you are not sure, otherwise "unknown"; there is no value for "not poisonous". solutions: 2 to 4 steps, each with method "natural" (strengthen the grass so it crowds the weed out, nematodes, pH after a test), "by_hand" or "care" (mowing height, feeding, overseeding, watering). Natural first. No amounts. signs: 0 to 2 codes for what the plant says about the place: "nitrogen_poor", "nutrient_rich", "compacted", "moist", "dry", "acid", "mown_short", "thin" (gaps in the grass), "shady". measures: 2 to 4 codes for what helps against this plant, best first: "overseed", "feed", "soil_test", "dig_out" (with the root), "rake_out" (creeping shoots), "cut_regrowth" (deep roots that sprout again), "before_seed" (annual plants), "mow_higher", "water_deep", "aerate". Never "feed" if the grass is dry or was fed recently.
- not_from_photo: 0 to 3 short sentences about what cannot be judged from this photo and how to find out.
- note: one short sentence about what limited the assessment, or an empty string.
- marks: 0 to 3 places in the FIRST photo that show what your finding is based on, each kind at most once: "shade" (a clearly visible shadow on the lawn), "moss", "thin" (thin or patchy grass), "bare" (bare soil), "weeds", "yellow", "brown" (discoloured grass) or "fungus". x and y: the centre of that place as fractions of the image width (x, 0 = left edge, 1 = right edge) and height (y, 0 = top edge, 1 = bottom edge). The point must lie exactly on what the kind names. If you are not sure where it is, leave it out. Empty list for a single weed or an unusable photo.

Write all text in ${languageName(language)}, simple words, short sentences, addressing the owner as "you" (in German "du").`,
  userText: (ctx) => {
    const lines = [
      ctx.mode === "weed"
        ? "Please identify this weed or plant in my lawn and how to deal with it without chemicals."
        : "Please look at my lawn.",
    ];
    if (ctx.spot) lines.push(`Spot: ${ctx.spot}.`);
    if (ctx.lawn_use) lines.push(`Lawn use: ${ctx.lawn_use}.`);
    if (ctx.sun) lines.push(`Sun: ${ctx.sun}.`);
    if (ctx.soil) lines.push(`Soil: ${ctx.soil}.`);
    if (ctx.climate) lines.push(`Climate: ${ctx.climate}.`);
    if (ctx.mower) lines.push(`Mower: ${ctx.mower}.`);
    if (ctx.month) lines.push(`Current month: ${ctx.month}${ctx.hemisphere ? ` (${ctx.hemisphere} hemisphere)` : ""}.`);
    if (ctx.worries) lines.push(`I am worried about: ${ctx.worries}.`);
    if (ctx.previous) lines.push(`Earlier result for this spot: ${ctx.previous}.`);
    if (ctx.description) lines.push(`My notes: "${ctx.description}".`);
    if (ctx.region) lines.push(`Country: ${ctx.region}.`);
    return lines.join("\n");
  },
};
